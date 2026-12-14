return {
  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    config = function()
      require("nvim-treesitter")
        .install({
          "go",
          "lua",
          "python",
          "bash",
          "markdown",
          "yaml",
          "json",
          "terraform",
          "hcl",
          "rust",
          "javascript",
          "typescript",
          "tsx",
        })
        :wait(300000)
    end,
    build = ":TSUpdate",
  },
}
