-- Jira views for atlas.nvim (shared by the plugin opts and the :FrdBoard / :QaBoard commands)
local M = {}

---@type { name: string, key: string, layout: string, jql: string }[]
M.views = {
  {
    name = "FRD: Squad B + Triage (sprint)",
    key = "F",
    layout = "board",
    -- board column order (atlas sorts columns by status category / name by default)
    status_order = { "QA Blocked", "Ready For QA", "QA Testing", "QA Passed", "Done" },
    jql = 'project = FRD AND sprint in openSprints() AND Squad in ("Squad B — Originations", "Triage Shield") AND status in ("QA Passed", "Ready For QA", "QA Testing", "Done", "QA Blocked") ORDER BY Rank ASC',
  },
  {
    name = "FMSQA: My open cards",
    key = "Q",
    layout = "board",
    jql = "project = FMSQA AND assignee = currentUser() AND statusCategory != Done ORDER BY updated DESC",
  },
  {
    name = "My open (all projects)",
    key = "M",
    layout = "compact",
    jql = "assignee = currentUser() AND statusCategory != Done ORDER BY updated DESC",
  },
}

--- Let a view define its board column order with `status_order = { "Status A", "Status B", ... }`.
--- Listed statuses come first in that order; the rest keep atlas' default order.
function M.patch_board_order()
  local layouts = require("atlas.issues.ui.layouts")
  if layouts._status_order_patched then
    return
  end
  layouts._status_order_patched = true
  local render = layouts.render
  layouts.render = function(opts, issues)
    local order = opts.view and opts.view.status_order
    if order and opts.statuses then
      local rank = {}
      for i, name in ipairs(order) do
        rank[name:lower()] = i
      end
      local statuses = {}
      for i, st in ipairs(opts.statuses) do
        statuses[i] = { st = st, idx = i }
      end
      table.sort(statuses, function(a, b)
        local ra, rb = rank[a.st.name:lower()] or math.huge, rank[b.st.name:lower()] or math.huge
        if ra ~= rb then
          return ra < rb
        end
        return a.idx < b.idx
      end)
      opts = vim.tbl_extend("force", opts, {
        statuses = vim.tbl_map(function(x)
          return x.st
        end, statuses),
      })
    end
    return render(opts, issues)
  end
end

return M
