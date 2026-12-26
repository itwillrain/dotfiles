-- TypeSpec (.tsp) のシンタックスハイライトと言語サーバー

-- プロジェクトの @typespec/compiler に同梱された tsp-server を上の階層へ探す。
-- コンパイラとバージョンを揃えるため、グローバルより優先する。
local function find_tsp_server(root_dir)
  for dir in vim.fs.parents(vim.fs.joinpath(root_dir, "_")) do
    local bin = vim.fs.joinpath(dir, "node_modules", ".bin", "tsp-server")
    if vim.fn.executable(bin) == 1 then
      return bin
    end
  end
  return "tsp-server"
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "typespec" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        tsp_server = {
          mason = false,
          cmd = function(dispatchers, config)
            local root = config.root_dir or vim.fn.getcwd()
            return vim.lsp.rpc.start({ find_tsp_server(root), "--stdio" }, dispatchers, { cwd = root })
          end,
        },
      },
    },
  },
}
