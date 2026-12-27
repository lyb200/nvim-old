-- vim-highlightedyank：复制（yank）时把复制到的区域闪一下高亮。
-- 插件默认高亮 1000 ms，偏长；收到 300 ms，能看清又不碍眼。
-- 想回到默认就对这行注释掉；想更长就调大数值（毫秒）。
-- 注意：插件本身已在 plugins.lua 用 `use "machakann/vim-highlightedyank"` 装好，
-- 这个文件只负责给它的 Vim 变量赋值，不需要额外依赖。
vim.g.highlightedyank_highlight_duration = 300
