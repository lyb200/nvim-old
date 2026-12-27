local status_ok, alpha = pcall(require, "alpha")
if not status_ok then
  return
end

local icons = require "user.icons"

local dashboard = require "alpha.themes.dashboard"
dashboard.section.header.val = {
  [[                               __                ]],
  [[  ___     ___    ___   __  __ /\_\    ___ ___    ]],
  [[ / _ `\  / __`\ / __`\/\ \/\ \\/\ \  / __` __`\  ]],
  [[/\ \/\ \/\  __//\ \_\ \ \ \_/ |\ \ \/\ \/\ \/\ \ ]],
  [[\ \_\ \_\ \____\ \____/\ \___/  \ \_\ \_\ \_\ \_\]],
  [[ \/_/\/_/\/____/\/___/  \/__/    \/_/\/_/\/_/\/_/]],
}

local edite_string = ":e ~/.config/nvim/init.lua <CR>"
if vim.fn.has "win32" == 1 then
  edite_string = ":e $HOME/AppData/Local/nvim/init.lua<CR>"
end

dashboard.section.buttons.val = {
  -- 2026-12-27：f / t 不再直接 :Telescope（那条命令按 cwd 搜，而从任务栏起的
  -- nvim-qt cwd 是 C:\nvim\bin，于是只列出几个 exe、grep 永远 0 条）。改走
  -- user/workroot.lua，先算出真实工作根再交给 telescope。
  dashboard.button("f", icons.documents.Files .. "   Find file", ":lua require('user.workroot').find_files()<CR>"),
  -- dashboard.button("e", icons.ui.NewFile .. "   New file", ":enew <BAR> startinsert <CR>"),
  dashboard.button("e", icons.ui.NewFile .. "   New file", ":enew<CR>"),
  dashboard.button(
    "p",
    icons.git.Repo .. "   Find project",
    ":lua require('telescope').extensions.projects.projects()<CR>"
  ),
  dashboard.button("r", icons.ui.History .. "   Recent files", ":Telescope oldfiles <CR>"),
  dashboard.button("t", icons.ui.List .. "   Find text", ":lua require('user.workroot').live_grep()<CR>"),
  -- dashboard.button("s", icons.ui.SignIn .. "   Find Session", ":Telescope sessions save_current=false <CR>"),
  dashboard.button("c", icons.ui.Gear .. "   Config", edite_string),
  dashboard.button("q", icons.diagnostics.Error .. "   Quit", ":qa<CR>"),
}

local function footer()
  -- NOTE: requires the fortune-mod package to work
  -- local handle = io.popen("fortune")
  -- local fortune = handle:read("*a")
  -- handle:close()
  -- return fortune
  -- return "chrisatmachine.com"
  local version = vim.version()
  local print_version = "v" .. version.major .. "." .. version.minor .. "." .. version.patch
  local datetime = os.date "%Y/%m/%d %H:%M:%S"

  return "\n\nNeovim " .. print_version .. " " .. datetime
end

dashboard.section.footer.val = footer()

dashboard.section.footer.opts.hl = "Type"
dashboard.section.header.opts.hl = "Include"
dashboard.section.buttons.opts.hl = "Keyword"

-- 各区块按（折回后的）真实列数居中。
dashboard.section.header.opts.position = "center"
dashboard.section.buttons.opts.position = "center"
dashboard.section.footer.opts.position = "center"

-- 居中改为自己算，不再用 alpha 自带的 align_center。
-- 自带实现有两个坑，都会让整块内容贴到左边：
--   1) 它用 bit.arshift(win_width - longest, 1)。一旦 win_width <= longest，
--      结果是负数，而 spaces(负数) 得到空串 —— 不是"居中失败"，是静默变成 0 缩进。
--   2) 它只认传入的 state.win_width。启动瞬间这个值可能还是旧的（nvim-qt 先给
--      一个默认尺寸再调整），算出来的缩进就偏小，而且之后不重算。
-- 这里取 state.win_width / 窗口实际宽度 / v:columns 三者的最大值，负数钳到 0。
local function my_align_center(tbl, state)
  local longest = 0
  for _, line in pairs(tbl) do
    longest = math.max(longest, vim.fn.strdisplaywidth(line))
  end
  local w = math.max(
    tonumber(state and state.win_width) or 0,
    vim.api.nvim_win_get_width(0),
    vim.o.columns
  )
  local left = math.max(0, math.floor((w - longest) / 2))
  local padding = string.rep(" ", left)
  local centered = {}
  for k, v in pairs(tbl) do
    centered[k] = padding .. v
  end
  return centered, left
end
alpha.align_center = my_align_center

-- 真正的病根：首页每行都不到一屏宽，可一旦窗口被水平滚动（leftcol > 0），
-- 左边那些「居中用的空格」就整段被滚出屏幕，看上去就是首页贴到了左边。
-- 启动瞬间 nvim-qt 给的窗口比最终尺寸窄，nvim 为了露出光标会横向滚一次，
-- 之后窗口变宽不会自己复位，于是 leftcol 一直停在 6~11 列上。
local function reset_leftcol()
  if vim.bo.filetype ~= "alpha" then
    return
  end
  pcall(function()
    local v = vim.fn.winsaveview()
    if (v.leftcol or 0) > 0 or (v.skipcol or 0) > 0 then
      v.leftcol = 0
      v.skipcol = 0
      vim.fn.winrestview(v)
    end
  end)
end

dashboard.opts.opts.noautocmd = true

-- 首页左侧那列 "~"（在 agave 字体下看着像竖排的 2）是 nvim-qt 0.2.20
-- 前端自己给「文件末尾之后的行」画的，不看 fillchars，所以设 eob 无效。
-- 解法：把 buffer 补空行到窗口高度，末尾不再有空行，eob 标记也就没了。
-- 注意不能用 vim.o.lines：setup 那一刻窗口还没定尺寸（会读到 900+），
-- 必须等窗口就绪后按 nvim_win_get_height 补。
local function pad_to_window()
  if vim.bo.filetype ~= "alpha" then
    return
  end
  -- 只要 buffer 行数 >= 窗口高度，前端就画不出 eob 标记；这里多补几行做余量：
  -- nvim-qt 的视口高度和 nvim 算出来的 win height 会差一两行（启动早期算的尺寸
  -- 偏小、以及 cmdheight/laststatus 变动），补到刚好齐平时仍会漏出最下面几行 "~"。
  -- 补在末尾、内容在第 1 行起，不影响竖向居中和 cursor 位置。
  local h = vim.api.nvim_win_get_height(0) + 4
  local n = vim.api.nvim_buf_line_count(0)
  if n >= h then
    return
  end
  local fill = {}
  for i = 1, h - n do
    fill[i] = ""
  end
  -- alpha 的 buffer 是 nomodifiable，写行前要临时放开
  local ok = pcall(function()
    vim.bo.modifiable = true
    vim.api.nvim_buf_set_lines(0, -1, -1, false, fill)
  end)
  pcall(function()
    vim.bo.modifiable = false
  end)
  return ok
end

-- 窗口尺寸一变就重画一遍：alpha 只在 start/redraw 时算缩进，
-- 不重画的话 resize 之后内容位置就一直停在旧缩进上（看起来就是贴左边 / 被别的窗口挡住）。
local function redraw_center()
  if vim.bo.filetype ~= "alpha" then
    return
  end
  pcall(function()
    require("alpha").redraw()
  end)
  vim.defer_fn(function()
    reset_leftcol()
    pad_to_window()
    reset_leftcol()
  end, 80)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "alpha",
  callback = function()
    -- 首页不换行、不横向滚动，leftcol 一旦非 0 就把居中空格滚没了
    vim.wo.wrap = true
    vim.wo.sidescrolloff = 0
    -- 启动时 nvim-qt 的窗口尺寸比 alpha 首次渲染晚定下来，补几次重画
    vim.defer_fn(redraw_center, 260)
    vim.defer_fn(redraw_center, 900)
    -- 再兜一次：窗口最终尺寸有时 1.8s 后才稳定，这时补的空白行才够盖住底部 "~"
    vim.defer_fn(function()
      reset_leftcol()
      pad_to_window()
      reset_leftcol()
    end, 1800)
  end,
})

vim.api.nvim_create_autocmd("VimResized", {
  callback = function()
    vim.defer_fn(redraw_center, 120)
  end,
})

-- 分屏/关窗也会改变当前窗口的列数（WinResized 是 0.9 才有的，pcall 兜一下）
pcall(vim.api.nvim_create_autocmd, "WinResized", {
  callback = function()
    vim.defer_fn(redraw_center, 120)
  end,
})

-- 兜底：任何原因引起的横向滚动都按回去
pcall(vim.api.nvim_create_autocmd, "WinScrolled", {
  callback = function()
    reset_leftcol()
  end,
})

-- 回到首页窗口时也补一次：启动期没赶上 pad 的情况，切回来就会露出底部 "~"
pcall(vim.api.nvim_create_autocmd, "WinEnter", {
  callback = function()
    if vim.bo.filetype == "alpha" then
      vim.defer_fn(pad_to_window, 50)
    end
  end,
})

alpha.setup(dashboard.opts)
