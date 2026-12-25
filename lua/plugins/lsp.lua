local mason_servers = { "ruff", "ty", "lua_ls", "texlab" }

return {
  -- LSP Configuration
  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })

      -- Lua LSP specific configuration
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = {
              version = "LuaJIT",
            },
            diagnostics = {
              globals = { "vim" },
            },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
            telemetry = {
              enable = false,
            },
          },
        },
      })
      require("mason-lspconfig").setup({
        ensure_installed = mason_servers,
        automatic_enable = mason_servers, -- Rustaceanvim starts rust-analyzer.
      })
    end,
  },

  -- Mason (LSP installer)
  {
    "williamboman/mason.nvim",
    cmd = "Mason",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup({
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      })
    end,
  },

  -- Treesitter (main branch required for Neovim 0.12+)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
      { "nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
    },
    config = function()
      require("nvim-treesitter").setup()

      require("nvim-treesitter").install({
        "bash", "c", "html", "javascript", "json", "lua", "luadoc", "luap",
        "markdown", "markdown_inline", "python", "query", "regex",
        "tsx", "typescript", "vim", "vimdoc", "yaml", "rust", "julia", "r", "latex",
      })

      -- Leave built-in syntax enabled when no highlighting query is available.
      vim.api.nvim_create_autocmd("FileType", {
        callback = function()
          local lang = vim.treesitter.language.get_lang(vim.bo.filetype) or vim.bo.filetype
          if vim.treesitter.query.get(lang, "highlights") then
            pcall(vim.treesitter.start)
          end
        end,
      })

      -- Textobjects configuration
      require("nvim-treesitter-textobjects").setup({
        select = { lookahead = true },
        move = { set_jumps = true },
      })

      -- Textobject select keymaps
      local select = require("nvim-treesitter-textobjects.select")
      vim.keymap.set({ "x", "o" }, "af", function() select.select_textobject("@function.outer", "textobjects") end)
      vim.keymap.set({ "x", "o" }, "if", function() select.select_textobject("@function.inner", "textobjects") end)
      vim.keymap.set({ "x", "o" }, "ac", function() select.select_textobject("@class.outer", "textobjects") end)
      vim.keymap.set({ "x", "o" }, "ic", function() select.select_textobject("@class.inner", "textobjects") end)

      -- Textobject move keymaps
      local move = require("nvim-treesitter-textobjects.move")
      vim.keymap.set({ "n", "x", "o" }, "]m",  function() move.goto_next_start("@function.outer", "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "]]",  function() move.goto_next_start("@class.outer",    "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "]M",  function() move.goto_next_end("@function.outer",   "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "][",  function() move.goto_next_end("@class.outer",      "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "[m",  function() move.goto_previous_start("@function.outer", "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "[[",  function() move.goto_previous_start("@class.outer",    "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "[M",  function() move.goto_previous_end("@function.outer",   "textobjects") end)
      vim.keymap.set({ "n", "x", "o" }, "[]",  function() move.goto_previous_end("@class.outer",      "textobjects") end)
    end,
  },
}
