vim.pack.add({ "https://github.com/akinsho/toggleterm.nvim" })
require("toggleterm").setup({
  float_opts = { border = "curved" },
})

local Terminal = require("toggleterm.terminal").Terminal

local function lazyworktree_theme()
  return vim.o.background == "light" and "everforest-light" or "ember-dark"
end

local function open_worktree(path)
  vim.cmd.cd(path)
  vim.cmd.edit(path)
  vim.notify("Worktree: " .. path)
end

local worktree_term

local function lazyworktree_toggle()
  if worktree_term then
    worktree_term:toggle()
    return
  end

  local selection_file = vim.fn.tempname()
  worktree_term = Terminal:new({
    cmd = table.concat({
      "lazyworktree",
      "--theme",
      lazyworktree_theme(),
      "--output-selection",
      vim.fn.shellescape(selection_file),
    }, " "),
    direction = "float",
    hidden = true,
    on_exit = function()
      worktree_term = nil
      local ok, lines = pcall(vim.fn.readfile, selection_file)
      vim.fn.delete(selection_file)
      local path = ok and vim.trim(lines[1] or "") or ""
      if path ~= "" then
        vim.schedule(function()
          open_worktree(path)
        end)
      end
    end,
  })
  worktree_term:open()
end

vim.keymap.set("n", "<leader>lwt", lazyworktree_toggle, { desc = "[L]azy[W]ork[T]ree" })
