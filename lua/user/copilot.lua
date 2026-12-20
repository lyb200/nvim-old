-- Copilot 需要 Node 18+，这里指定独立的 Node 26，避免走系统的 Node 16
vim.g.copilot_node_command = "C:/Users/Sameul/tools/nodejs-lts/node.exe"

vim.g.copilot_filetypes = {
  ["*"] = false,
}

vim.cmd [[
  imap <silent><script><expr> <C-A> copilot#Accept("\<CR>")
  let g:copilot_no_tab_map = v:true
]]

