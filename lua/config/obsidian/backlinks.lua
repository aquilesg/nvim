--- Backlinks picker that shows which note each link lives in.
local M = {}

function M.pick()
  local api = require "obsidian.api"
  local picker = require "obsidian.picker"
  require "obsidian.lsp.handlers._references"(nil, { tag = false }, function(_, locations)
    local items = vim.lsp.util.locations_to_items(locations or {}, "utf-8")
    if #items == 0 then
      return vim.notify "No backlinks found"
    end
    picker.select(items, {
      prompt = "Backlinks",
      format_item = function(item)
        local name = vim.fn.fnamemodify(item.filename, ":t:r")
        return ("%s:%d  %s"):format(name, item.lnum, vim.trim(item.text or ""))
      end,
      preview_item = function(entry)
        local preview = picker.preview_path(entry.filename)
        preview.pos = { entry.lnum or 1, math.max((entry.col or 1) - 1, 0) }
        return preview
      end,
    }, function(choices)
      if choices and choices[1] then
        api.open_note(choices[1])
      end
    end)
  end)
end

return M
