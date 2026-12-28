--
-- markdown-preview.nvim 性能设置
--
-- 默认（refresh_slow = 0）触发条件是 CursorHold/CursorHoldI/CursorMoved/CursorMovedI，
-- 即插入模式下每移动一次光标都会把整篇文档读出来重新渲染、整页重绘。
-- 大文件时这会把单次渲染的几十到几百毫秒叠加到每一次按键上，表现为浏览器更新慢。
-- 设为 1 后只在保存、离开插入模式、光标静止（updatetime = 300ms）时刷新。
vim.g.mkdp_refresh_slow = 1

-- 不在命令行回显预览地址（减少多余输出）
vim.g.mkdp_echo_preview_url = 0

-- 预览页选项：保留同步滚动，关闭无关的可编辑模式
vim.g.mkdp_preview_options = {
  disable_sync_scroll = 0,
  sync_scroll_type = "middle",
  content_editable = 0,
  disable_filename = 0,
}

-- 正文拉丁字母换 Tahoma 的规则放在 css/markdown-extra.css 里（由
-- plugin/zz_mkdp_fix.lua 在启动时与插件内置样式拼成一份交给 mkdp），
-- 这里不再另起一套机制。

--
-- markdown 语法性能
--
-- after/syntax/markdown.vim（vim-markdown 的语法）会额外 include TeX 与 YAML 语法：
-- 文档里每出现一个 $ 就会拉起 tex 语法状态，有 frontmatter 则拉起 yaml。
-- 实测 21000 行文档全文语法扫描：开启 1620ms，关闭这两项后 992ms（省 40%）。
vim.g.vim_markdown_math = 0        -- 不在 markdown 里高亮 LaTeX 公式
vim.g.vim_markdown_frontmatter = 0 -- 不把 YAML frontmatter 交给 yaml 语法

--
-- Bullets.vim
--
vim.g.bullets_enabled_file_types = {
  "markdown",
  "text",
  "gitcommit",
  "scratch",
}
-- 2026-12-28 从新版移植的 bullets 参数（与 D:\neovim plugins/markdown.lua 一致）：
vim.g.bullets_checkbox_markers = " .ox"     -- 勾选框三态：空 / 进行中(x) / 完成(o)
vim.g.bullets_outline_levels = { "num", "abc", "num", "abc" } -- 嵌套层级编号样式
vim.g.bullets_line_spacing = 2              -- 条目之间空一行（配合自动重排模块允许单空行）
vim.g.bullets_renumber_on_change = 0        -- 重排交给 user.markdown-list 自动模块，避免两套逻辑打架

-- 2026-12-28 从新版移植的 vim-table-mode 参数：
vim.g.table_mode_corner = "|"               -- markdown 表格角用 |
-- 两个开关都要关才释放默认 <Leader>tt / <Leader>T 映射（新版实测）
vim.g.table_mode_disable_mappings = 1
vim.g.table_mode_disable_tableize_mappings = 1
-- 启用或禁用默认的key mapping
-- let g:bullets_set_mappings = 0 " default = 1
-- Add a leader key before default mappings:
-- let g:bullets_mapping_leader = '<M-b>'
-- Set <M-b> to the leader before all default mappings:
-- Example: renumbering becomes `<M-b>gN` instead of just `gN`
--
-- 映射
-- Insert new bullet in INSERT mode: <cr> (Return key)
-- Same as in case you want to unmap in INSERT mode (compatibility depends on your terminal emulator): <C-cr>
-- Insert new bullet in NORMAL mode: o
-- Renumber current visual selection: gN
-- Renumber entire bullet list containing the cursor in NORMAL mode: gN
-- Toggle a checkbox in NORMAL mode: <leader>x
-- Demote a bullet (indent it, decrease bullet level, and make it a child of the previous bullet):
--     NORMAL mode: >>
--     INSERT mode: <C-t>
--     VISUAL mode: >
-- Promote a bullet (unindent it and increase the bullet level):
--     NORMAL mode: <<
--     INSERT mode: <C-d>
--     VISUAL mode: >
