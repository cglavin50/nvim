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
  "https://github.com/catppuccin/nvim",
  "https://github.com/EdenEast/nightfox.nvim",
  "https://github.com/nyoom-engineering/oxocarbon.nvim",
  "https://github.com/projekt0n/github-nvim-theme",
  "https://github.com/yazeed1s/oh-lucy.nvim",
  "https://github.com/sainnhe/edge",
  { src = "https://github.com/ember-theme/nvim", name = "ember" },
  "https://github.com/daedlock/matugen.nvim",
})

-- Wallpaper-adaptive colorscheme driven by matugen (see
-- ~/dotfiles/modules/programs/matugen/). Reads the Material You JSON
-- template emitted by the `nvim` matugen template and hot-reloads on change.
require("matugen").setup({
  colors_path = "~/.config/matugen/colors.json",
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
      name = "Edge Light",
      colorscheme = "edge",
      before = [[
        vim.opt.background = 'light'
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
      name = "Duskfox",
      colorscheme = "duskfox",
      before = [[
        vim.o.background = "dark"
      ]],
    },
    {
      name = "Catppuccin Latte",
      colorscheme = "catppuccin",
      before = [[
        vim.o.background = "light"
      ]],
    },
    {
      name = "Catppuccin Mocha",
      colorscheme = "catppuccin",
      before = [[
        vim.o.background = "dark"
      ]],
    },
    {
      name = "Oh Lucy",
      colorscheme = "oh-lucy",
      before = [[
          vim.o.background = "dark"
        ]],
    },
    {
      name = "OXO Carbon Light",
      colorscheme = "oxocarbon",
      before = [[
        vim.o.background = "light"
      ]],
    },
    {
      name = "OXO Carbon Dark",
      colorscheme = "oxocarbon",
      before = [[
        vim.o.background = "dark"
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
    {
      name = "Matugen Light",
      colorscheme = "matugen",
      before = [[
        vim.o.background = "light"
      ]],
    },
    {
      name = "Matugen Dark",
      colorscheme = "matugen",
      before = [[
        vim.o.background = "dark"
      ]],
    },
  },
})
vim.keymap.set("n", "<leader>sT", "<cmd>Themery<CR>", { desc = "[S]earch [T]hemes (themary)" })
