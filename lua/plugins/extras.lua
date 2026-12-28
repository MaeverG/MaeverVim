-- Misc quality-of-life plugins
return {
  -- suggests shorter motions for what you just did (:VimCoach for stats)
  { "monroedean/vimcoach", event = "VeryLazy" },

  -- PR review + issues for GitHub / Jira (:Atlas). Credentials come from the environment:
  --   GitHub: `gh auth login`;  Jira: JIRA_BASE_URL, JIRA_EMAIL, JIRA_API_TOKEN
  {
    "emrearmagan/atlas.nvim",
    cmd = "Atlas",
    dependencies = { "sindrets/diffview.nvim", "folke/snacks.nvim" },
    opts = function()
      local providers = { github = { cache_ttl = 300 } }
      if vim.env.JIRA_BASE_URL and vim.env.JIRA_API_TOKEN then
        providers.jira = {
          base_url = vim.env.JIRA_BASE_URL,
          email = vim.env.JIRA_EMAIL,
          token = vim.env.JIRA_API_TOKEN,
          cache_ttl = 300,
        }
      end
      return {
        ui = { picker = "snacks" },
        providers = providers,
        issues = { jira = { views = require("util.atlas").views } },
      }
    end,
    config = function(_, opts)
      require("atlas").setup(opts)
      require("util.atlas").patch_board_order()
    end,
    init = function()
      local function open_view(name)
        for _, v in ipairs(require("util.atlas").views) do
          if v.name == name then
            require("atlas").open("issues", "jira", { initial_view = v })
            return
          end
        end
      end
      vim.api.nvim_create_user_command("FrdBoard", function() open_view("FRD: Squad B + Triage (sprint)") end, {
        desc = "FRD board: Squad B Originations + Triage Shield, current sprint",
      })
      vim.api.nvim_create_user_command("QaBoard", function() open_view("FMSQA: My open cards") end, {
        desc = "FMSQA board: my cards not in Done",
      })
    end,
    keys = {
      { "<leader>ap", "<cmd>Atlas pulls .<cr>", desc = "Atlas: Pull Requests" },
      { "<leader>ai", "<cmd>Atlas issues<cr>", desc = "Atlas: Issues" },
      { "<leader>ar", "<cmd>Atlas review .<cr>", desc = "Atlas: Review Current Branch PR" },
      { "<leader>as", "<cmd>Atlas search .<cr>", desc = "Atlas: Search" },
      { "<leader>aa", "<cmd>Atlas<cr>", desc = "Atlas: Commands" },
      { "<leader>afrd", "<cmd>FrdBoard<cr>", desc = "FRD Board (Squad B + Triage, sprint)" },
      { "<leader>aqa", "<cmd>QaBoard<cr>", desc = "FMSQA Board (my open cards)" },
    },
  },

  -- mask secrets in .env / json / yaml etc. while screen sharing (file is never changed)
  {
    "zeybek/camouflage.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
    keys = {
      { "<leader>cxt", "<cmd>CamouflageToggle<cr>", desc = "Camouflage: Toggle" },
      { "<leader>cxr", "<cmd>CamouflageReveal<cr>", desc = "Camouflage: Reveal Line" },
      { "<leader>cxy", "<cmd>CamouflageYank<cr>", desc = "Camouflage: Yank Value" },
      { "<leader>cxf", "<cmd>CamouflageFollowCursor<cr>", desc = "Camouflage: Follow Cursor" },
      { "<leader>cxp", "<cmd>CamouflagePresent<cr>", desc = "Camouflage: Presentation Mode" },
    },
  },

  -- "did you mean?" prompt when opening a file that doesn't exist (uses the snacks ui.select picker)
  {
    "Penaz91/MiniDYM",
    event = "VeryLazy",
    config = function()
      require("minidym").setup()
    end,
  },

  -- animated highlight on undo / redo / paste / search / comment / yank
  {
    "y3owk1n/undo-glow.nvim",
    version = "*",
    event = "VeryLazy",
    opts = {
      animation = { enabled = true, duration = 300, animation_type = "zoom", window_scoped = true },
      highlights = {
        undo = { hl_color = { bg = "#693232" } },
        redo = { hl_color = { bg = "#2F4640" } },
        yank = { hl_color = { bg = "#7A683A" } },
        paste = { hl_color = { bg = "#325B5B" } },
        search = { hl_color = { bg = "#5C475C" } },
        comment = { hl_color = { bg = "#7A5A3D" } },
      },
      priority = 2048 * 3,
    },
    -- stylua: ignore
    keys = {
      { "u", function() require("undo-glow").undo() end, desc = "Undo with highlight" },
      { "<C-r>", function() require("undo-glow").redo() end, desc = "Redo with highlight" },
      { "p", function() require("undo-glow").paste_below() end, desc = "Paste below with highlight" },
      { "P", function() require("undo-glow").paste_above() end, desc = "Paste above with highlight" },
      { "n", function() require("undo-glow").search_next({ animation = { animation_type = "strobe" } }) end, desc = "Search next with highlight" },
      { "N", function() require("undo-glow").search_prev({ animation = { animation_type = "strobe" } }) end, desc = "Search prev with highlight" },
      { "*", function() require("undo-glow").search_star({ animation = { animation_type = "strobe" } }) end, desc = "Search star with highlight" },
      { "#", function() require("undo-glow").search_hash({ animation = { animation_type = "strobe" } }) end, desc = "Search hash with highlight" },
      {
        "gc",
        function()
          local pos = vim.fn.getpos(".") -- keep the cursor where it was
          vim.schedule(function() vim.fn.setpos(".", pos) end)
          return require("undo-glow").comment()
        end,
        mode = { "n", "x" }, expr = true, desc = "Toggle comment with highlight",
      },
      { "gc", function() require("undo-glow").comment_textobject() end, mode = "o", desc = "Comment textobject with highlight" },
      { "gcc", function() return require("undo-glow").comment_line() end, expr = true, desc = "Toggle comment line with highlight" },
    },
    init = function()
      vim.api.nvim_create_autocmd("TextYankPost", {
        desc = "Highlight on yank (undo-glow)",
        callback = function() require("undo-glow").yank() end,
      })
      vim.api.nvim_create_autocmd("CmdlineLeave", {
        desc = "Highlight search on cmdline leave",
        callback = function() require("undo-glow").search_cmd({ animation = { animation_type = "fade" } }) end,
      })
    end,
  },

  -- typing practice (:Typr, :TyprStats)
  {
    "nvzone/typr",
    dependencies = "nvzone/volt",
    cmd = { "Typr", "TyprStats" },
    opts = {},
    init = function()
      -- first nvim launch of the day: offer a typing session
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        once = true,
        callback = function()
          if #vim.api.nvim_list_uis() == 0 then
            return
          end
          local file = vim.fn.stdpath("state") .. "/typr_last_prompt"
          local today = os.date("%Y-%m-%d")
          local f = io.open(file, "r")
          local last = f and f:read("*l")
          if f then
            f:close()
          end
          if last == today then
            return
          end
          local w = io.open(file, "w")
          if w then
            w:write(today)
            w:close()
          end
          vim.defer_fn(function()
            vim.ui.select({ "Start typing practice", "Not now" }, { prompt = "First nvim of the day, warm up with Typr?" }, function(choice)
              if choice == "Start typing practice" then
                vim.cmd("Typr")
              end
            end)
          end, 300)
        end,
      })
    end,
    keys = {
      { "<leader>uy", "<cmd>Typr<cr>", desc = "Typing Practice (Typr)" },
      { "<leader>uY", "<cmd>TyprStats<cr>", desc = "Typr Stats" },
    },
  },
  -- no completion popups in the typr buffer
  {
    "saghen/blink.cmp",
    opts = {
      enabled = function()
        return vim.bo.filetype ~= "typr"
      end,
    },
  },
}
