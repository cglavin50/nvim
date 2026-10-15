vim.pack.add({
  "https://github.com/fatih/vim-go",
})

-- gopls, goimports, and gofumpt are already managed by nvim-lspconfig +
-- conform.nvim (see config/lsp.lua). vim-go defaults to spawning its own
-- gopls instance and formatting/completing through it, which would run a
-- second gopls process and double-format/double-complete every buffer.
-- Disable vim-go's LSP-overlapping features and keep it for what
-- lspconfig/conform don't cover: enhanced syntax highlighting, text
-- objects, :GoBuild/:GoTest/:GoCoverage, struct tag tools, and the
-- debugger.

-- Don't let vim-go start/own a second gopls.
vim.g.go_gopls_enabled = 0

-- gopls (via nvim-lspconfig) already drives completion, hover, and
-- go-to-definition/implementation/references/rename through the
-- standard LSP keymaps (K, grn, gra, gri, grr, CTRL-]). Don't let vim-go
-- fight over 'omnifunc', 'keywordprg', gd, or CTRL-].
vim.g.go_code_completion_enabled = 0
vim.g.go_doc_keywordprg_enabled = 0
vim.g.go_def_mapping_enabled = 0

-- conform.nvim already runs goimports + gofumpt on save. Disable vim-go's
-- own autosave formatting so a buffer isn't formatted twice, but keep
-- :GoFmt/:GoImports working standalone against the already-installed
-- goimports binary (not gopls, since vim-go's gopls is disabled above).
vim.g.go_fmt_autosave = 0
vim.g.go_imports_autosave = 0
vim.g.go_mod_fmt_autosave = 0
vim.g.go_fmt_command = "goimports"
vim.g.go_imports_mode = "goimports"

-- vim-go resolves tool binaries (goimports, golangci-lint, ...) by
-- prepending g:go_bin_path (GOBIN, default ~/go/bin) ahead of $PATH, so a
-- stray `go install`'d binary in GOBIN would silently shadow Mason's copy
-- even though both are on $PATH. mason.nvim already prepends its own bin
-- dir to $PATH on setup (how conform finds "stylua"/"prettierd" by name),
-- so disabling this keeps Mason as the single source of truth for every
-- Go tool vim-go shells out to.
vim.g.go_search_bin_path_first = 0

-- gopls already reports vet + staticcheck diagnostics inline (see
-- config/lsp.lua gopls settings), so don't duplicate that with vim-go's
-- own diagnostic highlighting or run the metalinter on every save.
-- golangci-lint still adds checks gopls doesn't (errcheck, etc.) and is
-- available on demand via :GoMetaLinter/:GoLint/:GoVet.
vim.g.go_highlight_diagnostic_errors = 0
vim.g.go_highlight_diagnostic_warnings = 0
vim.g.go_metalinter_command = "golangci-lint"
vim.g.go_metalinter_autosave = 0

-- Syntax highlighting is additive on top of treesitter/LSP semantic
-- tokens and the main reason to keep vim-go around; turn on the full set.
vim.g.go_highlight_types = 1
vim.g.go_highlight_fields = 1
vim.g.go_highlight_functions = 1
vim.g.go_highlight_function_parameters = 1
vim.g.go_highlight_function_calls = 1
vim.g.go_highlight_operators = 1
vim.g.go_highlight_extra_types = 1
vim.g.go_highlight_build_constraints = 1
vim.g.go_highlight_generate_tags = 1
vim.g.go_highlight_variable_declarations = 1
vim.g.go_highlight_variable_assignments = 1
vim.g.go_highlight_format_strings = 1
vim.g.go_highlight_string_spellcheck = 1
