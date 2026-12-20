-- 有序列表编号重排 + 任务列表勾选切换
-- :RenumberList / :RenumberSelection  重排有序列表编号（支持选区）
-- :ToggleCheckbox                     切换 - [ ] / - [x]

local M = {}

local function get_lines(buf)
  return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
end

local function is_list_item(line)
  return line:match("^%s*[%-%*%+]%s") ~= nil or line:match("^%s*%d+[.)]%s") ~= nil
end

-- 光标所在连续列表块的范围（1-based，含首尾）；不在列表上返回 nil
local function list_block(buf)
  local lines = get_lines(buf)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  if not lines[row] or not is_list_item(lines[row]) then
    return nil
  end
  local top, bottom = row, row
  while top > 1 and is_list_item(lines[top - 1]) do
    top = top - 1
  end
  while bottom < #lines and is_list_item(lines[bottom + 1]) do
    bottom = bottom + 1
  end
  return top, bottom
end

local function resolve_range(opts)
  if opts and opts.range and opts.range > 0 then
    return opts.line1, opts.line2
  end
  return list_block(vim.api.nvim_get_current_buf())
end

function M.renumber(opts)
  local buf = vim.api.nvim_get_current_buf()
  local s, e = resolve_range(opts)
  if not s then
    vim.notify("RenumberList: 光标不在列表上", vim.log.levels.WARN)
    return
  end

  local lines = get_lines(buf)
  local counters = {} -- 按缩进深度记录当前编号
  local changed, total = false, 0

  for i = s, e do
    local indent, num, sep = lines[i]:match("^(%s*)(%d+)([.)])%s")
    if indent then
      total = total + 1
      local depth = #indent
      -- 该层首次出现时沿用原起始编号（先减 1，下面递增后即为原值）
      if counters[depth] == nil then
        counters[depth] = tonumber(num) - 1
      end
      counters[depth] = counters[depth] + 1
      -- 回到浅层时丢弃更深层的计数
      for k in pairs(counters) do
        if k > depth then
          counters[k] = nil
        end
      end
      local new = lines[i]:gsub("^(%s*)%d+([.)])", "%1" .. counters[depth] .. "%2", 1)
      if new ~= lines[i] then
        lines[i] = new
        changed = true
      end
    end
  end

  if total == 0 then
    vim.notify("RenumberList: 该范围没有有序列表项", vim.log.levels.WARN)
    return
  end

  if changed then
    vim.api.nvim_buf_set_lines(buf, s - 1, e, false, { unpack(lines, s, e) })
    print(string.format("RenumberList: 已重排 %d 个列表项", total))
  else
    print("RenumberList: 编号已连续，无需修改")
  end
end

function M.toggle(opts)
  local buf = vim.api.nvim_get_current_buf()
  local s, e = resolve_range(opts)
  if not s then
    -- 不在列表块里：只处理光标行
    s = vim.api.nvim_win_get_cursor(0)[1]
    e = s
  end

  local lines = get_lines(buf)

  -- 组内只要还有未勾选的，就全勾上；全勾了就全取消
  local has_box, has_unchecked = false, false
  for i = s, e do
    local mark = lines[i]:match("^%s*[%-%*%+]%s+(%[[ xX]%])")
    if mark then
      has_box = true
      if mark:sub(2, 2) == " " then
        has_unchecked = true
      end
    end
  end
  local target = (has_box and not has_unchecked) and " " or "x"

  local touched = 0
  for i = s, e do
    local line = lines[i]
    local ind, mark, rest = line:match("^(%s*[%-%*%+]%s+)(%[[ xX]%])(.*)$")
    if ind then
      -- 已有勾选框：切换状态
      lines[i] = ind .. "[" .. target .. "]" .. rest
      touched = touched + 1
    else
      local ind2, rest2 = line:match("^(%s*[%-%*%+]%s+)(.*)$")
      if ind2 then
        -- 普通列表项：补上勾选框
        lines[i] = ind2 .. "[" .. target .. "] " .. rest2
        touched = touched + 1
      end
    end
  end

  if touched == 0 then
    vim.notify("ToggleCheckbox: 该行不是列表项", vim.log.levels.WARN)
    return
  end

  vim.api.nvim_buf_set_lines(buf, s - 1, e, false, { unpack(lines, s, e) })
  print(string.format("ToggleCheckbox: 已处理 %d 行（%s）", touched, target == "x" and "勾选" or "取消"))
end

-- 注意：命令名加 Md 前缀，避免与 bullets.vim 的 ToggleCheckbox /
-- RenumberList / RenumberSelection 撞名（后者会被它覆盖）
vim.api.nvim_create_user_command("MdRenumberList", function(o)
  M.renumber(o)
end, { range = true, desc = "重排光标所在列表块的有序编号（可用选区）" })

vim.api.nvim_create_user_command("MdRenumberSelection", function(o)
  M.renumber(o)
end, { range = true, desc = "重排选区内的有序编号" })

vim.api.nvim_create_user_command("MdToggleCheckbox", function(o)
  M.toggle(o)
end, { range = true, desc = "切换任务列表勾选状态（可用选区）" })

return M