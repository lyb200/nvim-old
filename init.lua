require "user.options"
require "user.keymaps"
require "user.plugins"
require "user.autocommands"
require "user.colorscheme"
require "user.cmp"
require "user.lsp"
require "user.telescope"
require "user.treesitter"
require "user.autopairs"
require "user.cnpairs" -- 中文双引号/括号等自动配对
require "user.comment"
-- require "user.nvim-tree"   -- 已改为 packer cmd 懒加载，首次 NvimTreeToggle 时加载
require "user.bufferline"
require "user.lualine"
require "user.project"
require "user.indentline"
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
require "user.renamer"
require "user.symbol-outline"
-- require "user.gitsigns"   -- 已改为 packer event 懒加载（BufReadPre）
require "user.git-blame"
require "user.gitlinker"
-- require "user.session-manager"
-- require "user.surround"
-- use plugin tpope/vim-surround
require "user.notify"
require "user.ts-context"
require "user.registers"
require "user.telescope-file-browser"
require "user.functions"
require "user.runner"
require "user.livepreview"
require "user.copilot"
require "user.illuminate"
-- require "user.lir"
require "user.cybu"
require "user.winbar"
require "user.nvim-webdev-icons"

require "user.markdown" -- none code, some cmd hint
require "user.mdsnippets" -- 6x6 ~ 9x9 markdown 表格 snippet，补 friendly-snippets 只到 5x5 的缺口
require "user.mdtable" -- :MkTable 9x9 生成任意尺寸表格
require "user.mdlist" -- :RenumberList 重排编号、:ToggleCheckbox 切换勾选框
require "user.toggleterm"
require "user.floaterm"

require "user.whichkey"
require "user.whichkey_other"
-- markdown_filetype_imap
-- require "user.markdown_insert_map"
require "user.whichkey_comma"
