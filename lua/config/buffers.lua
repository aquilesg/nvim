local is_in_brain = require("config.obsidian").is_in_brain

-- Effective filetype for the command: brain-vault markdown notes are grouped
-- under a synthetic "brain" filetype so they can be listed/closed separately.
local function effective_filetype(buf)
  local ft = vim.bo[buf].filetype
  if ft == "markdown" and is_in_brain(buf) then
    return "brain"
  end
  return ft
end

vim.api.nvim_create_user_command("CloseFiletypeBuffers", function()
  local filetypes = {}
  for _, buf in ipairs(vim.fn.range(1, vim.fn.bufnr "$")) do
    -- Check if the buffer is valid and listed
    if vim.api.nvim_buf_is_valid(buf) and vim.fn.buflisted(buf) == 1 then
      local bufname = vim.fn.bufname(buf)
      if bufname ~= "" then
        local ft = effective_filetype(buf)
        if not vim.tbl_contains(filetypes, ft) then
          table.insert(filetypes, ft)
        end
      end
    end
  end

  local ft_message = "Available filetypes:\n"
  for i, ft in ipairs(filetypes) do
    ft_message = ft_message .. tostring(i) .. ": " .. ft .. "\n"
  end

  vim.notify(ft_message, vim.log.levels.INFO, {})

  local selected_num = tonumber(
    vim.fn.input "Enter the number corresponding to the filetype to close buffers: "
  )

  if selected_num == nil or selected_num < 1 or selected_num > #filetypes then
    print "Invalid selection"
    return
  end

  local selected_ft = filetypes[selected_num]

  for _, buf in ipairs(vim.fn.range(1, vim.fn.bufnr "$")) do
    -- Verify the buffer again before proceeding
    if
      vim.api.nvim_buf_is_valid(buf)
      and vim.fn.buflisted(buf) == 1
      and effective_filetype(buf) == selected_ft
    then
      vim.cmd("bdelete " .. buf)
    end
  end
end, {})
