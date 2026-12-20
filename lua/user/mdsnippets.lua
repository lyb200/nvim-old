-- N×M Markdown 表格 snippet（补 friendly-snippets 只到 5x5 的缺口）
-- 格式对齐 friendly-snippets 的 table 系列：
--   | Column1 | Column2 |
--   | ------------- | ------------- |
--   | Item1.1 | Item2.1 |
-- 每格都是真实的 Tab 停点，Tab 前进、Shift-Tab 后退
local ok, ls = pcall(require, "luasnip")
if not ok then
  return
end

local function build_nodes(cols, rows)
  local t, i = ls.text_node, ls.insert_node
  local nodes = {}
  local idx = 1

  local function push(node)
    nodes[#nodes + 1] = node
  end

  -- 表头：| Column1 | Column2 | …
  -- 空格放在 tabstop 外面，否则替换占位时会把空格一起吃掉
  push(t("| "))
  for c = 1, cols do
    if c > 1 then
      push(t(" | "))
    end
    push(i(idx, "Column" .. c))
    idx = idx + 1
  end
  push(t(" |"))

  -- 分隔行：| ------------- | ------------- |
  push(t({ "", "|" .. string.rep(" ------------- |", cols) }))

  -- 数据行：占位 Item{列}.{行}
  for r = 1, rows do
    push(t({ "", "| " }))
    for c = 1, cols do
      if c > 1 then
        push(t(" | "))
      end
      push(i(idx, "Item" .. c .. "." .. r))
      idx = idx + 1
    end
    push(t(" |"))
  end

  -- 末尾留一行空，最后光标停 0 号位
  push(t({ "", "" }))
  push(i(0))

  return nodes
end

local snips = {}
for c = 1, 9 do
  for r = 1, 9 do
    if c > 5 or r > 5 then
      snips[#snips + 1] = ls.snippet({
        trig = c .. "x" .. r .. "table",
        dscr = c .. " 列 × " .. r .. " 行表格，Tab 逐格填写",
      }, build_nodes(c, r))
    end
  end
end

ls.add_snippets("markdown", snips)