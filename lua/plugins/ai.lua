return {
  -- Pi coding agent (local plugin)
  {
    dir = vim.fn.expand("~/Codes/pi-neovim"),
    name = "pi-neovim",
    config = function()
      require("pi").setup({
        terminal = {
          position  = "right",
          width_pct = 0.38,
        },
      })
    end,
    keys = {
      { "<leader>pit", "<cmd>Pi<cr>",         desc = "Pi: toggle",        mode = { "n", "t" } },
      { "<leader>pif", "<cmd>PiFocus<cr>",    desc = "Pi: focus",         mode = { "n", "t" } },
      { "<leader>pir", "<cmd>PiResume<cr>",   desc = "Pi: resume session"                     },
      { "<leader>pic", "<cmd>PiContinue<cr>", desc = "Pi: continue last"                      },
      { "<leader>pid", "<cmd>PiDiff<cr>",     desc = "Pi: show diff"                          },
      { "<leader>pis", "<cmd>PiStatus<cr>",   desc = "Pi: status"                             },
    },
  },
  -- GitHub Copilot
  {
    "zbirenbaum/copilot.lua",
    cmd = "Copilot",
    event = "InsertEnter",
    config = function()
      require("copilot").setup({
        panel = {
          enabled = true,
          auto_refresh = false,
          keymap = {
            jump_prev = "[[",
            jump_next = "]]",
            accept = "<CR>",
            refresh = "gr",
            open = "<M-CR>"
          },
          layout = {
            position = "bottom",
            ratio = 0.4
          },
        },
        suggestion = {
          enabled = true,
          auto_trigger = false,
          debounce = 75,
          keymap = {
            accept = "<M-l>",
            accept_word = false,
            accept_line = false,
            next = "<M-]>",
            prev = "<M-[>",
            dismiss = "<C-]>",
          },
        },
        filetypes = {
          yaml = false,
          markdown = false,
          help = false,
          gitcommit = false,
          gitrebase = false,
          hgcommit = false,
          svn = false,
          cvs = false,
          ["."] = false,
        },
        copilot_node_command = 'node',
        server_opts_overrides = {},
      })
    end,
  },

  -- Copilot completion integration
  {
    "zbirenbaum/copilot-cmp",
    dependencies = { "copilot.lua" },
    config = function()
      require("copilot_cmp").setup()
    end,
  },

  -- Codex CLI integration
  {
    "kkrampis/codex.nvim",
    lazy = true,
    cmd = { "Codex", "CodexToggle" },
    keys = {
      {
        "<leader>cc",
        function()
          require("codex").toggle()
        end,
        desc = "Toggle Codex side panel",
        mode = { "n", "t" },
      },
    },
    init = function()
      local group = vim.api.nvim_create_augroup("CodexBufferUI", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "codex",
        callback = function(event)
          vim.b[event.buf].miniindentscope_disable = true
        end,
      })
    end,
    opts = {
      keymaps = {
        toggle = nil,
        quit = "<C-q>",
      },
      border = "rounded",
      width = 0.4,
      height = 0.8,
      model = nil,
      autoinstall = true,
      panel = true,
      use_buffer = false,
    },
  },

  -- OMP coding agent
  {
    "l3aro/omp.nvim",
    version = "*", -- Latest stable release
    -- Disable the default <leader>oa maps; init runs before the plugin loads.
    init = function()
      vim.g.omp_nvim_no_keymaps = true
    end,
    keys = {
      { "<leader>om", "<Cmd>OmpAsk<CR>", desc = "omp: ask" },
      {
        "<leader>om",
        function()
          require("omp_nvim").ask()
        end,
        mode = "x",
        desc = "omp: ask selection",
      },
    },
  },

  -- OpenCode.nvim (AI coding assistant)
  {
    "sudo-tee/opencode.nvim",
    config = function()
      require("opencode").setup({
        preferred_completion = 'nvim-cmp',
        ui = {
          -- Neovim 0.12 bug: treesitter markdown crashes on fenced code blocks
          enable_treesitter_markdown = false,
          input = {
            text = { wrap = true },
          },
        },
        keymap = {
          input_window = {
            ['<cr>']   = { 'submit_input_prompt', mode = { 'n', 'i' }, desc = 'Submit prompt' },
            ['<S-cr>'] = { function()
              vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<CR>', true, true, true), 'n', false)
            end, mode = { 'i' }, desc = 'New line' },
          },
        },
      })
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "MeanderingProgrammer/render-markdown.nvim",
        opts = {
          anti_conceal = { enabled = false },
          file_types = { 'markdown', 'opencode_output' },
        },
        ft = { 'markdown', 'Avante', 'copilot-chat', 'opencode_output' },
      },
      'folke/snacks.nvim',
    },
  },

  -- Render markdown (used by CodeCompanion chat buffers, markdown files, etc.)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "codecompanion" },
  },

  -- Code Companion (AI assistant)
  {
    "olimorris/codecompanion.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp",
      "nvim-telescope/telescope.nvim",
    },
    keys = {
      { "<leader>a", "", desc = "AI/CodeCompanion", mode = { "n", "v" } },
      { "<leader>aa", "<cmd>CodeCompanionChat Toggle<cr>", desc = "Toggle chat", mode = { "n", "v" } },
      { "<leader>ac", "<cmd>CodeCompanionActions<cr>", desc = "Action palette", mode = { "n", "v" } },
      { "<leader>ai", "<cmd>CodeCompanion<cr>", desc = "Inline prompt", mode = { "n", "v" } },
      { "<leader>ax", "<cmd>CodeCompanionChat Add<cr>", desc = "Add selection to chat", mode = "v" },
      { "<leader>ae", "<cmd>CodeCompanion /explain<cr>", desc = "Explain code", mode = "v" },
      { "<leader>af", "<cmd>CodeCompanion /fix<cr>", desc = "Fix code", mode = "v" },
      { "<leader>at", "<cmd>CodeCompanion /tests<cr>", desc = "Generate tests", mode = "v" },
      -- ACP agents
      { "<leader>ao", "<cmd>CodeCompanionChat adapter=opencode<cr>", desc = "Chat: OpenCode (ACP)" },
      -- MCP
      { "<leader>am", "<cmd>MCPHub<cr>", desc = "Open MCP Hub" },
    },
    config = function()
      -- MCP servers are provided via mcphub.nvim's `codecompanion` extension
      -- (see the mcphub spec below), so no native `mcp` config is needed here.
      require("codecompanion").setup({
        interactions = {
          chat = {
            adapter = {
              name = "openrouter",
              model = "anthropic/claude-sonnet-4.5",
            },
          },
          inline = {
            adapter = {
              name = "openrouter",
              model = "anthropic/claude-sonnet-4.5",
            },
          },
          cmd = {
            adapter = {
              name = "openrouter",
              model = "openai/gpt-4.1-mini",
            },
          },
        },
        adapters = {
          http = {
            -- Default to OpenRouter for everything. Switch models on the fly in
            -- the chat buffer (the adapter auto-fetches OpenRouter's model list).
            -- Useful slugs: anthropic/claude-sonnet-4.5, anthropic/claude-opus-4.1,
            -- openai/gpt-4.1, openai/gpt-4.1-mini, deepseek/deepseek-chat,
            -- deepseek/deepseek-r1
            openrouter = function()
              return require("codecompanion.adapters").extend("openai_compatible", {
                env = {
                  url = "https://openrouter.ai/api",
                  api_key = "OPENROUTER_API_KEY",
                  chat_url = "/v1/chat/completions",
                  models_endpoint = "/v1/models",
                },
                schema = {
                  model = {
                    default = "anthropic/claude-sonnet-4.5",
                  },
                },
              })
            end,
          },
          -- ACP agents: open with `:CodeCompanionChat adapter=opencode` or
          -- via the <leader>ao keymap.
          acp = {
            -- OpenCode CLI (`/usr/bin/opencode`) works out of the box.
            opencode = function()
              return require("codecompanion.adapters").extend("opencode", {})
            end,
          },
        },
      })
    end,
  },

  -- MCP Hub (Model Context Protocol Hub)
  {
    "ravitemer/mcphub.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    build = "npm install -g mcp-hub@latest",
    config = function()
      require("mcphub").setup({
            system_prompt = function()
        local hub = require("mcphub").get_hub_instance()
        return hub and hub:get_active_servers_prompt() or ""
        end,
    extensions = {
        codecompanion = {
            show_result_in_chat = true, -- show MCP tool results in the chat buffer
            make_vars = true,           -- make MCP resources available as #variables
            make_slash_commands = true, -- make /slash commands from MCP server prompts
        }
    }
      })
    end,
  },

  {
  "folke/sidekick.nvim",
  opts = {
    -- add any options here
    cli = {
      mux = {
        backend = "zellij",
        enabled = true,
      },
    },
  },
  keys = {
    {
      "<tab>",
      function()
        -- if there is a next edit, jump to it, otherwise apply it if any
        if not require("sidekick").nes_jump_or_apply() then
          return "<Tab>" -- fallback to normal tab
        end
      end,
      expr = true,
      desc = "Goto/Apply Next Edit Suggestion",
    },
    {
      "<c-.>",
      function()
        require("sidekick.cli").focus()
      end,
      desc = "Sidekick Switch Focus",
      mode = { "n", "v" },
    },
    {
      "<leader>sa",
      function()
        require("sidekick.cli").toggle({ focus = true })
      end,
      desc = "Sidekick Toggle CLI",
      mode = { "n", "v" },
    },
    {
      "<leader>sc",
      function()
        require("sidekick.cli").toggle({ name = "claude", focus = true })
      end,
      desc = "Sidekick Claude Toggle",
      mode = { "n", "v" },
    },
    {
      "<leader>sg",
      function()
        require("sidekick.cli").toggle({ name = "grok", focus = true })
      end,
      desc = "Sidekick Grok Toggle",
      mode = { "n", "v" },
    },
    {
      "<leader>sp",
      function()
        require("sidekick.cli").select_prompt()
      end,
      desc = "Sidekick Ask Prompt",
      mode = { "n", "v" },
    },
  },
},

  -- AMP code
  {
  "sourcegraph/amp.nvim",
  branch = "main",
  lazy = false,
  opts = { auto_start = true, log_level = "info" },
},
}
