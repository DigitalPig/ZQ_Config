return {
  -- Pi coding agent bridge
  {
    "carderne/pi-nvim",
    cmd = { "Pi", "PiSend", "PiSendFile", "PiSendSelection", "PiSendBuffer", "PiPing", "PiSessions" },
    opts = { set_default_keymaps = false },
    keys = {
      { "<leader>pp", "<cmd>Pi<cr>", desc = "Open Pi" },
      { "<leader>pf", "<cmd>PiSendFile<cr>", desc = "Send file to Pi" },
      { "<leader>ps", ":PiSendSelection<cr>", mode = "x", desc = "Send selection to Pi" },
      { "<leader>pb", "<cmd>PiSendBuffer<cr>", desc = "Send buffer to Pi" },
      { "<leader>pi", "<cmd>PiPing<cr>", desc = "Ping Pi" },
    },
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
    cmd = "Opencode",
    keys = {
      { "<leader>og", mode = { "n", "v" }, desc = "Toggle Opencode window" },
    },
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
        ft = { 'markdown', 'opencode_output' },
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
    cmd = {
      "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions",
      "CodeCompanionCodeReview", "CodeCompanionCmd", "CodeCompanionCLI",
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      "hrsh7th/nvim-cmp",
      "nvim-telescope/telescope.nvim",
      "ravitemer/mcphub.nvim",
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
      { "<leader>ad", "<cmd>CodeCompanionChat adapter=codex<cr>", desc = "Chat: Codex (ACP)" },
      { "<leader>ap", "<cmd>CodeCompanionChat adapter=pi<cr>", desc = "Chat: Pi (ACP)" },
      { "<leader>ag", "<cmd>CodeCompanionChat adapter=antigravity<cr>", desc = "Chat: Antigravity (ACP)" },
    },
    config = function()
      local function project_rules()
        local file = vim.api.nvim_buf_get_name(0)
        local start = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
        local path = vim.fs.find("AGENTS.md", { path = start, upward = true, type = "file" })[1]
        require("codecompanion.config").rules.project.files = path and { path } or {}
        return "project"
      end

      require("codecompanion").setup({
        rules = {
          project = { description = "Nearest AGENTS.md", files = {} },
          opts = {
            chat = { autoload = project_rules },
            inline = { autoload = project_rules },
          },
        },
        extensions = {
          mcphub = {
            callback = "mcphub.extensions.codecompanion",
            opts = {
              show_result_in_chat = true,
              make_vars = true,
              make_slash_commands = true,
            },
          },
        },
        interactions = {
          chat = {
            adapter = {
              name = "openrouter",
              model = "~deepseek/deepseek-flash-latest",
            },
          },
          inline = {
            adapter = {
              name = "openrouter",
              model = "~deepseek/deepseek-flash-latest",
            },
          },
          cmd = {
            adapter = {
              name = "openrouter",
              model = "~deepseek/deepseek-flash-latest",
            },
          },
        },
        adapters = {
          http = {
            openrouter = function()
              return require("codecompanion.adapters").extend("openrouter", {
                schema = {
                  model = {
                    default = "~deepseek/deepseek-flash-latest",
                  },
                },
              })
            end,
          },
          acp = {
            opencode = function()
              return require("codecompanion.adapters").extend("opencode", {})
            end,
            codex = function()
              return require("codecompanion.adapters.acp").extend("codex", {
                commands = { default = { "npx", "-y", "@agentclientprotocol/codex-acp@2.12.1" } },
                defaults = { auth_method = "chat-gpt" },
              })
            end,
            pi = function()
              local adapter = require("codecompanion.adapters.acp").extend("codex", {
                name = "pi",
                formatted_name = "Pi",
                commands = { default = { "npx", "-y", "pi-acp@0.0.35" } },
              })
              adapter.env = nil
              adapter.defaults.auth_method = nil
              return adapter
            end,
            antigravity = function()
              local adapter = require("codecompanion.adapters.acp").extend("codex", {
                name = "antigravity",
                formatted_name = "Antigravity",
                commands = { default = { "agy", "acp" } },
              })
              adapter.env = nil
              adapter.defaults.auth_method = nil
              return adapter
            end,
          },
        },
      })
    end,
  },

  -- MCP Hub (Model Context Protocol Hub)
  {
    "ravitemer/mcphub.nvim",
    cmd = "MCPHub",
    keys = {
      { "<leader>am", "<cmd>MCPHub<cr>", desc = "Open MCP Hub" },
    },
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    build = "npm install -g mcp-hub@latest",
    opts = {},
  },

  {
  "folke/sidekick.nvim",
  cmd = "Sidekick",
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
}
