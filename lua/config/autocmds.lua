-- Adjust padding on enter and load (use autocmd group)
local ui_group = vim.api.nvim_create_augroup("UIPadding", { clear = true })
vim.api.nvim_create_autocmd({ "UIEnter", "ColorScheme" }, {
  group = ui_group,
  callback = function()
    local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
    if normal.bg then
      io.write(string.format("\027]11;#%06x\027\\", normal.bg))
    end
  end,
})
vim.api.nvim_create_autocmd("UILeave", {
  group = ui_group,
  callback = function()
    io.write "\027]111\027\\"
  end,
})
vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "go",
    "lua",
    "python",
    "bash",
    "markdown",
    "yaml",
    "json",
    "terraform",
    "hcl",
    "rust",
    "javascript",
    "typescript",
    "typescriptreact",
  },
  callback = function()
    vim.treesitter.start()
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
