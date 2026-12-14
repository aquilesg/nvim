if vim.env.PROF then
  local snacks = vim.fn.stdpath "data" .. "/lazy/snacks.nvim"
  vim.opt.rtp:append(snacks)
  require("snacks.profiler").startup {
    startup = {
      event = "VimEnter",
    },
  }
end

require "config.lazy"
require("gtui").setup()
require("mermaid_pop").setup()
require "config.options"
require "config.autocmds"
require "config.keymaps"
require "config.buffers"
