local status_ok, colorizer = pcall(require, "colorizer")
if not status_ok then
	return
end

-- 排除 markdown：文档里出现的 #FFFFFF 之类的行内文字会被当成色值解析，
-- 每次进入 buffer 都要扫全文，纯文字笔记里没有意义
colorizer.setup({ "*", "!markdown", "!markdown.pandoc", "!text", "!help", "!alpha" }, {
	RGB = true, -- #RGB hex codes
	RRGGBB = true, -- #RRGGBB hex codes
	RRGGBBAA = true, -- #RRGGBBAA hex codes
	rgb_fn = true, -- CSS rgb() and rgba() functions
	hsl_fn = true, -- CSS hsl() and hsla() functions
	css = false, -- Enable all CSS features: rgb_fn, hsl_fn, names, RGB, RRGGBB
	css_fn = false, -- Enable all CSS *functions*: rgb_fn, hsl_fn
	-- Available modes: foreground, background, virtualtext
	mode = "background", -- Set the display mode.)
})
