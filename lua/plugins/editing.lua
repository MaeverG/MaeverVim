-- Editing helpers: surround, move lines, split/join, increment, context, indent detection
return {
  -- gsa/gsd/gsr/gsf/gsF/gsh/gsn
  {
    "nvim-mini/mini.surround",
    event = "VeryLazy",
    opts = {
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",
      },
    },
  },

  -- Alt-h/j/k/l moves lines and selections (replaces the hand-written Alt-j/k maps)
  { "nvim-mini/mini.move", event = "VeryLazy", opts = {} },

  -- gS toggles between single-line and multi-line arguments / tables
  { "nvim-mini/mini.splitjoin", event = "VeryLazy", opts = {} },

  -- <C-a>/<C-x> also cycle booleans, dates, semver, let/const
  {
    "monaqa/dial.nvim",
    keys = {
      { "<C-a>", function() return require("dial.map").inc_normal() end, expr = true, desc = "Increment" },
      { "<C-x>", function() return require("dial.map").dec_normal() end, expr = true, desc = "Decrement" },
      { "g<C-a>", function() return require("dial.map").inc_gnormal() end, expr = true, desc = "Increment (sequential)" },
      { "g<C-x>", function() return require("dial.map").dec_gnormal() end, expr = true, desc = "Decrement (sequential)" },
      { "<C-a>", function() return require("dial.map").inc_visual() end, mode = "v", expr = true, desc = "Increment" },
      { "<C-x>", function() return require("dial.map").dec_visual() end, mode = "v", expr = true, desc = "Decrement" },
    },
    config = function()
      local augend = require("dial.augend")
      require("dial.config").augends:register_group({
        default = {
          augend.integer.alias.decimal,
          augend.integer.alias.hex,
          augend.date.alias["%Y/%m/%d"],
          augend.date.alias["%Y-%m-%d"],
          augend.constant.alias.bool,
          augend.semver.alias.semver,
          augend.constant.new({ elements = { "let", "const" } }),
          augend.constant.new({ elements = { "True", "False" } }),
        },
      })
    end,
  },

  -- pin the enclosing function/class at the top of the window
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "LazyFile",
    opts = { max_lines = 3, multiline_threshold = 1 },
    keys = {
      { "<leader>ut", function() require("treesitter-context").toggle() end, desc = "Toggle Treesitter Context" },
      { "[x", function() require("treesitter-context").go_to_context(vim.v.count1) end, desc = "Go to Context" },
    },
  },

  -- detect indent from file contents (falls back to your shiftwidth = 2)
  { "tpope/vim-sleuth", event = "LazyFile" },

  -- editable quickfix list
  {
    "stevearc/quicker.nvim",
    event = "VeryLazy",
    opts = {
      keys = {
        { ">", function() require("quicker").expand({ before = 2, after = 2, add_to_existing = true }) end, desc = "Expand context" },
        { "<", function() require("quicker").collapse() end, desc = "Collapse context" },
      },
    },
    keys = {
      { "<leader>xQ", function() require("quicker").toggle() end, desc = "Toggle Quickfix (quicker)" },
      { "<leader>xL", function() require("quicker").toggle({ loclist = true }) end, desc = "Toggle Loclist (quicker)" },
    },
  },
}
