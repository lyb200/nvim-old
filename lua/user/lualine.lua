
-- 状态栏：按新版（D:\neovim）的 lualine 配置为基准整体重做。
-- 版式与新版逐项一致：
--   a: 模式(彩色块)
--   b: 分支、诊断、│、改动计数     ← 左侧连成一片，只在计数前有一根竖线
--   c: 当前函数签名（lsp_signature，窄窗口隐藏）
--   x: 缩进图标+数字、│、文件类型   ← 全栏只有这一处竖线
--   y: 进度（裸百分数）
--   z: 行:列(彩色块)
-- 配色也照新版：中间各段统一 fg=#ebdbb2 / bg=#1e1e1e，只有模式块与行号块用模式色。
local status_ok, lualine = pcall(require, "lualine")
if not status_ok then
  return
end

local icons = require "user.icons"

local BAR_BG = "#1e1e1e"
local BAR_FG = "#ebdbb2"
local SEP_FG = "#808080"

-- 自定义高亮组必须自带 bg，否则 %#X# 处是透明底，会透出编辑区颜色；
-- 组结束时也不要用 %*（它复位到全局默认组，那个是透明的），统一回 %#SLBar#。
vim.api.nvim_set_hl(0, "SLBar", { fg = BAR_FG, bg = BAR_BG })
vim.api.nvim_set_hl(0, "SLGitIcon", { fg = "#E8AB53", bg = BAR_BG })
vim.api.nvim_set_hl(0, "SLSeparator", { fg = SEP_FG, bg = BAR_BG })
-- 改动计数配色：新增绿 / 修改琥珀黄 / 删除红（同新版）
vim.api.nvim_set_hl(0, "SLDiffAdd", { fg = "#7ee787", bg = BAR_BG })
vim.api.nvim_set_hl(0, "SLDiffChange", { fg = "#e5c07b", bg = BAR_BG })
vim.api.nvim_set_hl(0, "SLDiffDelete", { fg = "#ff7b72", bg = BAR_BG })

local mode_color = {
  n = "#569cd6",
  i = "#6a9955",
  v = "#c586c0",
  ["\22"] = "#c586c0",
  V = "#c586c0",
  c = "#4EC9B0",
  no = "#569cd6",
  s = "#ce9178",
  S = "#ce9178",
  ["\19"] = "#ce9178",
  ic = "#dcdcaa",
  R = "#d16969",
  Rv = "#d16969",
  cv = "#569cd6",
  ce = "#569cd6",
  r = "#d16969",
  rm = "#4EC9B0",
  ["r?"] = "#4EC9B0",
  ["!"] = "#4EC9B0",
  t = "#D7BA7D",
}

-- 模式名对照：vim.fn.mode() 返回短代码，这里翻成可读的大写名称。
local mode_labels = {
  n = "NORMAL",
  no = "OPERATOR", nov = "OPERATOR", noV = "OPERATOR", ["no\22"] = "OPERATOR",
  i = "INSERT", ic = "INSERT", ix = "INSERT",
  v = "VISUAL", V = "V-LINE", ["\22"] = "V-BLOCK", ["\19"] = "S-BLOCK",
  s = "SELECT", S = "S-LINE",
  c = "COMMAND", cv = "COMMAND", ce = "COMMAND",
  R = "REPLACE", Rc = "REPLACE", Rv = "V-REPLACE", Rx = "REPLACE",
  r = "PROMPT", rm = "MORE", ["r?"] = "CONFIRM", ["!"] = "SHELL",
  t = "TERMINAL",
}

local function mode_bg()
  return mode_color[vim.fn.mode()] or "#569cd6"
end

local mode = {
  function()
    local m = vim.fn.mode()
    return mode_labels[m] or m:upper()
  end,
  color = function()
    return { fg = "#252525", bg = mode_bg(), gui = "bold" }
  end,
  padding = { left = 1, right = 1 },
}

-- theme：中间各段统一底色，只有 a/z 由组件自己的 color 覆盖成彩色块。
local function section()
  return { fg = BAR_FG, bg = BAR_BG }
end
local theme = {
  normal   = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  insert   = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  visual   = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  replace  = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  command  = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  terminal = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
  inactive = { a = section(), b = section(), c = section(), x = section(), y = section(), z = section() },
}

-- 窄窗口逐级让步（与新版 D:\neovim 同一套门槛）：整条栏内容约 55 列，
-- 只有并排窄窗口才装不下。顺序：先摘文件类型，再摘缩进和改动计数，
-- 模式/分支/诊断/进度/行列始终保留。
local MIN_DIFF = 80      -- 改动计数
local MIN_SPACES = 60    -- 缩进指示
local MIN_FILETYPE = 70  -- 文件类型
local function wider_than(n)
  return vim.fn.winwidth(0) > n
end
local function show_diff()
  return wider_than(MIN_DIFF)
end
local function show_spaces()
  return wider_than(MIN_SPACES)
end
local function show_filetype()
  return wider_than(MIN_FILETYPE)
end

-- 当前函数/方法的签名（lsp_signature.nvim，取前 30 字符），放在 c 段（中间区）。
-- 没有挂 LSP 时 hint 为空串，返回的就只是两个高亮组切换，肉眼不可见。
-- 注意：签名文本会原样进 statusline，里面若出现 % 会被当成转义符（曾因此整条栏变空），
-- 所以先把 % 转义成 %%。
local current_signature = function()
  -- 中间区也要占地方，窄窗口一并收起。
  if not wider_than(MIN_DIFF) then
    return ""
  end
  if not pcall(require, "lsp_signature") then
    return ""
  end
  local ok, sig = pcall(function()
    return require("lsp_signature").status_line(30)
  end)
  if not ok or type(sig) ~= "table" then
    return ""
  end
  local text = (sig.hint or ""):gsub("%%", "%%%%")
  return "%#SLSeparator#" .. text .. "%#SLBar#"
