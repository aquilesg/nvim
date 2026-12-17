--- Pushes note status changes to the Jira ticket in the note's frontmatter.
local vault = require "config.obsidian"

local M = {}

--- Calls fn(ticket) with the ticket_number from the note's frontmatter,
--- prompting when there are several.
---@param fn fun(ticket: string)
---@param silent? boolean # no warning when the note has no ticket
function M.with_note_ticket(fn, silent)
  local lines = vim.api.nvim_buf_get_lines(0, 0, 60, false)
  local tickets = {}
  if lines[1] == "---" then
    local in_list = false
    for i = 2, #lines do
      local line = lines[i]
      if line == "---" then
        break
      end
      local inline = line:match "^ticket_number:%s*(%S.*)$"
      if inline then
        for item in inline:gsub("[%[%]\"']", ""):gmatch "[^,%s]+" do
          table.insert(tickets, item)
        end
        in_list = false
      elseif line:match "^ticket_number:%s*$" then
        in_list = true
      elseif in_list then
        local item = line:match "^%s*-%s*(.-)%s*$"
        if item and item ~= "" then
          table.insert(tickets, (item:gsub("[\"']", "")))
        else
          in_list = false
        end
      end
    end
  end

  if #tickets == 0 then
    if not silent then
      vim.notify("No ticket_number in frontmatter", vim.log.levels.WARN)
    end
  elseif #tickets == 1 then
    fn(tickets[1])
  else
    vim.ui.select(tickets, { prompt = "Jira ticket" }, function(choice)
      if choice then
        fn(choice)
      end
    end)
  end
end

local function transition(api, key, targets)
  api.get_transitions(key, function(transitions, err)
    vim.schedule(function()
      if err then
        vim.notify("Jira transitions: " .. err, vim.log.levels.ERROR)
        return
      end
      for _, t in ipairs(transitions) do
        local to = t.to and t.to.name or t.name
        if vim.tbl_contains(targets, to) then
          api.transition_issue(key, t.id, function(_, t_err)
            vim.schedule(function()
              if t_err then
                vim.notify("Jira status: " .. t_err, vim.log.levels.ERROR)
              else
                vim.notify(key .. " -> " .. to)
              end
            end)
          end)
          return
        end
      end
      vim.notify(
        key .. ": no transition to " .. table.concat(targets, "/"),
        vim.log.levels.WARN
      )
    end)
  end)
end

--- Transition the note's ticket for `note_status`; assigns it to me on In
--- Progress. Silent no-op without a token, a ticket or a mapped status.
---@param note_status string
function M.sync(note_status)
  local targets = vault.jira_transitions[note_status]
  if not targets or (os.getenv "JIRA_API_TOKEN" or "") == "" then
    return
  end
  M.with_note_ticket(function(key)
    local api = require "jira.jira-api.api"
    if note_status ~= vault.status.in_progress then
      return transition(api, key, targets)
    end
    api.get_myself(function(me, err)
      vim.schedule(function()
        if err or not me then
          vim.notify("Jira myself: " .. tostring(err), vim.log.levels.ERROR)
          return
        end
        api.assign_issue(key, me.accountId, function(_, a_err)
          vim.schedule(function()
            if a_err then
              vim.notify("Jira assign: " .. a_err, vim.log.levels.ERROR)
            end
            transition(api, key, targets)
          end)
        end)
      end)
    end)
  end, true)
end

return M
