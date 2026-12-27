-- 「工作根」目录：首页 f（Find file）/ t（Find text）以及 <C-p> 的搜索起点。
--
-- 为什么需要它（2026-12-27 实测）：
--   从任务栏启动 nvim-qt 时，进程的 cwd 是 nvim-qt.exe 所在目录 —— 实测
--   getcwd() = C:\nvim\bin。而 telescope 的 find_files / live_grep 默认就按
--   cwd 搜，于是首页的 f 只能列出 bin 下几个 exe、t 永远 0 条结果，看着就像
--   "首页的 t/f 坏了"。两版都是同一个成因（新版启动器 cwd 是 D:\neovim\launchers）。
--   旧版另有 autochdir=false（options.lua），打开文件也不会改 cwd，所以整场会话
--   都停在 C:\nvim\bin。
--
-- 这里不去改全局 cwd（那会影响 LSP 的 root_dir、nvim-tree 的当前目录），
-- 只给这几个入口显式传一个搜索起点：
--   1) vim.g.work_root（想固定就自己设一个）
--   2) 上次退出/切目录时记住的真实工作目录（stdpath('state')/work_root）
--   3) 最近打开过的真实文件所在目录（vim.v.oldfiles，跳过程序目录）
--   4) 家目录
local M = {}

local state_file = vim.fn.stdpath("state") .. "/work_root"

-- 这些前缀属于"程序自己的地盘"，不算工作目录
local app_prefixes = {
  "c:\\nvim",
  "c:\\users\\sameul\\appdata\\local\\nvim",
  "c:\\users\\sameul\\appdata\\local\\nvim-data",
  "d:\\neovim\\bin",
  "d:\\neovim\\launchers",
  "d:\\neovim\\nvim-qt",
  "d:\\neovim\\neovide",
  "d:\\neovim\\data",
  "d:\\neovim\\state",
  "d:\\neovim\\cache",
  "d:\\neovim\\dist",
  "d:\\neovim\\lib",
  "d:\\neovim\\share",
  "c:\\windows",
  "c:\\users\\sameul\\appdata\\local\\temp",
  "c:\\users\\sameul\\appdata\\local\\doubao",
}

local function norm(p)
  return (p:gsub("/", "\\")):lower()
end

local function is_app_dir(dir)
  local p = norm(dir)
  for _, prefix in ipairs(app_prefixes) do
    if p == prefix or p:sub(1, #prefix + 1) == prefix .. "\\" then
      return true
    end
  end
  return false
end

local function is_usable(dir)
  if type(dir) ~= "string" or dir == "" then
    return false
  end
  if vim.fn.isdirectory(dir) ~= 1 then
    return false
  end
  return not is_app_dir(dir)
end

--- 记住一个真实工作目录（程序目录、临时目录不记）
function M.remember(dir)
  dir = dir or vim.fn.getcwd()
  if not is_usable(dir) then
    return
  end
  pcall(vim.fn.writefile, { dir }, state_file)
end

--- 当前搜索起点
function M.root()
  local pinned = vim.g.work_root
  if is_usable(pinned) then
    return pinned
  end

  local ok, lines = pcall(vim.fn.readfile, state_file)
  if ok and lines and lines[1] and is_usable(lines[1]) then
    return lines[1]
  end

  for _, f in ipairs(vim.v.oldfiles or {}) do
    if f ~= "" then
      local d = vim.fn.fnamemodify(f, ":p:h")
      if is_usable(d) then
        return d
      end
    end
  end

  return vim.fn.expand("~")
end

--- 首页 f / <C-p>：在该根目录下找文件
function M.find_files(opts)
  opts = opts or {}
  opts.cwd = M.root()
  require("telescope.builtin").find_files(opts)
end

--- 首页 f 的 <C-p> 版本：下拉、无预览
function M.find_files_dropdown()
  local dropdown = require("telescope.themes").get_dropdown({ previewer = false, cwd = M.root() })
  require("telescope.builtin").find_files(dropdown)
end

--- 首页 t：在该根目录下全文检索
function M.live_grep(opts)
  opts = opts or {}
  opts.cwd = M.root()
  require("telescope.builtin").live_grep(opts)
end

-- 记录工作目录：主动 :cd 过、或退出时停在真实目录上，就记下来
local function setup_autocmds()
  local group = vim.api.nvim_create_augroup("UserWorkRoot", { clear = true })
  vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
      M.remember(vim.fn.getcwd())
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      M.remember(vim.fn.getcwd())
    end,
  })
end

setup_autocmds()

return M
