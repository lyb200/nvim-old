
local status_ok, lualine = pcall(require, "lualine")
if not status_ok then
  return
end

local status_theme_ok, theme = pcall(require, "lualine.themes.darkplus_dark")
if not status_theme_ok then
  return
end

vim.api.nvim_set_hl(0, "SLGitIcon", { fg = "#E8AB53", bg = "#303030" })
vim.api.nvim_set_hl(0, "SLBranchName", { fg = "#D4D4D4", bg = "#303030", bold = false })
-- vim.api.nvim_set_hl(0, "SLProgress", { fg = "#D7BA7D", bg = "#252525" })
vim.api.nvim_set_hl(0, "SLProgress", { fg = "#D4D4D4", bg = "#303030" })
vim.api.nvim_set_hl(0, "SLSeparator", { fg = "#808080", bg = "#252525" })
local mode_color = {
  n = "#569cd6",
  i = "#6a9955",
  v = "#c586c0",
  [""] = "#c586c0",
  V = "#c586c0",
  -- c = '#B5CEA8',
  -- c = '#D7BA7D',
  c = "#4EC9B0",
  no = "#569cd6",
  s = "#ce9178",
  S = "#ce9178",
  [""] = "#ce9178",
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

-- 模式名对照：vim.fn.mode() 返回的是短代码，这里翻成可读的大写名称。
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

local mode = {
  -- 状态栏最左一格：原来只画一个 "▊" 色块，看不出当前是什么模式。
  -- 改为「彩色块 + 模式名」，与新版的 lualine "mode" 组件行为一致；
  -- 配色仍沿用上面 mode_color，各模式颜色保持原样。
  function()
    local m = vim.fn.mode()
    return mode_labels[m] or m:upper()
  end,
  color = function()
    local c = mode_color[vim.fn.mode()] or "#569cd6"
    return { fg = "#252525", bg = c, gui = "bold" }
  end,
  padding = { left = 1, right = 1 },
}

local hide_in_width = function()
  return vim.fn.winwidth(0) > 80
end

local icons = require "user.icons"

local diagnostics = {
  "diagnostics",
  sources = { "nvim_diagnostic" },
  sections = { "error", "warn" },
  symbols = { error = icons.diagnostics.Error .. " ", warn = icons.diagnostics.Warning .. " " },
  colored = false,
  update_in_insert = false,
  always_visible = true,
}

local diff = {
  "diff",
  colored = false,
  symbols = { added = icons.git.Add .. " ", modified = icons.git.Mod .. " ", removed = icons.git.Remove .. " " }, -- changes diff symbols
  cond = hide_in_width,
  separator = "%#SLSeparator#" .. "│ " .. "%*",
}

-- local mode = {
--   "mode",
--   fmt = function(str)
--     return "-- " .. str .. " --"
--   end,
-- }

local filetype = {
  "filetype",
  icons_enabled = true,
  -- icon = nil,
}

local branch = {
  "branch",
  icons_enabled = true,
  icon = "%#SLGitIcon#" .. "" .. "%*" .. "%#SLBranchName#",
  -- color = "Constant",
  colored = false,
}

local progress = {
  "progress",
  color = "SLProgress",
  -- fmt = function(str)
  --   print(vim.fn.expand(str))
  --   if str == "1%" then
  --     return "TOP"
  --   end
  --   if str == "100%" then
  --     return "BOT"
  --   end
  --   return str
  -- end,
  -- padding = 0,
}

-- local progress = {
--   "progress",
--   fmt = function(str)
--     print(vim.fn.expand(str))
--     if str == "1%" then
--       return "TOP"
--     end
--     if str == "100%" then
--       return "BOT"
--     end
--     return str
--   end,
--   -- padding = 0,
-- }

local current_signature = function()
  if not pcall(require, "lsp_signature") then
    return
  end
  local sig = require("lsp_signature").status_line(30)
  -- return sig.label .. "🐼" .. sig.hint
  return "%#SLSeparator#" .. sig.hint .. "%*"
end

-- cool function for progress
-- local progress = function()
--   local current_line = vim.fn.line "."
--   local total_lines = vim.fn.line "$"
--   local chars = { "__", "▁▁", "▂▂", "▃▃", "▄▄", "▅▅", "▆▆", "▇▇", "██" }
--   local line_ratio = current_line / total_lines
--   local index = math.ceil(line_ratio * #chars)
--   -- return chars[index]
--   return "%#SLProgress#" .. chars[index] .. "%*"
-- end

local spaces = {
  function()
    return "spaces: " .. vim.api.nvim_buf_get_option(0, "shiftwidth")
  end,
  padding = 0,
  separator = "%#SLSeparator#" .. " │" .. "%*",
}

local location = {
  "location",
  color = function()
    return { fg = "#252525", bg = mode_color[vim.fn.mode()] }
  end,
}

lualine.setup {
  options = {
    globalstatus = true,
    icons_enabled = true,
    -- theme = "auto",
    theme = theme,
    component_separators = { left = "", right = "" },
    section_separators = { left = "", right = "" },
    disabled_filetypes = { "alpha", "dashboard" },
    always_divide_middle = true,
  },
  sections = {
    lualine_a = { mode, branch },
    lualine_b = { diagnostics },
    lualine_c = { { current_signature, cond = hide_in_width } },
    -- lualine_x = { diff, spaces, "encoding", filetype },
    lualine_x = { diff, spaces, filetype },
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
--   3) 用 redrawstatus! 强制重新求值 statusline。直接调 lualine 的 refresh
--      在老版本上是私有接口，可能悄悄失败，不重绘就永远停在旧字样。
vim.api.nvim_create_autocmd({ "CmdlineEnter", "ModeChanged" }, {
  group = vim.api.nvim_create_augroup("UserLualineCmdlineRefresh", { clear = true }),
  callback = function()
    vim.schedule(function()
      pcall(vim.cmd, "redrawstatus!")
    end)
  end,
})
