return {
  {
    -- Scopes the buffer list per tabpage, so bufferline only shows the
    -- buffers opened in the current tab.
    "tiagovla/scope.nvim",
    lazy = false,
    opts = {},
  },
  {
    event = "VeryLazy",
    "stevearc/resession.nvim",
    opts = {
      extensions = { scope = {} },
    },
    keys = {
      {
        "<leader>ss",
        function()
          local resession = require "resession"
          local bufnr = vim.api.nvim_get_current_buf()
          local clients = vim.lsp.get_clients { bufnr = bufnr }

          for _, client in ipairs(clients) do
            vim.lsp.stop_client(client.id, true)
          end

          resession.save()
        end,
        desc = "Save Session",
      },
      {
        "<leader>sl",
        function()
          local resession = require "resession"
          resession.load()
          for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
            if
              vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].buflisted
            then
              vim.api.nvim_exec_autocmds("FileType", { buffer = bufnr })
            end
          end
        end,
        desc = "Load Session",
      },
      {
        "<leader>sd",
        function()
          local resession = require "resession"
          resession.delete()
        end,
        desc = "Delete Session",
      },
    },
  },
}
