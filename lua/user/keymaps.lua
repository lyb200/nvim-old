local opts = { noremap = true, silent = true }

local term_opts = { silent = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

--Remap space as leader key
keymap("", "<Space>", "<Nop>", opts)
keymap("", "s", "<Nop>", opts)
-- keymap("", ",", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_select_mode = "v",
--   visual_mode = "x",
--   select_mode = "s",
--   terminal_mode = "t",
--   command-line_mode = "c",
--   operator-pending = "o",
--   insert_command-line_mode = "!",
--   insert_command-line_lang-Arg_mode = "l",

-- my Keymaps
keymap("v", "Y", '"+y', opts)
keymap("n", ";", ":", { noremap = true, silent = false })
keymap("v", ";", ":", { noremap = true, silent = false })
keymap("n", ",", ";", { noremap = true, silent = false })

--Remap for dealing with line wrap
keymap("n", "k", "v:count == 0 ? 'gk' : 'k'", { noremap = true, expr = true, silent = true })
keymap("n", "j", "v:count == 0 ? 'gj' : 'j'", { noremap = true, expr = true, silent = true })

-- j, k  Store relative line number jumps in the jumplist
-- if they exceed a threshold.
-- keymap("n", "k", "(v:count > 5 ? \"m'\" . v:count : '') . 'k'", { noremap = true, expr = true })
-- keymap("n", "j", "(v:count > 5 ? \"m'\" . v:count : '') . 'j'", { noremap = true, expr = true })

-- Jump cursor to start or end of current line
keymap("n", "se", 'col(".")==1?"$":"0"', { noremap = true, expr = true, silent = true })
keymap("v", "se", 'col(".")==1?"$":"0"', { noremap = true, expr = true, silent = true })

-- select, delete, yank all document
keymap("o", "al", ":<c-u>normal! ggVG<CR>", opts)
keymap("n", "val", "ggVG", opts)
-- save and quit
keymap("n", "S", ":w<CR>", opts)
keymap("n", "Q", ":q<CR>", opts)

vim.cmd [[
  cnoreabbrev Wq wq
  cnoreabbrev WQ wq
  cnoreabbrev W w
  cnoreabbrev Q q
" Git command
  cnoreabbrev git Git
  cnoreabbrev gitd Git diff
  cnoreabbrev gits Git status
  cnoreabbrev gita Git add .
  cnoreabbrev gitc Git commit -m '
  cnoreabbrev gitp Git push
  cnoreabbrev gitl Git pull
]]

-- vim.cmd ":command! WQ wq"  -- useful
-- keymap("c", "W", "w", opts)
-- keymap("c", "Q", "q", opts)
-- keymap("c", "WQ", "wq", opts)
-- keymap("c", "WQA", "wqa", opts)

-- 原 sudo 保存映射（:w !sudo tee）只适用于 Linux，Windows 无 sudo，已移除

keymap("n", "/", "/\\v", {})
-- keymap("v", "/", "/\\v", {})
keymap("n", "?", "?\\v", {})
-- keymap("v", "?", "?\\v", {})

-- put selected text in register '/'
keymap("v", "<leader>y", ":<C-u>GetSelection<CR>gv", opts)
keymap("v", "<Leader>Y", ":<C-u>GetSelection<CR>:set hlsearch<CR>", opts)

keymap("n", "&", ":&&<CR>", { noremap = true })
keymap("x", "&", ":&&<CR>", { noremap = true })

-- command line mode cursor movement
keymap("c", "<C-A>", "<Home>", { noremap = true, silent = false })
keymap("c", "<C-E>", "<END>", { noremap = true, silent = false })
keymap("c", "<C-P>", "<UP>", { noremap = true, silent = false })
keymap("c", "<C-N>", "<Down>", { noremap = true, silent = false })
keymap("c", "<C-H>", "<Left>", { noremap = true, silent = false })
keymap("c", "<C-L>", "<Right>", { noremap = true, silent = false })
keymap("c", "<M-H>", "<S-Left>", { noremap = true, silent = false })
keymap("c", "<M-L>", "<S-Right>", { noremap = true, silent = false })

keymap("i", "<C-K>", "<UP>", opts)
keymap("i", "<C-J>", "<Down>", opts)
keymap("i", "<C-H>", "<Left>", opts)
keymap("i", "<C-L>", "<Right>", opts)
-- make keymap undo-friendly
keymap("i", "<C-u>", "<C-g>u<C-u>", opts)
keymap("i", "<C-w>", "<C-g>u<C-w>", opts)

-- make :lmap and IM turn off automatically when leaving Insert mode.
-- 2026-12-27：原来是 `keymap("i", "<Esc>", "<ESC>:set iminsert=0 imsearch=0<CR>")`。
-- 那条全局 i 映射会把插件自己为 <Esc> 定义的行为顶掉：实测 telescope 提示窗里
-- <Esc> 只剩这条全局映射，按一下只是退出插入模式、关不掉选择器（要好几次才退出），
-- 而 <C-c> 是 buffer-local 映射，一下就能关。
-- 改为用 InsertLeave 事件清零，语义等价（离开插入模式时把输入法状态复位），但不再占用 <Esc>。
vim.api.nvim_create_autocmd("InsertLeave", {
  group = vim.api.nvim_create_augroup("UserImResetOnInsertLeave", { clear = true }),
  callback = function()
    if vim.bo.iminsert ~= 0 then
      vim.bo.iminsert = 0
    end
    if vim.bo.imsearch ~= 0 then
      vim.bo.imsearch = 0
    end
  end,
})

-- jk 退出插入模式（用惯了，恢复）。
-- 中文输入法下拼音里出现 jk 会误退出，自己权衡。复位同样由上面的 InsertLeave 负责。
keymap("i", "jk", "<Esc>", opts)

-- Normal --
-- Better window navigation
keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)

-- Resize with arrows
keymap("n", "<C-Up>", ":resize +2<CR>", opts)
keymap("n", "<C-Down>", ":resize -2<CR>", opts)
keymap("n", "<C-Left>", ":vertical resize -2<CR>", opts)
keymap("n", "<C-Right>", ":vertical resize +2<CR>", opts)

-- Navigate buffers
keymap("n", "<S-l>", ":bnext<CR>", opts)
keymap("n", "<S-h>", ":bprevious<CR>", opts)

-- 2026-12-27：renamer.nvim 已删，<F2> 改接 LSP 原生重命名（行为不变，少一个插件）
keymap("n", "<F2>", "<cmd>lua vim.lsp.buf.rename()<cr>", opts)
keymap("i", "<F2>", "<cmd>lua vim.lsp.buf.rename()<cr>", opts)

-- Move text up and down enter insert_mode
keymap("n", "<A-j>", "<Esc>:move .+1<CR>==gi", opts)
keymap("n", "<A-k>", "<Esc>:move .-2<CR>==gi", opts)

-- Insert --
-- 原 jk 快速退出插入模式已移除：中文输入法下敲 jk 拼音会误触发。
-- 退出插入模式请用 <Esc>（iminsert/imsearch 由上面的 InsertLeave autocmd 复位，不再靠映射）。

-- Visual --
-- Stay in indent mode
keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)

