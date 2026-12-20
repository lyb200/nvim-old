local null_ls_status_ok, null_ls = pcall(require, "null-ls")
if not null_ls_status_ok then
  return
end

-- https://github.com/jose-elias-alvarez/null-ls.nvim/tree/main/lua/null-ls/builtins/formatting
local formatting = null_ls.builtins.formatting
-- https://github.com/jose-elias-alvarez/null-ls.nvim/tree/main/lua/null-ls/builtins/diagnostics
local diagnostics = null_ls.builtins.diagnostics

-- https://github.com/prettier-solidity/prettier-plugin-solidity
-- npm install --save-dev prettier prettier-plugin-solidity
null_ls.setup {
  debug = false,
  -- 不对 markdown 附件：prettier 默认支持 markdown，会让每个 md 文件在打开时
  -- 启动一次格式化引擎，保存时把全文重排（中文笔记的换行和列表符号会被改动）。
  -- 需要在 md 上格式化时，可在文件里手动执行 :Prettier。
  -- 注意：这个版本的 null-ls（2022-12）should_attach 只接收 bufnr 一个参数
  should_attach = function(bufnr)
    if type(bufnr) ~= "number" then
      return true
    end
    local ok, ft = pcall(vim.api.nvim_buf_get_option, bufnr, "filetype")
    if not ok or type(ft) ~= "string" then
      return true
    end
    return ft ~= "markdown" and ft ~= "markdown.pandoc"
  end,
  sources = {
    formatting.prettier.with {
      extra_filetypes = { "toml", "solidity" },
      extra_args = { "--no-semi", "--single-quote", "--jsx-single-quote" },
    },
    formatting.black.with { extra_args = { "--fast" } },
    formatting.stylua,
    formatting.google_java_format,
  },
}
