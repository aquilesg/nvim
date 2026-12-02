--- Telescope picker over vault notes, matching on id, aliases and ticket numbers.
local M = {}

local vault = require "config.obsidian"

---@param val any
---@return string[]
local function as_list(val)
  if val == nil then
    return {}
  end
  if type(val) ~= "table" then
    val = { val }
  end
  local out = {}
  for _, v in ipairs(val) do
    local s = vim.trim(tostring(v)):gsub('^"(.*)"$', "%1")
    if s ~= "" then
      out[#out + 1] = s
    end
  end
  return out
end

---@return table[]
local function collect()
  local Note = require "obsidian.note"
  local root = vault.vault_dir()
  local out = {}
  for name, ftype in vim.fs.dir(root, { depth = math.huge }) do
    local first = name:match "^([^/]+)" or name
    if
      ftype == "file"
      and vim.endswith(name, ".md")
      and first:sub(1, 1) ~= "."
      and first ~= vault.template_dir
    then
      local path = vim.fs.joinpath(root, name)
      local ok, note = pcall(Note.from_file, path)
      if ok then
        local tickets = as_list(note.metadata and note.metadata.ticket_number)
        local aliases = as_list(note.aliases)
        tickets = vim.tbl_filter(function(t)
          return t ~= "FOO"
        end, tickets)
        local id = note.id and tostring(note.id) or vim.fn.fnamemodify(name, ":t:r")
        out[#out + 1] = {
          path = path,
          rel = name,
          id = id,
          display = table.concat(
            vim.list_extend(
              vim.list_extend({ id }, tickets),
              aliases
            ),
            "  "
          ),
        }
      end
    end
  end
  table.sort(out, function(a, b)
    return a.id < b.id
  end)
  return out
end

function M.pick()
  local pickers = require "telescope.pickers"
  local finders = require "telescope.finders"
  local conf = require("telescope.config").values

  pickers
    .new({}, {
      prompt_title = "Notes by alias / ticket",
      finder = finders.new_table {
        results = collect(),
        entry_maker = function(e)
          return {
            value = e,
            display = e.display,
            ordinal = e.display,
            path = e.path,
          }
        end,
      },
      sorter = conf.generic_sorter {},
      previewer = conf.file_previewer {},
    })
    :find()
end

return M
