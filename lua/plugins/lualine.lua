local is_mac = require("config.platform").is_mac

local function optional(module)
  local ok, mod = pcall(require, module)
  return ok and mod or nil
end

return {
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-tree/nvim-web-devicons",
      "folke/noice.nvim",
      "franco-ruggeri/codecompanion-lualine.nvim",
      "justinhj/battery.nvim",
    },
    event = "UIEnter",
    config = function(_, opts)
      -- Both shell out to macOS-only binaries (`obsidian` from Homebrew,
      -- `ipconfig getsummary`), so skip their polling timers elsewhere.
      if is_mac then
        local pomodoro = optional "config.obsidian.pomodoro"
        if pomodoro then
          pomodoro.setup()
        end
        local wifi = optional "config.wifi"
        if wifi then
          wifi.setup { update_rate_seconds = 30 }
        end
      end
      require("battery").setup { update_rate_seconds = 30 }
      require("lualine").setup(opts)
    end,
    opts = {
      options = {
        globalstatus = true,
      },
      sections = {
        lualine_b = { "branch", "diagnostics" },
        lualine_z = {
          "location",
          {
            function()
              local segments = {}
              if is_mac then
                segments[#segments + 1] = require("config.wifi").statusline()
                  or ""
              end
              segments[#segments + 1] = require("battery").get_status_line()
                or ""
              segments[#segments + 1] = os.date "%H:%M"
              local parts = {}
              for _, seg in ipairs(segments) do
                seg = vim.trim(seg)
                if seg ~= "" then
                  parts[#parts + 1] = seg
                end
              end
              return table.concat(parts, "   ")
            end,
          },
        },
        lualine_x = {
          "codecompanion",
          {
            function()
              local pomodoro = optional "config.obsidian.pomodoro"
              return pomodoro and pomodoro.statusline() or ""
            end,
            cond = function()
              if not is_mac then
                return false
              end
              local pomodoro = optional "config.obsidian.pomodoro"
              return pomodoro ~= nil and pomodoro.cache.status ~= "stopped"
            end,
          },
          {
            function()
              local buf_clients = vim.lsp.get_clients { bufnr = 0 }
              if #buf_clients == 0 then
                return ""
              end
              local buf_client_names = {}
              for _, client in pairs(buf_clients) do
                table.insert(buf_client_names, " " .. client.name)
              end
              return table.concat(buf_client_names, ", ")
            end,
            icon = "LSP(s):",
            cond = function()
              local buf_clients = vim.lsp.get_clients { bufnr = 0 }
              return #buf_clients > 0
            end,
          },
          {
            function()
              return require("noice").api.status.mode.get()
            end,
            cond = function()
              return require("noice").api.status.mode.has()
            end,
            color = { gui = "bold" },
          },
          {
            function()
              local ft = vim.bo.filetype
              if ft == "toggleterm" then
                local num = vim.b.toggle_number or ""
                return "terminal (" .. num .. ")"
              end
              return ""
            end,
            cond = function()
              return vim.bo.filetype == "toggleterm"
            end,
            icon = "",
          },
        },
      },
    },
  },
}
