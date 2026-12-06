-- general UI management

vim.pack.add({
  { src = "https://github.com/nvim-mini/mini.nvim", version = "stable" },
})

require("mini.diff").setup({
  view = {
    style = "sign",
  },
})

require("mini.icons").setup()
-- Used for backwards compatibility with plugins that require `nvim-web-devicons` (e.g. telescope.nvim)
MiniIcons.mock_nvim_web_devicons()

-- TODO: write statusline.lua and extend as standalone
local statusline = require("mini.statusline")
statusline.setup({ use_icons = vim.g.have_nerd_font })
statusline.section_location = function()
  return "%2l:%-2v"
end -- cursor as LINE:COLUMN

vim.pack.add({
  "https://github.com/zaldih/themery.nvim",
  "https://github.com/sainnhe/everforest",
  "https://github.com/projekt0n/github-nvim-theme",
  { src = "https://github.com/ember-theme/nvim", name = "ember" },
})

-- Using before and after.
require("themery").setup({
  themes = {
    {
      name = "GitHub Dark",
      colorscheme = "github_dark",
      before = [[
        vim.opt.background = "dark"
      ]],
    },
    {
      name = "Everforest Light",
      colorscheme = "everforest",
      before = [[
        vim.g.everforest_background = "hard"
        vim.opt.background = "light"
      ]],
    },
    {
      name = "Ember Light",
      colorscheme = "ember-light",
      before = [[
        vim.o.background = "light"
      ]],
    },
    {
      name = "Ember Dark",
      colorscheme = "ember",
      before = [[
        vim.o.background = "dark"
      ]],
    },
  },
})
vim.keymap.set("n", "<leader>sT", "<cmd>Themery<CR>", { desc = "[S]earch [T]hemes (themary)" })
