local opt = vim.opt
local fn = vim.fn
local has = function(x)
  return fn.has(x) == 1
end

local options = {
  -------------------------------------------------------------------
  -- General
  -------------------------------------------------------------------
  mouse = "a",                                     -- allow the mouse to be used in neovim
  clipboard = "unnamedplus",                       -- allows neovim to access the system clipboard
  completeopt = { "menu", "menuone", "noselect" }, -- mostly just for cmp
  -- completeopt = { "menuone", "noselect" },      -- mostly just for cmp
  scrolloff = 5,                                   -- keep minimum number of screen lines
  sidescrolloff = 5,
  conceallevel = 0,                                -- so that `` is visible in markdown files
  fileencoding = "utf-8",                          -- the encoding written to a file
  backspace = "indent,eol,start",
  textwidth = 0,
  startofline = true,                              -- move the cursor to the first non-blank of the line
  -- 关闭 autochdir：它会在每次切 buffer 时改全局 cwd，干扰 LSP 的 root_dir
  -- 判定、telescope 的相对路径和 nvim-tree 的当前目录。
  -- 需要跟着文件走时用 :cd %:p:h 手动切。
  autochdir = false,
  history = 1000,                                  -- keep 1000 items in the history
  foldlevel = 99,
  foldenable = true,
  visualbell = true,                               -- use visual bell instead of beeping
  virtualedit = "block",                           -- allow virtual editing in Visual block mode
  -------------------------------------------------------------------
  -- Neovim UI
  -------------------------------------------------------------------
  number = true,                                   -- set numbered lines
  relativenumber = true,                           -- set relative numbered lines
  showmode = true,                                 -- we don't need to see things like -- INSERT -- anymore
  showcmd = true,
  ruler = true,
  showtabline = 2,                                 -- always show tabs
  cmdheight = 1,                                   -- more space in the neovim command line for displaying messages
  shiftround = true,                               -- round indent to multiple of 'shiftwidth'
  signcolumn = "yes",                              -- always show the sign column, otherwise it would shift the text each time
  list = true,                                     -- show tab and tailable
  -- set listchars+=nbsp:⦸   "CIRCLED reverse solidus(U+29B8)
  -- »(U+00BB) «(U+00AB) •(U+2022) ▷(U+25B7) →(U2192) ↲(U21b2)
  listchars = { tab = "| ", trail = "▫" },
  -- listchars = { eol = "↲", tab = "▸ ", trail = "▫" },
  -- colorcolumn = "80",
  colorcolumn = "120",
  splitbelow = true,                               -- force all horizontal splits to go below current window
  splitright = true,                               -- force all vertical splits to go to the right of current window
  ignorecase = true,                               -- ignore case in search patterns
  smartcase = true,                                -- smart case
  hlsearch = true,                                 -- highlight all matches on previous search pattern
  incsearch = true,
  cursorline = true,                               -- highlight the current line
  numberwidth = 4,                                 -- set number column width to 2 {default 4}
  wildmode = { "list:longest", "full" },
  -- wildmode = { "list", "longest" },
  wildmenu = true,                                 -- show the possible matches just the above command line
  inccommand = "split",                            -- shows the effects of :substitute, :smagic, and :snomagic as you type
  breakindent = true,
  wrap = false,                                    -- display lines as one long line
  pumheight = 10,                                  -- pop up menu height
  termguicolors = true,                            -- set term gui colors (most terminals support this)
  -- guifont = "monospace:h17",                    -- the font used in graphical neovim applications
  -- guifont = "agave Nerd Font:h14:cANSI:qDRAFT",    -- the font used in graphical neovim applications
  -- 字体与新版（D:\neovim\config\nvim\lua\config\options.lua:91）保持一致：
  --   AgaveNFMono 的 nerd 图标字形比 "agave Nerd Font" 小近一半（同为 24pt 时
  --   U+F057 实测 12×13 vs 21×21），换成 AgaveNFMono 后状态栏 ✖ / ⚠ 的大小、
  --   粗细与新版完全一致。
  guifont = "AgaveNFMono:h18",    -- the font used in graphical neovim applications
  linespace = 2,                      -- 行距(仅 GUI 生效)，让中文上下不贴太紧；大了可调回 3，仍嫌紧可加

  -------------------------------------------------------------------
  -- Tabs, indent
  -------------------------------------------------------------------
  expandtab = true,                                -- convert tabs to spaces
  shiftwidth = 2,                                  -- the number of spaces inserted for each indentation
  tabstop = 2,                                     -- insert 2 spaces for a tab
  smartindent = true,                              -- make indenting smarter again
  autoindent = true,

  -------------------------------------------------------------------
  -- Memory, CPU
  -------------------------------------------------------------------
  timeoutlen = 500,                                -- time to wait for a mapped sequence to complete (in milliseconds)
  undolevels = 5000,
  updatetime = 300,                                -- faster completion (4000ms default)
  synmaxcol = 500,                                 -- Max column for syntax highlight（markdown 长行也能高亮）
  ttimeoutlen = 50,
  lazyredraw = true,
  -- Set grep default grep command with ripgrep
  grepprg = "rg --vimgrep --follow",
  -------------------------------------------------------------------
  -- File
  -------------------------------------------------------------------
  backup = false,                                  -- creates a backup file
  -- if a file is being edited by another program (or was written to file while editing with another program),
  -- it is not allowed to be edited
  writebackup = false,
  undofile = true,                                 -- enable persistent undo
  swapfile = false,                                -- creates a swapfile
}

