local colorscheme = "deus"
-- local colorscheme = "darkplus"

local status_ok, _ = pcall(vim.cmd, "colorscheme " .. colorscheme)
if not status_ok then
  vim.notify("colorscheme " .. colorscheme .. " not found!")
  return
end

-- 2026-12-30：与新版 0.13 config/colors.lua 对齐。折行末双宽字溢出兜底的 '>' / '<'
-- 由 Neovim drawline.c 硬编码（走 NonText 高亮组），无配置开关可关；窗口末行
-- 截断标记 '@@@' 已由 fillchars lastline 空格真正消除。这里将 NonText 前景设为
-- Normal 背景色，使剩余 '>' 融进背景不可见。该符号仅屏幕绘制、不写入 buffer。
local normal_bg = vim.api.nvim_get_hl_by_name("Normal", true).background
if normal_bg then
  vim.api.nvim_set_hl(0, "NonText", { fg = normal_bg })
end
