-- 顶部上下文条（treesitter-context）
-- 2026-12-27 按用户要求"补装到旧版"：这里原来的 setup 写的是 enable = false，
-- 等于插件早就装了、但功能一直关着。现在打开。
local status_ok, context = pcall(require, "treesitter-context")
if not status_ok then
	return
end

context.setup {
	enable = true,
	throttle = true, -- 滚动/编辑时合并刷新，不逐帧重算
	max_lines = 3, -- 最多占 3 行；markdown 一般只需要 1-3 级标题链
	min_window_height = 20, -- 窗口太矮就不占行
	-- line_numbers 保持默认 true：本机开着 relativenumber，关掉它反而会把
	-- 被遮住的那几行旧行号露出来（实测显示 40/39/38 与标题行对不上）。
	-- 打开时由插件用自己的 gutter 画，数字与上下文行对应。
	multiline_threshold = 5, -- 单个多行节点最多折叠成 5 行
	mode = "cursor",
	-- patterns 不覆盖：插件自带 markdown = { 'section' }，
	-- 所以在 markdown 里能显示 "# 章 › ## 节 › ### 小节" 这样的标题链。
}

-- 体积让路（实测后定的阈值，不是照抄大文件阈值）
-- 旧版 treesitter 配置把 markdown 排除在高亮之外（disable = { "css", "markdown" }），
-- 打开上下文条等于重新引入 markdown 解析；而本插件刷新时调的是
-- `get_parser():parse()`（无 ranges 增量），实测"改一行后重新解析"耗时随体积线性涨：
--   242 KB / 3008 行 → 32 ms；631 KB / 7820 行 → 80 ms；
--   1.26 MB / 15539 行 → 158 ms；1.99 MB / 30061 行 → 655 ms
-- 大笔记里每编辑一次就会吃这一下，所以上下文条只在 400 KB / 6000 行以内启用；
-- 超过就自动关掉（CursorMoved 触发刷新时不再解析）。需要在大文件里看标题链，
-- 可手动 :TSContextEnable。
local BIG_SIZE = 400 * 1024
local BIG_LINES = 6000

local function is_big(buf)
	local name = vim.api.nvim_buf_get_name(buf)
	if name == "" then
		return false
	end
	local size = vim.fn.getfsize(name)
	if size < 0 then
		size = 0
	end
	return size > BIG_SIZE or vim.api.nvim_buf_line_count(buf) > BIG_LINES
end

local active = true
local aug = vim.api.nvim_create_augroup("ts_context_bigfile_guard", { clear = true })
vim.api.nvim_create_autocmd({ "BufEnter", "BufReadPost" }, {
	group = aug,
	callback = function(args)
		if is_big(args.buf) then
			if active then
				pcall(context.disable)
				active = false
			end
		elseif not active then
			pcall(context.enable)
			active = true
		end
	end,
})
