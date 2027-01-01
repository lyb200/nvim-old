-- 反向守卫（2027-01-01，豆包）：本配置只服务 0.9 内核。若被 0.10+ 内核加载
-- （例如没设 XDG 变量裸跑 D:\neovim\bin\nvim.exe），提前说明并退出，
-- 免得半途加载旧模块、报一堆看不懂的错。
if vim.fn.has("nvim-0.10") == 1 then
  local v = vim.version()
  -- 先把数据目录（packer 的 site）从运行时路径里摘掉，
  -- 否则 0.13 仍会 source 0.9 时代的插件，报一堆 tbl_islist 之类的错。
  local data = vim.fn.stdpath("data")
  local kept = {}
  for _, p in ipairs(vim.opt.runtimepath:get()) do
    if p:sub(1, #data) ~= data then
      table.insert(kept, p)
    end
  end
  vim.opt.runtimepath = kept
  -- 光摘 rtp 不够：Neovim 启动后还会按 packpath 扫描 site/pack/*/start 并 source 插件，
  -- 所以同时关掉插件脚本加载、清空 packpath，才不会继续拉进 0.9 时代的插件。
  vim.opt.loadplugins = false
  vim.opt.packpath = ""
  vim.api.nvim_echo({
    { ("这是旧版（0.9）配置，当前内核是 %d.%d.%d。\n"):format(v.major, v.minor, v.patch), "ErrorMsg" },
    { [[新版请用 D:\neovim\launchers\nvim.cmd（终端）或 D:\neovim\launchers\neovidefocus.exe（图形）。]], "WarningMsg" },
  }, true, {})
  return
end

require "user.options"
require "user.keymaps"
require "user.plugins"
require "user.autocommands"
require "user.colorscheme"
-- require "user.cmp"        -- 2026-12-27 第 3 档：改 packer event=InsertEnter 懒加载，config 在 plugins.lua
-- require "user.lsp"        -- 2026-12-28 三块懒加载：改 packer event=BufReadPre/BufNewFile，config 在 plugins.lua
-- require "user.telescope"  -- 2026-12-27 第 3 档：改 packer module 懒加载，config 在 plugins.lua
-- require "user.treesitter" -- 2026-12-28 三块懒加载：改 packer event=BufReadPre/BufNewFile，config 在 plugins.lua
-- 2026-12-30 启动优化（可回退）：设 vim.g.loomy_fast_boot = false 或 0 可恢复原同步加载
-- （Lua false 与 Vimscript 数字 0 均识别；对应 lua vim.g.loomy_fast_boot=false / let g:loomy_fast_boot=0）
if vim.g.loomy_fast_boot == false or vim.g.loomy_fast_boot == 0 then
  require "user.autopairs"
else
  vim.api.nvim_create_autocmd("InsertEnter", {
    once = true,
    callback = function() require "user.autopairs" end,
  })
end
require "user.cnpairs" -- 中文双引号/括号等自动配对
require "user.comment"
-- require "user.nvim-tree"   -- 已改为 packer cmd 懒加载，首次 NvimTreeToggle 时加载
require "user.bufferline"
if vim.g.loomy_fast_boot == false or vim.g.loomy_fast_boot == 0 then
  require "user.lualine"
else
  vim.api.nvim_create_autocmd("UIEnter", {
    once = true,
    callback = function() require "user.lualine" end,
  })
end
require "user.project"
-- require "user.indentline"   -- 2026-12-27 改为 packer 按 ft 懒加载，config 在 plugins.lua 里
require "user.workroot" -- 首页 f/t 与 <C-p> 的搜索起点（cwd 会被启动器带到程序目录）
require "user.alpha" -- Home page
require "user.quickscope"
require "user.hop"
require "user.matchup"
require "user.numb"
require "user.dial"
require "user.colorizer"
require "user.spectre"
require "user.zen-mode"
require "user.neoscroll"
require "user.todo-comments"
require "user.bookmark"
-- require "user.renamer"   -- 2026-12-27 删除 renamer.nvim，改走 LSP 原生 rename
-- require "user.symbol-outline" -- 2026-12-28：改 packer cmd 触发，config 在 plugins.lua
-- require "user.gitsigns"   -- 已改为 packer event 懒加载（BufReadPre）
require "user.git-blame"
if vim.g.loomy_fast_boot == false or vim.g.loomy_fast_boot == 0 then
  require "user.gitlinker"
else
  vim.defer_fn(function() require "user.gitlinker" end, 0)
end
-- require "user.session-manager"
-- require "user.surround"
-- use plugin tpope/vim-surround
if vim.g.loomy_fast_boot == false or vim.g.loomy_fast_boot == 0 then
  require "user.notify"
else
  -- 首次 vim.notify 时才 setup notify，启动期通知不丢失；
  -- 先还原原函数再 require，避免 require 失败或模块未替换 vim.notify 时递归。
  local original_notify = vim.notify
  vim.notify = function(msg, level, opts)
    vim.notify = original_notify
    pcall(require, "user.notify")
    return vim.notify(msg, level, opts)
  end
end
-- require "user.ts-context" -- 2026-12-28：随 nvim-treesitter 懒加载，config 在 plugins.lua
require "user.highlightedyank" -- yank 时闪一下高亮（300ms），见该文件注释
-- require "user.registers"   -- 2026-12-27 删除 registers.nvim
require "user.telescope-file-browser"
require "user.functions"
require "user.runner"
require "user.livepreview"
-- require "user.copilot"   -- 2026-12-27 删除 copilot.vim（启动耗时第一大项）
require "user.illuminate"
-- require "user.lir"
-- require "user.cybu"   -- 2026-12-27 删除 cybu.nvim，H/L 回到 keymaps.lua 的 bnext/bprevious
require "user.winbar"
require "user.nvim-webdev-icons"

require "user.markdown" -- none code, some cmd hint
-- 2026-12-28 从新版移植：\color 宏就地上色 + 有序列表自动连贯重排（纯 Lua，0.9 兼容）
require("user.markdown-color").setup()
require("user.markdown-list").setup()
-- require "user.mdsnippets" -- 2026-12-28：随 LuaSnip 懒加载（InsertEnter），config 在 plugins.lua；顶部 require luasnip 不再启动期拉起引擎
require "user.mdtable" -- :MkTable 9x9 生成任意尺寸表格
require "user.mdlist" -- :RenumberList 重排编号、:ToggleCheckbox 切换勾选框
require "user.toggleterm"
-- require "user.floaterm"   -- 2026-12-27 删除 vim-floaterm（终端走 toggleterm）

require "user.whichkey"
require "user.whichkey_other"
-- markdown_filetype_imap
-- require "user.markdown_insert_map"
require "user.whichkey_comma"

-- 2026-12-30 启动优化：首屏后触发 VeryLazy（驱动 packer 的 vim-illuminate 懒加载）
-- 以 UIEnter 为基准延后 80 ms，确保 illuminate 的 sourcing 不占首屏；
-- headless 无 UIEnter，则由 VimEnter 兜底，避免脚本化场景完全不触发。
local ui_entered = false
local function fire_very_lazy()
  vim.defer_fn(function()
    vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy" })
  end, 80)
end
vim.api.nvim_create_autocmd("UIEnter", {
  once = true,
  callback = function()
    ui_entered = true
    fire_very_lazy()
  end,
})
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.defer_fn(function()
      if not ui_entered then
        fire_very_lazy()
      end
    end, 0)
  end,
})
