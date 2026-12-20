-- 语言服务器启动配置
--
-- 原先由 nvim-lsp-installer（2022 年已归档）负责：它在启动时扫描安装目录，
-- 把 lspconfig 各 server 的 cmd 指向 lsp_servers 下的可执行文件，并检查版本更新，
-- 每次启动白花约 500ms。这里改为直接写死路径，行为等价、启动更快。
--
-- 服务器本体仍留在 <data>/lsp_servers 下（不动），只是不再需要 installer 这个插件。
-- 以后若要加装新的 server，手动放到该目录并在下面的表里补一行即可。

local root = vim.fn.stdpath "data" .. "/lsp_servers"

-- Windows 下 .cmd 不能直接被 spawn，统一套一层 cmd.exe /c
local function node_cmd(server, bin, args)
  local path = root .. "/" .. server .. "/node_modules/.bin/" .. bin .. ".cmd"
  local cmd = { "cmd.exe", "/c", path }
  return vim.list_extend(cmd, args or {})
end

local servers = {
  { name = "cssls", cmd = node_cmd("cssls", "vscode-css-language-server", { "--stdio" }) },
  { name = "cssmodules_ls", cmd = node_cmd("cssmodules_ls", "cssmodules-language-server", {}) },
  { name = "html", cmd = node_cmd("html", "vscode-html-language-server", { "--stdio" }) },
  {
    name = "jsonls",
    cmd = node_cmd("jsonls", "vscode-json-language-server", { "--stdio" }),
    settings = require "user.lsp.settings.jsonls",
  },
  {
    name = "sumneko_lua",
    cmd = { root .. "/sumneko_lua/extension/server/bin/lua-language-server.exe" },
    settings = require "user.lsp.settings.sumneko_lua",
  },
  { name = "tsserver", cmd = node_cmd("tsserver", "typescript-language-server", { "--stdio" }) },
  {
    name = "pyright",
    cmd = node_cmd("pyright", "pyright-langserver", { "--stdio" }),
    settings = require "user.lsp.settings.pyright",
  },
  { name = "yamlls", cmd = node_cmd("yamlls", "yaml-language-server", { "--stdio" }) },
  { name = "bashls", cmd = node_cmd("bashls", "bash-language-server", { "start" }) },
}

local base = {
  on_attach = require("user.lsp.handlers").on_attach,
  capabilities = require("user.lsp.handlers").capabilities,
}

for _, s in ipairs(servers) do
  local opts = vim.tbl_deep_extend("force", {}, base)
  opts.cmd = s.cmd
  if s.settings then
    opts = vim.tbl_deep_extend("force", s.settings, opts)
  end
  require("lspconfig")[s.name].setup(opts)
end