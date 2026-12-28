require "user.options"
require "user.keymaps"
require "user.plugins"
require "user.autocommands"
require "user.colorscheme"
-- require "user.cmp"        -- 2026-12-27 第 3 档：改 packer event=InsertEnter 懒加载，config 在 plugins.lua
-- require "user.lsp"        -- 2026-12-28 三块懒加载：改 packer event=BufReadPre/BufNewFile，config 在 plugins.lua
-- require "user.telescope"  -- 2026-12-27 第 3 档：改 packer module 懒加载，config 在 plugins.lua
-- require "user.treesitter" -- 2026-12-28 三块懒加载：改 packer event=BufReadPre/BufNewFile，config 在 plugins.lua
require "user.autopairs"
require "user.cnpairs" -- 中文双引号/括号等自动配对
require "user.comment"
-- require "user.nvim-tree"   -- 已改为 packer cmd 懒加载，首次 NvimTreeToggle 时加载
require "user.bufferline"
require "user.lualine"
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
require "user.gitlinker"
-- require "user.session-manager"
-- require "user.surround"
-- use plugin tpope/vim-surround
require "user.notify"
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
