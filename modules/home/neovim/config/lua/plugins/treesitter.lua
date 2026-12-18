return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    dependencies = {
      {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
      },
    },
    build = ":TSUpdate",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("nvim-treesitter").setup()

      require("nvim-treesitter").install({
        "bash",
        "dockerfile",
        "html",
        "markdown",
        "markdown_inline",
        "query",
        "regex",
        "latex",
        "vim",
        "vimdoc",
        "yaml",
        "python",
        "go",
        "rust",
        "json",
        "typescript",
        "javascript",
      })

      -- Textobjects
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
        },
      })

      local select_textobject = function(query)
        return function()
          require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
        end
      end

      vim.keymap.set({ "x", "o" }, "aa", select_textobject("@parameter.outer"))
      vim.keymap.set({ "x", "o" }, "ia", select_textobject("@parameter.inner"))
      vim.keymap.set({ "x", "o" }, "af", select_textobject("@function.outer"))
      vim.keymap.set({ "x", "o" }, "if", select_textobject("@function.inner"))
      vim.keymap.set({ "x", "o" }, "ac", select_textobject("@class.outer"))
      vim.keymap.set({ "x", "o" }, "ic", select_textobject("@class.inner"))
    end,
  },
}
