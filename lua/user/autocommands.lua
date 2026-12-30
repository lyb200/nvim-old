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
    -- laststatus=0 之后首页没有状态栏行，但 'ruler' 还在，Vim 会把
    -- "行,列-虚拟列" 和 "Top/Bot/All" 挤到命令行最右端（就是首页右下角
    -- 那串 "11,24-22  Top"）。首页开的时候顺手关掉 ruler，离开时恢复。
    vim.o.laststatus = 0
    vim.o.ruler = false
    vim.cmd [[ autocmd BufUnload <buffer> set laststatus=3 ruler ]]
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
  " Control input Method
  autocmd! InsertLeave * set imdisable
  autocmd! InsertEnter * set noimdisable
]]

-- 恢复上次光标位置（旧实现是 Vim 时代的一行，注释保留在这里备查）
--   autocmd! BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
-- 老写法的问题：fugitive 的 :Git 输出用完会把文件重新读一遍，也走 BufReadPost；
-- 那一刻光标本来已经被 Vim 放回你正在编辑的位置，再跑 g'" 就把光标拽到
-- “上次离开这个文件时”的旧位置 —— 这就是保存后执行 :git add . 光标跳到别处的成因，
-- 文件越大、旧位置离当前越远，跳得越明显。
-- 现在只在“真正初次打开”时归位：该缓冲区还没归过位，且光标仍停在首行首列。
local lastplace = vim.api.nvim_create_augroup("LastPlace", { clear = true })
vim.api.nvim_create_autocmd("BufReadPost", {
  group = lastplace,
  callback = function(args)
    local buf = args.buf
    if vim.b[buf].lastplace_done then
      return -- 同一缓冲区再次读入（fugitive 临时缓冲区返回、:e 重读）：不动光标
    end
    vim.b[buf].lastplace_done = true
    if vim.api.nvim_get_current_buf() ~= buf then
      return
    end
    local pos = vim.api.nvim_win_get_cursor(0)
    if pos[1] ~= 1 or pos[2] ~= 0 then
      return -- 光标已在别处，说明不是刚打开，别抢
    end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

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

-- 大文件保护：超过 7MB 或 60000 行时关闭 swapfile、拼写检查等昂贵项
--
-- 2026-12-27 阈值按用户要求与新版（D:\neovim，BIG_SIZE=7MB / BIG_LINES=60000）
-- 对齐，原来卡在 400KB / 8000 行，把 1-2MB 的经方大笔记都算成大文件。
--
-- 关于语法高亮：实测（21000 行文档）开启语法后首屏 50 行只需 0.1ms，
-- 跳到底部再算一屏 0.0ms，连续翻 20 屏合计 1.1ms。因为 markdown 语法带有
-- syn sync linebreaks=1，空行会重置语法状态，翻页只算当前屏，不会回溯全文。
-- 所以大文件保留语法高亮，成本主要在打开时的一次性加载，与编辑手感无关。
local BIG_SIZE = 7 * 1024 * 1024
local BIG_LINES = 60000

vim.api.nvim_create_autocmd({ "BufReadPost" }, {
  callback = function(args)
    local name = vim.api.nvim_buf_get_name(args.buf)
    if name == "" then
      return
    end
    local size = vim.fn.getfsize(name)
    local lines = vim.api.nvim_buf_line_count(args.buf)
    if size > BIG_SIZE or lines > BIG_LINES then
      -- 2026-12-28：打上标志，供 user.markdown-list 自动重排模块跳过大文件
      vim.b[args.buf].big_file = true
      -- 每条单独容错，避免一条失败导致后面的设置被跳过
      -- 2026-12-27 按用户要求：undo 与折叠不再关闭，只关真正昂贵的项
      pcall(vim.api.nvim_buf_set_option, args.buf, "undofile", true)
      pcall(vim.api.nvim_buf_set_option, args.buf, "swapfile", false)
      -- 2026-12-27 不再把 synmaxcol 压到 160：超过该列的文字直接失去高亮，
      -- 长引用（> 开头一段几十上百字）后半截就变成正文色，观感割裂。
      -- 全局 options.lua 已经是 synmaxcol=500，这里保持继承即可。
      pcall(function()
        vim.wo[args.buf].foldenable = true
        vim.wo[args.buf].spell = false
      end)
      -- 2026-12-27 按用户要求去掉提示弹窗：大文件走这套配置是常态，不必每次告知
    end
  end,
})

-- 2026-12-30 引用块整行都要是引用色：synmaxcol 卡在 500 时，第 501 个字节以后不做语法，
-- 长引用（病历原文一条就 1100 字节量级，实测最长引用行 1118）后半段会掉回正文色，
-- 一条引用看起来半灰半白。markdown 单独放到 20000，比实测最长行（1635）大一个数量级，
-- 又留了上限；其他文件类型仍用全局的 500。
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdown.pandoc" },
  callback = function(args)
    pcall(vim.api.nvim_buf_set_option, args.buf, "synmaxcol", 20000)
  end,
})

-- =====================================================================
-- shada 备份（2026-12-27 从新版 D:\neovim 移植）
--
-- 命令历史、跳转标记（mark）、寄存器全在同名的 shada 文件里，只在退出时
-- 整体写出。任何一次异常退出（强杀、TaskStop、崩溃），或者同时有别的
-- nvim 实例在写同一份 shada，旧内容就会被整份覆盖，没有任何回滚余地。
-- 2026-12-27 就撞上过一次：main.shada 被写成 4.6KB 的残片，靠同目录残留的
-- main.shada.tmp.a 才把历史捞回来一部分。
--
-- 对策：每次启动（此时本实例还没动过它）先把上一版复制成 main.prev.shada，
-- 需要回滚时把 main.prev.shada 改回 main.shada 即可；另存带时间戳快照 5 份。
-- =====================================================================
local uv = vim.uv or vim.loop
local shada_backed_up = false
local function backup_shada()
  if shada_backed_up then
    return
  end
  shada_backed_up = true
  local dir = vim.fn.stdpath("state") .. "/shada"
  local src = dir .. "/main.shada"
  if vim.fn.filereadable(src) == 0 then
    return
  end
  local ok, stats = pcall(uv.fs_stat, src)
  -- 太小的文件说明本来就没什么内容，别拿它盖掉一份好的备份
  if not ok or not stats or stats.size < 512 then
    return
  end

  pcall(uv.fs_copyfile, src, dir .. "/main.prev.shada")

  local bdir = dir .. "/backup"
  pcall(vim.fn.mkdir, bdir, "p")
  local dst = bdir .. "/main-" .. os.date("%Y%m%d-%H%M%S") .. ".shada"
  if vim.fn.filereadable(dst) == 0 then
    pcall(uv.fs_copyfile, src, dst)
  end
  local snaps = vim.fn.glob(bdir .. "/main-*.shada", false, true)
  table.sort(snaps)
  while #snaps > 5 do
    pcall(vim.fn.delete, table.remove(snaps, 1))
  end
end

vim.api.nvim_create_augroup("ShadaBackup", { clear = true })
-- VimEnter 在 GUI 下必然触发；UIEnter 兜住 headless / 延迟挂 UI 的情况
vim.api.nvim_create_autocmd({ "VimEnter", "UIEnter" }, {
  group = "ShadaBackup",
  callback = backup_shada,
})
