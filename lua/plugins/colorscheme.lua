local reload_ui = function(_)
  -- Check for modified buffers
  local modified_buffers = {}
  for _, buf in ipairs(vim.fn.getbufinfo()) do
    if buf.changed == 1 then
      table.insert(modified_buffers, buf.name)
    end
  end

  if #modified_buffers > 0 then
    local choice = vim.fn.confirm(
      "You have unsaved changes. Save before changing theme?",
      "&Yes\n&No\n&Cancel",
      1
    )
    if choice == 1 then
      vim.cmd "wa"
    elseif choice == 3 then
      return
    end
  end

  -- Close unnamed buffers
  local buffers = vim.api.nvim_list_bufs()

  for _, buf in ipairs(buffers) do
    if vim.api.nvim_buf_get_name(buf) == "" then
      if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
    end
  end

  -- Reload UI Plugins
  local lazy = require "lazy"
  local ui_plugins = {
    "render-markdown.nvim",
    "bufferline.nvim",
  }

  for _, plugin in ipairs(ui_plugins) do
    local plugin_info = lazy.plugins()[plugin]
    if plugin_info and plugin_info._.working then
      require("lazy").reload { plugins = { plugin } }
    end
  end

  vim.cmd "bufdo e"
end

-- The primary themes live in local checkouts under ~/Repos; fall back to a
-- bundled scheme on machines that do not have them.
local function apply_colorscheme(name, fallback)
  if not pcall(vim.cmd.colorscheme, name) then
    vim.cmd.colorscheme(fallback)
  end
end

return {
  {
    "f-person/auto-dark-mode.nvim",
    event = "VeryLazy",
    opts = {
      set_dark_mode = function()
        apply_colorscheme("ciapre", "tokyonight-night")
        vim.api.nvim_set_option_value("background", "dark", {})
        reload_ui()
      end,
      set_light_mode = function()
        apply_colorscheme("rose-pine-dawn", "tokyonight-day")
        vim.api.nvim_set_option_value("background", "light", {})
        reload_ui()
      end,
    },
  },
  {
    "folke/tokyonight.nvim",
    lazy = true,
  },
  {
    lazy = true,
    "neanias/everforest-nvim",
  },
  {
    lazy = true,
    "e-ink-colorscheme/e-ink.nvim",
  },
  {
    lazy = true,
    "cdmill/neomodern.nvim",
  },
  {
    lazy = true,
    "catppuccin/nvim",
    name = "catppuccin",
  },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  {
    lazy = false,
    "rktjmp/lush.nvim",
    { dir = "~/Repos/ciapre/", lazy = true },
    { dir = "~/Repos/lighty/", lazy = true },
  },
}
