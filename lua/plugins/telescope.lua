return {
  "nvim-telescope/telescope.nvim",
  opts = {
    pickers = {
      find_files = {
        theme = "dropdown",
      },
      live_grep = {
        theme = "dropdown",
      },
    },
  },
  config = function(_, opts)
    local telescope = require "telescope"
    telescope.setup(opts)
    -- Native build can fail (no compiler); telescope still works without it.
    pcall(telescope.load_extension, "fzf")
  end,
  dependencies = {
    "nvim-telescope/telescope-live-grep-args.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  keys = {
    {
      "<leader>fb",
      function()
        require("telescope.builtin").buffers()
      end,
      desc = "Buffers",
    },
    {
      "<leader>ff",
      function()
        require("telescope.builtin").find_files {
          no_ignore = true,
        }
      end,
      desc = "Find Files",
    },
    {
      "<leader>fF",
      function()
        require("telescope.builtin").find_files {
          hidden = true,
          no_ignore_parent = true,
        }
      end,
      desc = "Find within ALL Files",
    },
    {
      "<leader>fw",
      function()
        require("telescope").extensions.live_grep_args.live_grep_args()
      end,
      desc = "Find Words",
    },
    {
      "<leader>C",
      function()
        require("telescope.builtin").colorscheme { enable_preview = true }
      end,
      desc = "Colorschemes",
    },
    {
      "<leader>go",
      function()
        require("telescope.builtin").lsp_document_symbols()
      end,
      desc = "LSP Symbols",
    },
    {
      "<leader>gs",
      function()
        require("telescope.builtin").git_status()
      end,
      desc = "Git Status",
    },
    {
      "<leader>gS",
      function()
        require("telescope.builtin").git_stash()
      end,
      desc = "Git Status",
    },
  },
}
