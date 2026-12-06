vim.pack.add({
  "https://github.com/esmuellert/codediff.nvim",
})
require("codediff").setup({})

vim.keymap.set("n", "<leader>gc", "<cmd>CodeDiff<CR>", { desc = "[G]it [C]odeDiff" })
vim.keymap.set("n", "<leader>gh", "<cmd>CodeDiff history %<CR>", { desc = "[G]it file [H]istory (CodeDiff)" })
vim.keymap.set("x", "<leader>gh", ":CodeDiff history<CR>", { desc = "[G]it line [H]istory (CodeDiff)" })
