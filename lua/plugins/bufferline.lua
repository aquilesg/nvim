local is_brain = require("config.obsidian").is_in_brain

return {
  {
    "akinsho/bufferline.nvim",
    keys = {
      {
        "<Tab>",
        "<cmd> BufferLineCycleNext <cr>",
        desc = "Cycle Bufferline Next",
      },
      {
        "<S-Tab>",
        "<cmd> BufferLineCyclePrev <cr>",
        desc = "Cycle Bufferline Next",
      },
      {
        "<leader>Tn",
        function()
          vim.ui.input({ prompt = "Tab name: " }, function(name)
            vim.cmd.tabnew()
            if name and name ~= "" then
              require("bufferline.tabpages").rename_tab(0, name)
            end
          end)
        end,
        desc = "New named tab",
      },
      {
        "<leader>Tr",
        function()
          vim.ui.input(
            { prompt = "Rename tab: ", default = vim.t.name },
            function(name)
              if name then
                require("bufferline.tabpages").rename_tab(0, name)
              end
            end
          )
        end,
        desc = "Rename current tab",
      },
    },
    version = "*",
    event = "UIEnter",
    dependencies = "nvim-tree/nvim-web-devicons",
    config = function()
      local bufferline = require "bufferline"

      -- Build a bufferline group matching any of `exts`. The icon is taken
      -- from `icon` when given, otherwise auto-derived from nvim-web-devicons
      -- so a new language automatically gets its icon.
      local function ext_group(label, exts, icon)
        local set = {}
        for _, e in ipairs(exts) do
          set[e] = true
        end
        if not icon then
          local devicons = require "nvim-web-devicons"
          icon = devicons.get_icon("file." .. exts[1], exts[1], {
            default = true,
          })
        end
        return {
          name = icon and (icon .. " " .. label) or label,
          matcher = function(buf)
            local ext = vim.api.nvim_buf_get_name(buf.id):match "%.([^./]+)$"
            return ext ~= nil and set[ext] == true
          end,
        }
      end

      -- Add a language: one line here. Third element pins an icon; omit it to
      -- auto-derive one from nvim-web-devicons.
      local ext_groups = {
        { "Infra", { "tf" } },
        { "Configs", { "yaml", "yml" } },
        { "Go", { "go" } },
        { "Python", { "py" } },
        { "Bash", { "sh" } },
        { "Lua", { "lua" } },
      }

      -- Groups that key off something other than a file extension stay
      -- hand-written; the extension-based ones are generated below.
      local group_items = {
        {
          name = " PRs",
          matcher = function(buf)
            return vim.api.nvim_get_option_value("filetype", {
              buf = buf.id,
            }) == "octo"
          end,
        },
        {
          name = " Brain",
          matcher = function(buf)
            return vim.api.nvim_buf_get_name(buf.id):match "%.md$"
              and is_brain(buf.id)
          end,
        },
        {
          name = "󰈙 Docs",
          matcher = function(buf)
            local get_buf = vim.api.nvim_buf_get_name
            return (
              get_buf(buf.id):match "%.md$"
              or get_buf(buf.id):match "%.txt$"
            ) and not is_brain(buf.id)
          end,
        },
      }
      for _, g in ipairs(ext_groups) do
        table.insert(group_items, ext_group(g[1], g[2], g[3]))
      end

      bufferline.setup {
        options = {
          name_formatter = function(buf)
            local name = vim.b[buf.bufnr] and vim.b[buf.bufnr].obsidian_alias
              or buf.name
            local devicons = require "nvim-web-devicons"
            local icon, _ =
              devicons.get_icon(buf.name, buf.extension, { default = true })
            if icon then
              name = name .. " " .. icon
            end
            return name
          end,
          style_preset = bufferline.style_preset.default,
          themable = false,
          indicator = {
            style = "underline",
          },
          modified_icon = "󰳼 ",
          offsets = {
            {
              filetype = "NvimTree",
              text = "  File Explorer",
              text_align = "left",
              separator = true,
            },
          },
          separator_style = "slope",
          color_icons = false,
          groups = {
            items = group_items,
          },
        },
      }
    end,
  },
}
