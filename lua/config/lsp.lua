-- LSP + formatting

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig", -- sets sensible default configs for any LSP server
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim", -- allows us to define "ensure_installed" for mason
  "https://github.com/mason-org/mason-lspconfig.nvim", -- bridge mason names to lspconfig so we get defaults automatically
  "https://github.com/stevearc/conform.nvim",
})

---@type table<string, vim.lsp.Config>
local servers = {
  elmls = {},

  nil_ls = {},

  ts_ls = {},

  svelte = {},

  tailwindcss = {},

  emmet_language_server = {},

  tinymist = {},

  gopls = {
    settings = {
      gopls = {
        gofumpt = true,
        staticcheck = true,
        usePlaceholders = true,
        completeUnimported = true,
      },
    },
  },

  -- Special Lua Config, as recommended by neovim help docs
  lua_ls = {
    on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if
          path ~= vim.fn.stdpath("config")
          and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
        then
          return
        end
      end

      local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
      client.config.settings.Lua = vim.tbl_deep_extend("force", current_settings.Lua, {
        runtime = {
          version = "LuaJIT",
          path = { "lua/?.lua", "lua/?/init.lua" },
        },
        workspace = {
          checkThirdParty = false,
          -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
          --  See https://github.com/neovim/nvim-lspconfig/issues/3189
          library = vim.api.nvim_get_runtime_file("", true),
        },
      })
    end,
    ---@type lspconfig.settings.lua_ls
    settings = {
      Lua = {
        format = { enable = false }, -- Disable formatting (formatting is done by stylua)
      },
    },
  },
}

local formatters = {
  -- TS
  "eslint",
  "eslint_d",
  "prettierd",
  "tailwindcss-language-server",

  -- Lua
  "stylua",

  -- Nix
  "alejandra",

  -- Go
  "goimports",
  "gofumpt",
}

local linters = {
  -- Go (used by vim-go's :GoMetaLinter/:GoLint)
  "golangci-lint",
}

-- install all servers + formatters/linters
require("mason").setup({})
local ensure_installed = vim.list_extend(vim.tbl_keys(servers), formatters)
ensure_installed = vim.list_extend(ensure_installed, linters)
require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

-- enable the servers
for name, server in pairs(servers) do
  vim.lsp.config(name, server)
  vim.lsp.enable(name)
end

-- enable formatters
require("conform").setup({
  notify_on_error = false,

  formatters_by_ft = {
    lua = { "stylua" },
    typescript = { "prettierd" },
    typescriptreact = { "prettierd" },
    javascriptreact = { "prettierd" },
    javascript = { "prettierd" },
    svelte = { "prettierd" },
    nix = { "alejandra" },
    go = { "goimports", "gofumpt" },
  },

  format_on_save = {
    -- These options will be passed to conform.format()
    timeout_ms = 500,
    lsp_format = "fallback",
  },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
  callback = function(event)
    -- NOTE: Remember that Lua is a real programming language, and as such it is possible
    -- to define small helper and utility functions so you don't have to repeat yourself.
    --
    -- In this case, we create a function that lets us more easily define mappings specific
    -- for LSP related items. It sets the mode, buffer and description for us each time.
    local map = function(keys, func, desc, mode)
      mode = mode or "n"
      vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end

    -- Rename the variable under your cursor.
    --  Most Language Servers support renaming across files, etc.
    map("grn", vim.lsp.buf.rename, "[R]e[n]ame")

    -- Execute a code action, usually your cursor needs to be on top of an error
    -- or a suggestion from your LSP for this to activate.
    map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })

    map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")

    -- The following two autocommands are used to highlight references of the
    -- word under your cursor when your cursor rests there for a little while.
    --    See `:help CursorHold` for information about when this is executed
    --
    -- When you move your cursor, the highlights will be cleared (the second autocommand).
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/documentHighlight", event.buf) then
      local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
      vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd("LspDetach", {
        group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
        callback = function(event2)
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
        end,
      })
    end

    -- The following code creates a keymap to toggle inlay hints in your
    -- code, if the language server you are using supports them
    --
    -- This may be unwanted, since they displace some of your code
    if client and client:supports_method("textDocument/inlayHint", event.buf) then
      map("<leader>th", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
      end, "[T]oggle Inlay [H]ints")
    end

    -- Tinymist: live browser preview and PDF export (via LSP commands).
    -- `tinymist.startDefaultPreview` opens the builtin SVG preview server
    -- (no CLI needed); `tinymist.exportPdf` shells out to the `typst` binary.
    --
    -- A browsing preview follows tinymist's *focused* document, which nvim
    -- never reports: opening or focusing any other .typ buffer silently
    -- redirects the preview and it breaks on non-main files. Pin the current
    -- file as main first — the user pin always wins over the preview's
    -- focus-following. `<leader>tu` unpins.
    if client and client.name == "tinymist" then
      map("<leader>tp", function()
        local bufnr = vim.api.nvim_get_current_buf()
        local path = vim.api.nvim_buf_get_name(bufnr)
        local function preview()
          client:exec_cmd({
            title = "Preview",
            command = "tinymist.startDefaultPreview",
          }, { bufnr = bufnr })
        end
        if path == "" then
          -- Unsaved buffer: nothing to pin, just start the preview.
          return preview()
        end
        client:exec_cmd({
          title = "Pin Main",
          command = "tinymist.pinMain",
          arguments = { path },
        }, { bufnr = bufnr }, function(err)
          if err then
            vim.notify("tinymist pin failed: " .. tostring(err.message or err), vim.log.levels.ERROR)
            return
          end
          preview()
        end)
      end, "[T]inymist [P]review (pin main + open)")

      map("<leader>tu", function()
        client:exec_cmd({
          title = "Unpin Main",
          command = "tinymist.pinMain",
          arguments = { vim.v.null },
        }, { bufnr = 0 })
      end, "[T]inymist [U]npin main")

      map("<leader>te", function()
        vim.lsp.buf_request(0, "workspace/executeCommand", {
          command = "tinymist.exportPdf",
          arguments = { vim.uri_from_bufnr(0) },
        })
      end, "[T]inymist [E]xport PDF")
    end
  end,
})
