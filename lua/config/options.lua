-- Editor options (grouped for clarity)
vim.opt.wrap = false
vim.opt.cmdheight = 0
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.softtabstop = 2
vim.opt.fillchars:append { eob = " " }
vim.opt.termguicolors = true
vim.opt.listchars = { space = "·", tab = "->" }
vim.opt.list = true

-- Window options
vim.wo.number = true
vim.wo.relativenumber = true

-- Clipboard (set globally)
vim.opt.clipboard = "unnamed"

-- Diagnostics
vim.diagnostic.config {
  virtual_lines = false,
}

-- Disable netrw (for nvim-tree)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Editing behavior
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 250