for k, v in pairs(options) do
  opt[k] = v
end

-- 关闭 netrw（现由 nvim-tree 负责文件浏览）
-- 注意：变量名是 loaded_netrwPlugin，之前误写成 loade_ 导致插件仍被加载
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
-- fillchars 必须走 vim.o 整体字符串：vim.opt.fillchars.eob=" " 会被静默丢弃
-- （新版 0.13 实测过的坑，0.9 同样），缓冲末尾的 ~ 一直可见。2026-12-28 移植修复。
-- 2026-12-30：lastline 由默认 '@' 改为空格，真正去掉窗口末行截断的 "@@@"；
-- 折行末双宽字溢出的 '>' 属 drawline.c 硬编码，由 colorscheme.lua 将 NonText 融背景处理。
vim.o.fillchars = "eob: ,lastline: "

-- Don't pass message to ins-completion-menu
opt.shortmess:append "c"
opt.iskeyword:append "-"
-- opt.whichwrap:append { "<", ">", "[", "]" }    -- hint error
opt.whichwrap:append "<,>,[,]"
opt.formatoptions:remove { "c", "r", "o" }
opt.diffopt:append "vertical"                     -- show diffs side by side
opt.matchpairs:append "<:>,«:»"
-- 中文成对符号，让 % 也能在成对的中文符号间跳转
opt.matchpairs:append { "“:”", "‘:’", "「:」", "『:』", "《:》", "【:】", "（:）" }
-- 2026-12-28 从新版移植：带圈数字 ①-⑳ 按全角 2 格计宽，
-- 避免全角字形被按 1 格裁切/与后字重叠（0.9 已具备 setcellwidths，探针确认）。
pcall(vim.fn.setcellwidths, { { 0x2460, 0x2473, 2 } })
opt.errorformat:append "%f:%l:%c%p%m"

vim.filetype.add({
  extension = {
    conf = "dosini",
  },
})

-- some terminal need
vim.cmd [[
  " set color（termcap 名是 t_Co，不是 t_CO）
  let &t_Co=256
  " some version color incorrect
  let &t_ut=''
  " set cursor sharp
  let &t_SI = "\<Esc>]50;CursorShape=1\x7"
  let &t_SR = "\<Esc>]50;CursorShape=2\x7"
  let &t_EI = "\<Esc>]50;CursorShape=0\x7"

  filetype plugin indent on
  syntax enable
  exec "nohlsearch"
]]

-- K 键统一查 :help（Windows 没有 :Man）
opt.keywordprg = ":help"

if has "linebreak" then
  opt.linebreak = true
end

vim.g.loaded_perl_provider = 0
vim.g.loaded_python_provider = 0
vim.g.loaded_ruby_provider = 0
if vim.fn.has "unix" == 1 then
  vim.g.python3_host_prog = "/usr/bin/python3"
  vim.g.perl_host_prog = "/usr/bin/perl"
else
  --[[ vim.g.python3_host_prog = "c:/python310/python3" ]]
  -- 独立 Python 3.12（C:\Users\Sameul\tools\python312），系统 C:\python3 仍为 3.9 供其他程序使用
  vim.g.python3_host_prog = "C:/Users/Sameul/tools/python312/python.exe"
end

-- Node：Neovim 0.9 的 node provider 固定调用 PATH 里的 node，
-- 因此只在本进程内把独立 Node 26 放到最前，系统 Node 16 不受影响
vim.env.PATH = "C:/Users/Sameul/tools/nodejs-lts;" .. (vim.env.PATH or "")
-- highlight support embedded lua, python and js
vim.g.vimsyn_embed = "lpj"

-- :options can list all configures
-- :h option-list can get help.
-- :notifications can list some warning.