-- Move text up and down
keymap("v", "<A-j>", ":move .+1<CR>==", opts)
keymap("v", "<A-k>", ":move .-2<CR>==", opts)
keymap("v", "p", '"_dP', opts)

-- Visual Block --
-- Move text up and down
-- keymap("x", "J", ":move '>+1<CR>gv-gv", opts)
-- keymap("x", "K", ":move '<-2<CR>gv-gv", opts)
keymap("x", "<A-j>", ":move '>+1<CR>gv-gv", opts)
keymap("x", "<A-k>", ":move '<-2<CR>gv-gv", opts)

-- Terminal --
-- Better terminal navigation
keymap("t", "<C-h>", "<C-\\><C-N><C-w>h", term_opts)
keymap("t", "<C-j>", "<C-\\><C-N><C-w>j", term_opts)
keymap("t", "<C-k>", "<C-\\><C-N><C-w>k", term_opts)
keymap("t", "<C-l>", "<C-\\><C-N><C-w>l", term_opts)

-- Custom
keymap("n", "<esc><esc>", "<cmd>nohlsearch<cr>", opts)
-- 注意：<TAB> 与 <C-i> 是同一个键码 0x09，映射 <TAB> 会把 Ctrl+I（跳到较新的位置）一起吃掉，
-- 所以这里改用 <C-s>；<C-k> 已用于窗口上移，不能用。
keymap("n", "<C-s>", "<cmd>lua vim.lsp.buf.signature_help()<CR>", opts)
keymap("n", "sc", "<cmd>Bdelete!<CR>", opts)
-- keymap("n", "<F1>", ":e ~/Notes/<cr>", opts)
keymap("n", "<F3>", ":e .<cr>", opts)
keymap("n", "<F4>", "<cmd>Telescope resume<cr>", opts)
keymap("n", "<F5>", "<cmd>mode<CR>", opts)
keymap("n", "<F6>", "<cmd>Telescope commands<CR>", opts)
keymap(
  "n",
  "<F9>",
  [[:echo "hi<" . synIDattr(synID(line("."),col("."),1),"name") . '> trans<' . synIDattr(synID(line("."),col("."),0),"name") . "> lo<" . synIDattr(synIDtrans(synID(line("."),col("."),1)),"name") . ">" . " FG:" . synIDattr(synIDtrans(synID(line("."),col("."),1)),"fg#")<CR>]],
  opts
)
keymap("n", "<F7>", "<cmd>TSHighlightCapturesUnderCursor<cr>", opts)
keymap("n", "<F11>", "<cmd>lua vim.lsp.buf.references()<CR>", opts)
keymap("n", "<F12>", "<cmd>lua vim.lsp.buf.definition()<CR>", opts)
keymap("v", "//", [[y/\V<C-R>=escape(@",'/\')<CR><CR>]], opts)
keymap(
  "n",
  "<C-p>",
  "<cmd>lua require('user.workroot').find_files_dropdown()<cr>",
  opts
)
keymap("n", "<C-t>", "<cmd>lua vim.lsp.buf.document_symbol()<cr>", opts)
-- keymap("n", "<C-s>", "<cmd>vsplit<cr>", opts)
keymap("n", "<C-z>", "<cmd>ZenMode<cr>", opts)
keymap("n", "<c-n>", ":e ~/Notes/<cr>", opts)
-- keymap("n", "<C-\\>", "<cmd>vsplit<cr>", opts)
-- vim.cmd[[nnoremap c* /\<<C-R>=expand('<cword>')<CR>\>\C<CR>``cgn]]
-- vim.cmd[[nnoremap c# ?\<<C-R>=expand('<cword>')<CR>\>\C<CR>``cgN]]
-- keymap("n", "c*", [[/\<<C-R>=expand('<cword>')<CR>\>\C<CR>``cgn]], opts)
-- keymap("n", "c#", [[?\<<C-R>=expand('<cword>')<CR>\>\C<CR>``cgN]], opts)
-- keymap("n", "gx", [[:execute '!brave ' . shellescape(expand('<cfile>'), 1)<CR>]], opts)
-- gx 打开光标下的链接/文件
-- Windows 下没有 $BROWSER，改用 start 调用默认程序；Unix 保留 $BROWSER
if vim.fn.has "win32" == 1 then
  keymap(
    "n",
    "gx",
    [[:silent execute '!start "" ' . shellescape(expand('<cfile>'))<CR>]],
    opts
  )
else
  keymap("n", "gx", [[:silent execute '!$BROWSER ' . shellescape(expand('<cfile>'), 1)<CR>]], opts)
end
-- 放大当前窗口：从 <CR> 改成 <Space><CR>
-- （<CR> 是帮助页跳转、补全确认、quickfix 跳转的关键键，全局占用会把它们一起吃掉）
keymap("n", "<space><CR>", "<cmd>NeoZoomToggle<CR>", { noremap = true, silent = true, nowait = true })

keymap("n", "<space>a", "<cmd>Alpha<cr>", opts)
keymap("n", "<space>e", "<cmd>NvimTreeToggle<cr>", opts)
keymap("n", "<space>h", "<cmd>nohlsearch<CR>", opts)

-- 跳到当前文件所在目录（autochdir 已关，需要时手动切 cwd）
-- 只处理磁盘上真实存在的文件；终端/help/NvimTree 这类无路径 buffer 直接提示，不报错
-- 这里用 vim.keymap.set 而不是本地 keymap() 包装，因为后者只接受字符串 rhs
vim.keymap.set("n", "<space>D", function()
  local dir = vim.fn.expand "%:p:h"
  if dir == "" or vim.fn.isdirectory(dir) == 0 then
    vim.api.nvim_echo({ { "当前 buffer 没有对应的磁盘目录", "WarningMsg" } }, false, {})
    return
  end
  vim.cmd("cd " .. vim.fn.fnameescape(dir))
  vim.api.nvim_echo({ { "cwd -> " .. vim.fn.getcwd() } }, false, {})
end, { noremap = true, silent = true, desc = "跳到当前文件目录" })

-- 启动耗时可视化：\m 打开 :StartupTime 的耗时拆解屏
-- 插件声明在 plugins.lua（dstein64/vim-startuptime，cmd 懒加载）；
-- 用反斜杠前缀而不是 <space>m，因为 <space>m 已是 markdown 分组
-- （<space>mr / <space>mx），不能再占。
keymap("n", "\\m", "<cmd>StartupTime<cr>", opts)

-- Markdown 列表：重排编号 / 切换勾选框（visual 下作用于选区）
keymap("n", "<space>mr", "<cmd>MdRenumberList<cr>", opts)
keymap("x", "<space>mr", ":<C-u>MdRenumberList<cr>", opts)
keymap("n", "<space>mx", "<cmd>MdToggleCheckbox<cr>", opts)
keymap("x", "<space>mx", ":<C-u>MdToggleCheckbox<cr>", opts)

-- my some function
-- can make * at visual characters
-- 注意：函数必须是全局的（不带 s:），否则 :call VSetSearch() 会报
-- E117: Unknown function，x 模式的 * / # 就失效了
vim.cmd [[
  function! VSetSearch(cmdtype)
    let temp = @s
    norm! gv"sy
    let @/ = '\V' . substitute(escape(@s, a:cmdtype.'\'), '\n', '\\n', 'g')
    let @s = temp
  endfunction
]]

keymap("x", "*", ":<C-u>call VSetSearch('/')<CR>/<C-R>=@/<CR><CR>", opts)
keymap("x", "#", ":<C-u>call VSetSearch('?')<CR>?<C-R>=@/<CR><CR>", opts)
