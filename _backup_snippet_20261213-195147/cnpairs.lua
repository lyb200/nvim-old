-- 中文标点自动配对：输入左半个符号，自动补上右半个，光标停在中间。
--
-- 实现说明（与新版 0.12 配置保持一致的做法）：
-- 不用 nvim-autopairs 的 Rule —— 那会给每个全角符号注册插入模式映射，
-- 中文输入法逐字节提交时会卡在“映射未匹配完”，把后续按键一起吞掉。
-- 这里只挂 InsertCharPre，不改 v:char：左符号由 Neovim 自己插入，
-- 插入完成后在 vim.schedule 里于光标处补一个右符号。光标本来就在左符号
-- 之后，补完自然落在两个符号中间，不涉及任何映射、不发任何按键。
local closer = {
  ["“"] = "”",
  ["‘"] = "’",
  ["《"] = "》",
  ["「"] = "」",
  ["『"] = "』",
  ["【"] = "】",
  ["（"] = "）",
}

-- 右符号反查表，用于“输入右符号时越过已存在的右符号”
local closer_set = {}
for _, c in pairs(closer) do
  closer_set[c] = true
end

vim.api.nvim_create_autocmd("InsertCharPre", {
  group = vim.api.nvim_create_augroup("CnPairInsert", { clear = true }),
  callback = function()
    local ch = vim.v.char

    -- 输入右半个而右侧已经是同一个右半个：不插入，光标右移越过它
    -- （与 nvim-autopairs 对英文引号的处理一致）
    if closer_set[ch] then
      local line = vim.api.nvim_get_current_line()
      local col = vim.api.nvim_win_get_cursor(0)[2]
      if line:sub(col + 1, col + #ch) == ch then
        vim.v.char = ""
        vim.schedule(function()
          if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" then
            return
          end
          vim.api.nvim_feedkeys(
            vim.api.nvim_replace_termcodes("<Right>", true, false, true),
            "i",
            false
          )
        end)
        return
      end
    end

    local close = closer[ch]
    if not close then
      return
    end
    -- 右侧已经是右半个符号就不再补，避免出现 “”” 这样的重复
    local line = vim.api.nvim_get_current_line()
    local col = vim.api.nvim_win_get_cursor(0)[2]
    if line:sub(col + 1, col + #close) == close then
      return
    end
    vim.schedule(function()
      if vim.api.nvim_get_mode().mode:sub(1, 1) ~= "i" then
        return
      end
      local c = vim.api.nvim_win_get_cursor(0)
      -- 二次确认：批量/极快输入时多个回调会挤在一起执行，这里再判一次右侧，
      -- 免得同一位置补出两个右符号
      local cur = vim.api.nvim_get_current_line()
      if cur:sub(c[2] + 1, c[2] + #close) == close then
        return
      end
      pcall(vim.api.nvim_buf_set_text, 0, c[1] - 1, c[2], c[1] - 1, c[2], { close })
    end)
  end,
})

-- ---------------------------------------------------------------------------
-- 退格：光标停在空的成对符号中间时，一次删掉两个
-- 与英文括号的行为对齐：``""`` 光标居中按退格两个都删；光标在右符号之后按
-- 退格只删右符号（这种情况走普通退格）。
-- nvim-autopairs 只认它自己规则表里的括号，全角符号不在其中，所以中文这一层
-- 由这里自己判断；非中文配对的情况原样转交给 nvim-autopairs 处理
-- （英文括号的成对删除、tree-sitter 条件等逻辑都还在它里面）。
-- autopairs 的 config.map_bs 已关掉，避免它和这里的映射互相覆盖。
-- ---------------------------------------------------------------------------
local function cn_pair_at_cursor()
  local line = vim.api.nvim_get_current_line()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  for open, close in pairs(closer) do
    if
      col >= #open
      and line:sub(col - #open + 1, col) == open
      and line:sub(col + 1, col + #close) == close
    then
      return #open, #close
    end
  end
  return nil
end

vim.keymap.set("i", "<BS>", function()
  local open_len, close_len = cn_pair_at_cursor()
  if open_len then
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    vim.api.nvim_buf_set_text(0, row - 1, col - open_len, row - 1, col + close_len, { "" })
    return
  end
  -- 其余交给 nvim-autopairs；它没加载就直接发一个退格
  -- "ni"：n = 不再走映射（否则会重新命中本映射造成死循环），i = 立刻插入按键流
  local npairs = package.loaded["nvim-autopairs"]
  local keys
  if npairs and npairs.autopairs_bs then
    keys = npairs.autopairs_bs(vim.api.nvim_get_current_buf())
  else
    keys = vim.api.nvim_replace_termcodes("<BS>", true, false, true)
  end
  vim.api.nvim_feedkeys(keys, "ni", false)
end, { noremap = true, silent = true })