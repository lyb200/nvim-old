-- vim.api.nvim_create_autocmd({ "User" }, {
--   pattern = { "AlphaReady" },
--   callback = function()
--     vim.cmd [[
--       set showtabline=0 | autocmd BufUnload <buffer> set showtabline=2
--     ]]
--   end,
-- })

vim.api.nvim_create_autocmd({ "User" }, {
  pattern = { "AlphaReady" },
  callback = function()
    vim.cmd [[
      set laststatus=0 | autocmd BufUnload <buffer> set laststatus=3
    ]]
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "qf", "help", "man", "lspinfo", "spectre_panel", "lir" },
  callback = function()
    vim.cmd [[
      nnoremap <silent> <buffer> q :close<CR>
      set nobuflisted
    ]]
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    -- vim.opt_local.spell = true
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "lir" },
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
  end,
})

vim.cmd "autocmd BufEnter * ++nested if winnr('$') == 1 && bufname() == 'NvimTree_' . tabpagenr() | quit | endif"
-- vim.api.nvim_create_autocmd({ "BufEnter" }, {
--   callback = function()
--     vim.cmd [[
--       if winnr('$') == 1 && bufname() == 'NvimTree_' . tabpagenr() | quit | endif
--     ]]
--   end,
-- })

vim.api.nvim_create_autocmd({ "VimResized" }, {
  callback = function()
    vim.cmd "tabdo wincmd ="
  end,
})

-- 命令行窗口（q: / q/ / q?）：全局 <CR> 被映射成 NeoZoomToggle，会把
-- 「执行命令」这个动作抢走。以前的做法是一进 cmdwin 就 quit，等于彻底
-- 废掉 q:；现在改为在 cmdwin 内部恢复 <CR> 的原生行为。
vim.api.nvim_create_autocmd({ "CmdWinEnter" }, {
  callback = function()
    vim.api.nvim_buf_set_keymap(0, "n", "<CR>", "<CR>", { noremap = true })
    vim.api.nvim_buf_set_keymap(0, "i", "<CR>", "<CR>", { noremap = true })
  end,
})

-- winbar: 只在缓冲/写入/进入插入模式时立即刷新
vim.api.nvim_create_autocmd({ "BufWinEnter", "BufFilePost", "InsertEnter", "BufWritePost" }, {
  callback = function()
    require("user.winbar").get_winbar()
  end,
})

-- winbar: 光标移动时做 200ms 节流，避免每次移动都跑 treesitter 解析
local last_winbar_ts = 0
vim.api.nvim_create_autocmd({ "CursorMoved" }, {
  callback = function()
    local now = vim.loop.hrtime()
    if now - last_winbar_ts < 2e8 then
      return
    end
    last_winbar_ts = now
    require("user.winbar").get_winbar()
  end,
})

vim.api.nvim_create_autocmd({ "BufWinEnter" }, {
  callback = function()
    -- 用 setlocal，避免把全局 formatoptions 改掉；options.lua 已做过一次全局设置
    vim.opt_local.formatoptions:remove { "c", "r", "o" }
  end,
})

vim.api.nvim_create_autocmd({ "TextYankPost" }, {
  callback = function()
    vim.highlight.on_yank { higroup = "Visual", timeout = 200 }
  end,
})

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  pattern = { "*.java" },
  callback = function()
    vim.lsp.codelens.refresh()
  end,
})

vim.api.nvim_create_autocmd({ "VimEnter" }, {
  callback = function()
    vim.cmd "hi link illuminatedWord LspReferenceText"
  end,
})

vim.cmd [[
  " open file where you leave the file
  autocmd! BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif

  " Control input Method
  autocmd! InsertLeave * set imdisable
  autocmd! InsertEnter * set noimdisable
]]

-- 保存时清理行尾空白。
-- 原实现是 autocmd BufWritePre * :%s/\s\+$//e，每次 :w 都全文正则扫描，
-- 20000 行实测 33ms；行数再大就会拖慢保存。这里限制只对中小文件生效，
-- 并且用 keeppatterns 避免污染搜索寄存器 @/。
local TRIM_MAX_LINES = 5000
vim.api.nvim_create_autocmd({ "BufWritePre" }, {
  callback = function()
    if not vim.bo.modifiable then
      return
    end
    if vim.api.nvim_buf_line_count(0) > TRIM_MAX_LINES then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd [[silent! keeppatterns %s/\s\+$//e]]
    vim.fn.winrestview(view)
  end,
})

-- markdown 的逗号菜单（which-key 只做提示，不创建真实映射）
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    if type(_G.comma_which_key) == "function" then
      pcall(_G.comma_which_key)
    end
  end,
})

-- 大文件保护：超过 400KB 或 8000 行时关闭 undo/折叠/自动换行
--
-- 关于语法高亮：实测（21000 行文档）开启语法后首屏 50 行只需 0.1ms，
-- 跳到底部再算一屏 0.0ms，连续翻 20 屏合计 1.1ms。因为 markdown 语法带有
-- syn sync linebreaks=1，空行会重置语法状态，翻页只算当前屏，不会回溯全文。
-- 所以大文件保留语法高亮，成本主要在打开时的一次性加载，与编辑手感无关。
local BIG_SIZE = 400 * 1024
local BIG_LINES = 8000

vim.api.nvim_create_autocmd({ "BufReadPost" }, {
  callback = function(args)
    local name = vim.api.nvim_buf_get_name(args.buf)
    if name == "" then
      return
    end
    local size = vim.fn.getfsize(name)
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if size > BIG_SIZE or lines > BIG_LINES then
      -- 每条单独容错，避免一条失败导致后面的设置被跳过
      pcall(vim.api.nvim_buf_set_option, args.buf, "undofile", false)
      pcall(vim.api.nvim_buf_set_option, args.buf, "swapfile", false)
      pcall(vim.api.nvim_buf_set_option, args.buf, "synmaxcol", 160)
      pcall(function()
        vim.wo[args.buf].foldmethod = "manual"
        vim.wo[args.buf].spell = false
      end)
      vim.notify(
        string.format("大文件（%.0f KB / %d 行）：已关闭 undo 与折叠，语法高亮和自动换行保留", size / 1024, lines),
        vim.log.levels.INFO
      )
    end
  end,
})