end

-- 竖线分隔：padding 0，靠左右邻居各自的 1 格 padding 撑出一格空隙。
-- 传 cond 时跟隔壁组件同进退，避免邻居隐藏后剩一根悬空竖线。
local function sep(opts)
  local comp = { function() return "│" end, color = { fg = SEP_FG, bg = BAR_BG }, padding = 0 }
  if opts and opts.cond then
    comp.cond = opts.cond
  end
  return comp
end

local branch = {
  "branch",
  icons_enabled = true,
  icon = "%#SLGitIcon#\238\156\165%#SLBar#",
  colored = false,
  padding = 1,
}

local diagnostics = {
  "diagnostics",
  sources = { "nvim_diagnostic" },
  sections = { "error", "warn" },
  symbols = { error = icons.diagnostics.Error .. " ", warn = icons.diagnostics.Warning .. " " },
  colored = true,
  padding = 1,
  update_in_insert = false,
  always_visible = true,
}

-- 改动计数：读 gitsigns 的状态字典，0 也常显（与新版一致）。
-- 窄于 MIN_DIFF 列时整段隐藏：组件上挂 cond，函数内部再判一次，
-- 双保险（headless 实测：winwidth=60 不出现 +0，120 则出现）。
local diff = {
  function()
    if not show_diff() then
      return ""
    end
    local dict = vim.b.gitsigns_status_dict
    local added = (dict and dict.added) or 0
    local modified = (dict and dict.changed) or 0
    local removed = (dict and dict.removed) or 0
    local items = {
      { hl = "SLDiffAdd", sym = "+", n = added },
      { hl = "SLDiffChange", sym = "~", n = modified },
      { hl = "SLDiffDelete", sym = "-", n = removed },
    }
    local out = {}
    for _, it in ipairs(items) do
      out[#out + 1] = string.format("%%#%s#%s%d%%#SLBar#", it.hl, it.sym, it.n)
    end
    return table.concat(out, " ")
  end,
  cond = show_diff,
  padding = 1,
}

-- 缩进宽度：图标 + 数字（占 3 格）。窄于 MIN_SPACES 列时连图标一起隐藏。
-- 图标 U+F03C 是 nerd font 的 indent 符号，AgaveNFMono 含该码位。
local spaces = {
  function()
    if not show_spaces() then
      return ""
    end
    local sw = vim.bo.shiftwidth
    if sw == 0 then
      sw = vim.bo.tabstop
    end
    return vim.fn.nr2char(0xF03C) .. " " .. sw
  end,
  cond = show_spaces,
  padding = 1,
}

-- 进度：裸百分数。内置 progress 组件会把首/末行换成 Top/Bot，所以自己算。
-- % 必须转义成 %%，否则 lualine 写 statusline 选项时报 E539，整条栏会变空。
local progress = {
  function()
    local cur = vim.fn.line(".")
    local total = vim.fn.line("$")
    if total <= 0 then
      return "0%%"
    end
    return string.format("%d%%%%", math.floor(cur / total * 100))
  end,
  padding = 1,
}

-- 文件类型：图标 + 文字。窄于 MIN_FILETYPE 列时连图标一起隐藏。
local filetype = {
  "filetype",
  icons_enabled = true,
  cond = show_filetype,
  padding = 1,
}

local location = {
  "location",
  color = function()
    return { fg = "#252525", bg = mode_bg() }
  end,
  padding = 1,
}

lualine.setup {
  options = {
    globalstatus = true,
    icons_enabled = true,
    theme = theme,
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = { "alpha", "dashboard" },
    always_divide_middle = true,
  },
  sections = {
    lualine_a = { mode },
    lualine_b = { branch, diagnostics, sep({ cond = show_diff }), diff },
    lualine_c = { { current_signature, cond = show_diff } },
    lualine_x = { spaces, sep({ cond = show_filetype }), filetype },
    lualine_y = { progress },
    lualine_z = { location },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = {},
    lualine_x = { "location" },
    lualine_y = {},
    lualine_z = {},
  },
  tabline = {},
  extensions = {},
}

-- 进入命令行时立刻刷新一次状态栏。
-- 不加这个的话，\s 这类「展开后停在命令行」的映射会把屏幕刷在 mode 变成 c 之前，
-- 状态栏会慢一拍仍显示 NORMAL，要等下一次按键才变成 COMMAND。
-- 三个要点：
--   1) 同时监听 ModeChanged —— 映射展开时 CmdlineEnter 可能早于模式真正切换；
--   2) 用 vim.schedule 把刷新推到下一轮事件循环，
--      否则回调里 vim.fn.mode() 读到的还是映射执行中的 "n"；
--   3) 用 redrawstatus! 强制重新求值 statusline。
vim.api.nvim_create_autocmd({ "CmdlineEnter", "ModeChanged" }, {
  group = vim.api.nvim_create_augroup("UserLualineCmdlineRefresh", { clear = true }),
  callback = function()
    vim.schedule(function()
      pcall(vim.cmd, "redrawstatus!")
    end)
  end,
})
