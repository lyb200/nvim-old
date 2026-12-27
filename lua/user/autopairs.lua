-- Setup nvim-cmp.
local status_ok, npairs = pcall(require, "nvim-autopairs")
if not status_ok then
  return
end

npairs.setup {
  check_ts = true,    -- ts stand for tree-sitter
  -- 退格键改由 user/cnpairs.lua 统一接管（中文全角配对也归它判断），
  -- 这里关掉插件自带的 <BS> 映射，避免两套映射互相覆盖
  map_bs = false,
  ts_config = {
    lua = { "string", "source" },
    javascript = { "string", "template_string" },
    java = false,
  },
  disable_filetype = { "TelescopePrompt", "spectre_panel" },
  fast_wrap = {
    map = "<M-e>",
    chars = { "{", "[", "(", '"', "'" },
    pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], "%s+", ""),
    offset = 0, -- Offset from pattern match
    end_key = "$",
    keys = "qwertyuiopzxcvbnmasdfghjkl",
    check_comma = true,
    highlight = "PmenuSel",
    highlight_grey = "LineNr",
  },
}

-- 2026-12-27（第 3 档）：cmp 改为 InsertEnter 才加载，这里不能再启动期 require "cmp"。
-- autopairs ↔ cmp 的联动需求挪到 user/cmp.lua 末尾（cmp 加载完 setup 之后接上）。
