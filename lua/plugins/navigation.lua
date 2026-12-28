-- File navigation and git review
return {
  -- edit the filesystem like a buffer
  {
    "stevearc/oil.nvim",
    cmd = "Oil",
    opts = {
      default_file_explorer = false, -- snacks explorer stays the default
      view_options = { show_hidden = true },
      keymaps = { ["q"] = "actions.close" },
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open Parent Directory (Oil)" },
      { "<leader>fo", function() require("oil").toggle_float() end, desc = "Oil (float)" },
    },
  },

  -- pin a handful of files and jump between them
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = { settings = { save_on_toggle = true, sync_on_ui_close = true } },
    -- stylua: ignore
    keys = function()
      local keys = {
        { "<leader>ha", function() require("harpoon"):list():add() end, desc = "Harpoon Add File" },
        { "<leader>hh", function() local h = require("harpoon") h.ui:toggle_quick_menu(h:list()) end, desc = "Harpoon Menu" },
        { "<leader>hn", function() require("harpoon"):list():next() end, desc = "Harpoon Next" },
        { "<leader>hp", function() require("harpoon"):list():prev() end, desc = "Harpoon Prev" },
      }
      for i = 1, 5 do
        keys[#keys + 1] = { "<leader>" .. i, function() require("harpoon"):list():select(i) end, desc = "Harpoon File " .. i }
      end
      return keys
    end,
  },

  -- file history, side-by-side diffs, merge conflict resolution
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    opts = {},
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diffview (working tree)" },
      { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "Diffview Close" },
      { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (current file)" },
    },
  },
}
