-- Copilot をメモ・文章では使わない。
-- 補完がうるさいのと、nb のノート（採用・1on1 など）の内容を外部に送らないため。

-- ~/.nb の各ノートブックの実体パス（home はシンボリックリンク）
local function nb_roots()
  local nb_dir = vim.env.NB_DIR or vim.fn.expand("~/.nb")
  local roots = { vim.fn.resolve(nb_dir) }
  for _, path in ipairs(vim.fn.glob(nb_dir .. "/*", false, true)) do
    if vim.fn.isdirectory(path) == 1 then
      table.insert(roots, vim.fn.resolve(path))
    end
  end
  return roots
end

local function in_nb(bufname)
  local path = vim.fn.resolve(vim.fn.fnamemodify(bufname, ":p"))
  for _, root in ipairs(nb_roots()) do
    if vim.startswith(path, root .. "/") then
      return true
    end
  end
  return false
end

return {
  {
    "zbirenbaum/copilot.lua",
    opts = {
      filetypes = {
        markdown = false,
        text = false,
        gitcommit = false,
      },
      should_attach = function(bufnr, bufname)
        if not vim.bo[bufnr].buflisted or vim.bo[bufnr].buftype ~= "" then
          return false
        end
        return not in_nb(bufname)
      end,
    },
  },
}
