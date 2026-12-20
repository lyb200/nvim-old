local status_ok, _ = pcall(require, "lspconfig")
if not status_ok then
  return
end

require "user.lsp.lsp-signature"
require "user.lsp.servers" -- 直接指定各 server 路径（不再依赖已归档的 nvim-lsp-installer）
require("user.lsp.handlers").setup()
require "user.lsp.null-ls"
