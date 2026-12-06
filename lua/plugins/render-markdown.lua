vim.pack.add({
  "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

require("render-markdown").setup({
  file_types = { "markdown" },
  completions = { lsp = { enabled = true } },
  checkbox = {
    custom = {
      in_progress = { raw = "[~]", rendered = "\u{f0954} ", highlight = "RenderMarkdownWarn" },
      important = { raw = "[!]", rendered = "\u{f0026} ", highlight = "RenderMarkdownError" },
    },
  },
})

vim.keymap.set("n", "<leader>tm", "<cmd>RenderMarkdown buf_toggle<CR>", { desc = "[T]oggle [M]arkdown render" })
