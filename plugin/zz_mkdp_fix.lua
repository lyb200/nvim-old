-- =====================================================================
--  旧环境（Neovim 0.9 + packer.nvim）markdown-preview 补丁
--
--  现象：:MarkdownPreview 报
--        E492: Not an editor command: MarkdownPreview
--        Error in packer_compiled: .../packer.nvim/lua/packer/load.lua:91
--
--  原因：markdown-preview.nvim 的 plugin/mkdp.vim 只在 markdown buffer 的
--        FileType / BufEnter 事件里用 `command! -buffer` 定义命令：
--            autocmd FileType * ... call s:init_command()
--        而 packer 的 cmd 懒加载流程是
--            delcommand  ->  packadd  ->  重放原命令
--        packadd 只注册了那条 autocmd，命令要等下一个 FileType 事件才出现，
--        于是 packer 重放时命令还不存在，直接 E492。
--
--  修法：在 packer 之后（文件名 zz_ 前缀保证最后加载）定义全局同名命令，
--        自己 packadd 并直接调用 autoload 函数，绕开 -buffer 命令的时序问题。
--        文件名必须排在 packer_compiled.lua 之后，否则会被它覆盖。
-- =====================================================================

local function ensure_loaded()
  if vim.fn.exists("g:loaded_mkdp") == 0 then
    vim.cmd("packadd markdown-preview.nvim")
  end
  -- autoload 函数按名加载，不依赖 -buffer 命令
  if vim.fn.exists("*mkdp#util#open_preview_page") == 0 then
    vim.cmd("runtime! autoload/mkdp/util.vim")
  end
end

vim.api.nvim_create_user_command("MarkdownPreview", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#open_preview_page()")
end, { nargs = 0, desc = "浏览器预览（补丁版）" })

vim.api.nvim_create_user_command("MarkdownPreviewToggle", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#toggle_preview()")
end, { nargs = 0, desc = "切换预览（补丁版）" })

vim.api.nvim_create_user_command("MarkdownPreviewStop", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#stop_preview()")
end, { nargs = 0, desc = "停止预览（补丁版）" })