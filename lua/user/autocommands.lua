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

-- 中文长文里关掉 linebreak（与 D:\neovim 新版配置同一对策，2026-12-26 移植）：
-- linebreak 只在 breakat 的空白/符号边界折行，而 breakat 含 "."，遇到
-- "1.2°C" 这类行首 ASCII 数字开头的混排时，会把 "1." 顶到行尾、"2°C…" 掉到
-- 下一行（bench-big.md 第 14387 行可复现；0.12.6 + 本配置实测："文字其实是束缚，1."/
-- "2°C要看到…"）。关掉后按列宽硬折行，"1.2°C" 保持完整。
-- text 与 markdown 一视同仁；gitcommit 保留 linebreak（英文提交信息按词折行更好读）。
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdown.pandoc", "text" },
  callback = function()
    vim.opt_local.linebreak = false
  end,
})

-- vim-markdown 把行尾两个空格(硬换行)标记成 mkdLineBreak，默认链接 Visual，
-- 看起来就是行尾一块米黄色方块，很扎眼。这里强制去掉背景/前景，只留位置。
-- 语法文件可能在 FileType 之后才定义该组，所以 FileType/ColorScheme 两个时机都补一次。
local function soften_mkd_linebreak()
  pcall(vim.cmd, "hi! mkdLineBreak guibg=NONE guifg=NONE ctermbg=NONE ctermfg=NONE")
end
soften_mkd_linebreak()
vim.api.nvim_create_autocmd("ColorScheme", { callback = soften_mkd_linebreak })

-- markdown 里关掉列宽标尺(colorcolumn)和行尾空白标记(trail)，
-- 长文阅读时这两样纯属干扰；其它文件类型保持全局设置不变。
-- 注意 listchars 是 global-local：只删 trail 项时 local 为空会回退全局值，
-- 所以这里把去掉 trail 后的完整列表写成 local 值。
vim.api.nvim_create_autocmd({ "FileType" }, {
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.colorcolumn = ""
    local parts = {}
    for item in tostring(vim.o.listchars):gmatch "[^,]+" do
      if not item:match "^trail:" then
        parts[#parts + 1] = item
      end
    end
    vim.opt_local.listchars = table.concat(parts, ",")
    soften_mkd_linebreak()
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

-- 清理行尾空白：不再挂在保存上，改成手动 <leader>o（Space+o）。
-- 原实现是 autocmd BufWritePre * :%s/\s\+$//e，每次 :w 都全文正则扫描
-- （20000 行实测 33ms），文件越大越拖慢保存。现在只在你按 <leader>o 时才清，
-- 保存纯粹就是写盘。keeppatterns 仍然保留，别污染搜索寄存器 @/。
local function trim_trailing_whitespace()
  if not vim.bo.modifiable then
    return
  end
  local before = vim.api.nvim_buf_get_changedtick(0)
  local view = vim.fn.winsaveview()
  vim.cmd [[silent! keeppatterns %s/\s\+$//e]]
  vim.fn.winrestview(view)
  if vim.api.nvim_buf_get_changedtick(0) == before then
    vim.notify("Trim space：没有多余空格", vim.log.levels.INFO)
  else
    vim.notify("Trim space：已清理行尾空白", vim.log.levels.INFO)
  end
end

vim.api.nvim_create_user_command("TrimSpace", trim_trailing_whitespace, { desc = "清掉行尾空白" })
vim.keymap.set("n", "<leader>o", trim_trailing_whitespace, { silent = true, desc = "Trim space" })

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
