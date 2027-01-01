# Neovim 0.9 旧版配置（`C:\Users\Sameul\AppData\Local\nvim`）

> **作者**：豆包（2026-12-30 首版，依据本目录现有文件实读整理；数字与结论均标注来源与日期）
>
> 这套是旧版 Neovim **0.9.0-dev** 的完整个人配置，与新版 `D:\neovim`（0.13 + lazy.nvim）**完全隔离**，两套可同时存在、互不影响。
>
> 文档分工：**本文件**＝怎么启动、目录与模块职责、插件与键位、启动优化与回退、已知坑。操作日志不另立文件，看本仓 git 历史；新版的说明在 `D:\neovim\README.md`（仓根），状态、日志与守则在 `D:\neovim\docs\`。

---

## 1. 环境与入口

| 项目 | 值 |
|---|---|
| 内核 | `C:\nvim\bin\nvim.exe`，`NVIM v0.9.0-dev-289+gae6770653`，LuaJIT 2.1.0-beta3 |
| 前端 | `C:\nvim\bin\nvim-qt.exe`（0.2.20；与新版 `D:\neovim\nvim-qt\nvim-qt.exe` 是同一份二进制） |
| 配置目录 | `C:\Users\Sameul\AppData\Local\nvim`（本仓） |
| 数据目录 | `%LOCALAPPDATA%\nvim-data`（`site/` 插件、`undo/`、`shada/`、`mkdp/`、`lsp_servers/` 都在这里） |
| 状态目录 | `%LOCALAPPDATA%\nvim-data\…`（`stdpath('state')`，`work_root` 记忆文件在此） |
| 字体 | `guifont = "AgaveNFMono:h18"`、`linespace = 2`（与新版同字体同字号，图标大小一致） |
| 主题 | `deus`（`ajmwagar/vim-deus`） |
| 配色微调 | 启动后把 `NonText` 前景设为 `Normal` 背景色，让折行末溢出的 `>` 融进背景（见第 9 节） |

**启动方式**

| 方式 | 入口 | 说明 |
|---|---|---|
| GUI（桌面快捷方式，带单实例聚焦） | `C:\nvim\nvim-old.exe`（配套源码 `C:\nvim\nvim-old.cs`） | 单实例：先用 WMI 读进程命令行，找 `--nvim` 指向 `C:\nvim\bin\nvim.exe` 的 nvim-qt 窗口，有就只置前、没有才冷启动；聚焦日志写 `C:\nvim\focus.log`。**任务栏固定项不用它**，原因见下面「任务栏固定项」 |
| GUI（任务栏固定项） | `C:\nvim\bin\nvim-qt.exe`，无参数 | 裸启动即可：全局 `XDG_*` 已撤，nvim-qt 按默认路径读本目录配置。固定项必须直指窗口程序，否则任务栏会把「固定项」和「运行窗口」当成两个应用，各占一个图标 |
| GUI（旧式兜底） | `C:\nvim\start-nvim-old.vbs` | wscript 宿主，无控制台闪窗；先删掉进程里 5 个 `XDG_*`，把 `C:\nvim\bin` 前置到 PATH，再 `nvim-qt.exe --nvim C:\nvim\bin\nvim.exe` |
| 终端 | 先清 `XDG_*`，再 `& C:\nvim\bin\nvim.exe` | 见下条隔离要点，否则会读到新版配置 |

**与新版隔离的关键**：新版启动器会把 `XDG_CONFIG_HOME` 等指向 `D:\neovim`，0.13 内核读那里。旧版必须把这 5 个变量（`CONFIG/DATA/STATE/CACHE_HOME` + `RUNTIME_DIR`）**在子进程里删掉**，0.9 才会走 `%LOCALAPPDATA%` 下的默认路径。混用一次会看到新版配置的"需要 Neovim 0.10"红字守卫。

**坑（2027-01-01 上午遇到，当日已根治，作者：豆包）**：曾出现点任务栏固定项就弹"需要 Neovim 0.10 以上，当前版本是 0.9.0"的红字。原因是当时用户级环境变量里持久留着 5 个指向 `D:\neovim` 的 `XDG_*`，而固定项只指向裸 `C:\nvim\bin\nvim-qt.exe`（不带 `--nvim`、也不清变量），0.9 内核就去加载新版配置。**根治办法是把那 5 个持久变量撤掉**（系统级本来就为空），此后裸 `nvim-qt.exe` 自己就落到本目录配置，不再需要靠启动器清变量。

**任务栏固定项（2027-01-01 17:30 定案，作者：豆包）**：固定项改回直指裸 `C:\nvim\bin\nvim-qt.exe`。因为 Windows 的任务栏分组只看“窗口进程来自哪个 exe”，固定项指向 `nvim-old.exe` 这种包装就会出现“固定项一个图标 + 运行窗口一个图标”的重复（本机实测两版各多一个，共四个图标；给固定项写 `System.AppUserModel.ID` 也合不过来）。代价是失去自定义的单实例聚焦，替代为 Windows 原生行为：应用在运行时点固定项是激活现有窗口，开新实例用右键菜单或中键。桌面快捷方式仍走 `nvim-old.exe`／`start-nvim-old.vbs`，不受影响。

**同日后续（2027-01-01 17:20 起，豆包）**：那 5 个用户级 `XDG_*` 已从「用户环境变量」里撤掉（新版各入口自己会设，不需要持久化），所以从运行中的旧窗口右键固定出来的、只指向裸 `nvim-qt.exe` 的快捷方式现在也能正常启动旧版，不必再手工改指。另在本配置 `init.lua` 顶部加了**反向守卫**：若被 0.10+ 内核加载（比如没设 XDG 裸跑 `D:\neovim\bin\nvim.exe`），先摘掉 `site` 运行时路径、关插件加载，打两行说明后直接 `return`，不会再把 0.9 时代的插件 source 进来报一堆 `tbl_islist` 错。

---

## 2. 启动链路（`init.lua` 的实际顺序）

1. `user.options` 通用选项、GUI 字体、provider 与 PATH 调整
2. `user.keymaps` 108 处映射（`keymap()` 调用数，以普通模式为主，含可视/插入/终端/命令行模式）
3. `user.plugins` packer 声明与懒加载规则（见第 4 节）
4. `user.autocommands` 自动命令（含 markdown 单独 `synmaxcol=20000`）
5. `user.colorscheme` 加载 `deus` + `NonText` 融背景
6. 各功能模块按需 `require`：`autopairs`（可回退为启动加载）、`cnpairs`、`comment`、`bufferline`、`lualine`（可回退）、`project`、`workroot`、`alpha`、`quickscope`、`hop`、`matchup`、`numb`、`dial`、`colorizer`、`spectre`、`zen-mode`、`neoscroll`、`todo-comments`、`bookmark`、`git-blame`、`gitlinker`（可回退）、`notify`（可回退）、`highlightedyank`、`telescope-file-browser`、`functions`、`runner`、`livepreview`、`illuminate`、`winbar`、`nvim-webdev-icons`、`markdown`、`markdown-color`、`markdown-list`、`mdtable`、`mdlist`、`toggleterm`、`whichkey`、`whichkey_other`、`whichkey_comma`
7. 末尾自建 `User VeryLazy`：以 `UIEnter` 为基准延后 80 ms 触发，无界面时由 `VimEnter` 兜底，用来驱动 packer 侧 `opt + User VeryLazy` 的插件（现为 `vim-illuminate`）

被注释掉、由 packer 懒加载接管的模块（**不要**在 `init.lua` 里重新 `require`，否则等于关掉懒加载）：`cmp`、`lsp`、`telescope`、`treesitter`、`indentline`、`nvim-tree`、`symbol-outline`、`gitsigns`、`ts-context`、`mdsnippets`。

---

## 3. 目录结构

```
C:\Users\Sameul\AppData\Local\nvim\
├── init.lua               启动入口，模块顺序 + 回退开关 + VeryLazy 触发
├── lua\user\              所有配置模块（无 lsp.lua，LSP 在 lsp\ 子目录）
│   ├── options.lua        选项集合、字体、provider、setcellwidths、fillchars
│   ├── keymaps.lua        108 处普通模式映射（leader 之外的直键）
│   ├── plugins.lua        packer 声明：61 处 use、懒加载 event/cmd/ft/opt
│   ├── autocommands.lua   自动命令（markdown synmaxcol 20000 等）
│   ├── colorscheme.lua    deus + NonText 融背景
│   ├── lsp\               init.lua / servers.lua / handlers.lua / null-ls.lua / lsp-signature.lua / settings\
│   ├── alpha.lua          首页（按钮 f/e/p/r/t/c/q，居中自算）
│   ├── workroot.lua       首页 f/t 与 <C-p> 的搜索起点（cwd 不可靠时的兜底）
│   ├── lualine.lua / bufferline.lua / winbar.lua / icons.lua / nvim-webdev-icons.lua
│   ├── markdown.lua / markdown-color.lua / markdown-list.lua / mdtable.lua / mdlist.lua / mdsnippets.lua / livepreview.lua
│   ├── whichkey.lua / whichkey_other.lua / whichkey_comma.lua
│   └── 其余：autopairs / cnpairs / cmp / telescope / treesitter / ts-context / gitsigns / gitlinker / git-blame / illuminate / toggleterm / runner / functions / session-manager(未启用)…
├── after\                 file.lua、syntax\markdown.vim
├── ftplugin\              java.lua、markdown.lua、solidity.lua
├── ftdetect\              mo.lua、sol.lua
├── css\markdown-extra.css markdown-preview 的浏览器预览样式
├── scripts\live-server.js 预览用的静态服务
├── fonts\                 codicon.ttf、nonicons.ttf、NotoColorEmoji.ttf
├── spell\                 en.utf-8.add（.spl 为编译产物）
├── plugin\                zz_mkdp_fix.lua；packer_compiled.lua（生成物，已 gitignore）
├── packer.nvim\           空目录（历史遗留，可删）
├── _backup_*\             改前备份（被 .gitignore 排除，见第 8 节）
└── .stylua.toml           代码风格：列宽 120、2 空格、双引号优先、调用不带括号
```

---

## 4. 插件与懒加载（packer）

`lua\user\plugins.lua` 共 **61 处 `use` 声明**；截至 2026-12-30，`%LOCALAPPDATA%\nvim-data\site\pack\packer\start` 下有 **36 个已装插件目录**。保存 `plugins.lua` 会自动 `source` + `PackerSync`；packer 本体缺失时会自动 clone。

| 用途 | 插件 | 加载方式 |
|---|---|---|
| 包管理 | `wbthomason/packer.nvim` | 启动 |
| 基础库 | `popup.nvim`、`plenary.nvim` | 启动 |
| 编辑 | `nvim-autopairs` | 手工：首次 `InsertEnter`（可回退为启动加载） |
| | `Comment.nvim`、`vim-surround`、`vim-repeat`、`vim-highlightedyank`、`numb.nvim`、`dial.nvim` | 启动 |
| 文件树 | `nvim-tree.lua` | `cmd`（`NvimTreeToggle` 等） |
| 标签/状态 | `bufferline.nvim`（`v2.*`）、`lualine.nvim`、`winbar` 相关 | 启动 / `UIEnter`（lualine 可回退） |
| 终端 | `toggleterm.nvim`、`nvim-bqf` | `cmd` / 启动 |
| 项目 | `project.nvim`、`harpoon` | 启动 |
| 缩进线 | `indent-blankline.nvim` | `ft`（代码类文件类型；markdown/text 不在列表内） |
| 首页 | `alpha-nvim` | 启动 |
| 提示 | `which-key.nvim` | 启动 |
| 跳转 | `quick-scope`、`hop.nvim`、`NeoZoom.lua` | 启动 / `cmdNeoZoomToggle` |
| 配对 | `vim-matchup` | `ft`（html/xml/tex/代码等；markdown 不加载） |
| 配色 | `vim-deus`、`darkplus.nvim` | 启动 |
| 补全 | `nvim-cmp` + 5 个源（buffer/path/cmdline/luasnip/nvim-lsp） | `event=InsertEnter`；源为 `opt`，由 `user/cmp.lua` 显式 `packer.load` |
| 片段 | `LuaSnip`、`friendly-snippets` | `opt`，随 cmp 的 `requires`/`wants` 带入；`user/mdsnippets` 在 LuaSnip 加载后执行 |
| LSP | `nvim-lspconfig`（含 `null-ls`、`lsp_signature`、`FixCursorHold`） | `event=BufReadPre,BufNewFile`；依赖用 `requires`+`wants` |
| 大纲/诊断 | `symbols-outline.nvim`、`trouble.nvim` | `cmd` |
| 引用高亮 | `vim-illuminate` | `opt` + `event="User VeryLazy"` |
| 搜索 | `telescope.nvim`（`module_pattern="^telescope"`、`cmd="Telescope"`）、`telescope-file-browser`、`telescope-vim-bookmarks` | 模块/命令触发 |
| 语法 | `nvim-treesitter` + context-commentstring / ts-rainbow / ts-autotag / treesitter-context | `event=BufReadPre,BufNewFile` + `cmd`；四个伴生插件在 `config` 里本体 `packadd` 后显式装载 |
| Git | `gitsigns.nvim`、`git-blame.nvim`、`gitlinker.nvim`、`fugitive`、`vim-rhubarb` | `event=BufReadPre` / 启动 / `cmd` |
| Markdown | `markdown-preview.nvim`、`vim-table-mode`、`bullets.vim` | 全部 `cmd` 触发（不用 `ft`，避免 packadd 后 FileType 重跑） |
| 其它 | `vim-bookmarks`、`zen-mode.nvim`、`neoscroll.nvim`、`todo-comments.nvim`、`nvim-spectre`、`colorizer.lua`、`vim-open-url`、`vim-startuptime` | 启动 / `cmd` |

已移除（不要再加回来，原因都写在各处注释）：`copilot.vim`、`registers.nvim`、`cybu.nvim`、`floaterm`、`renamer.nvim`、`cmp-emoji`、`cmp-nvim-lua`、`nlsp-settings`、`SchemaStore`、`telescope-media-files`、`telescope-ui-select`。

---

## 5. 键位

`mapleader` 与 `maplocalleader` **都是空格**。按 `<Space>` 停留会出 which-key 提示，前缀分组分散在三个文件：

- `lua\user\whichkey.lua`：`<Space>` 主组（Packer / Telescope find / Git / LSP / Surround / Terminal / Treesitter / Markdown / Hop jump …）
- `lua\user\whichkey_comma.lua`：`<Space>,` 逗号组
- `lua\user\whichkey_other.lua`：其余前缀（surround 的 `gs`/`gS`/`ds`、改名缓冲区内的 `<C-i>/<C-a>` 等）

常用直键（均在 `keymaps.lua`，行号为该文件内位置）：

| 键 | 作用 |
|---|---|
| `\m` | `:StartupTime` 启动耗时拆解屏（第 255 行） |
| `<Space>a` | 回首页 alpha；`<Space>e` 文件树；`<Space>h` 取消搜索高亮 |
| `<Space><CR>` | `:NeoZoomToggle` 放大当前窗口 |
| `<Space>mr` / `<Space>mx` | 重排有序列表编号 / 切换勾选框（见第 6 节） |
| `<C-h/j/k/l>` | 窗格间移动；`<C-Up/Down/Left/Right>` 调整窗口尺寸 |
| `<S-h>` / `<S-l>` | 上一个 / 下一个 buffer |
| `Q` / `S` | `:q` / `:w`；`sc` 关闭 buffer（`Bdelete!`） |
| `;` ↔ `,` | 互换（`,` 才是 `:`） |
| `j` / `k` | 折行时按屏幕行移动（带计数则按真实行） |
| `<F2>` | LSP 改名；`<F3>` 打开当前目录；`<F4>` 恢复上次 Telescope；`<F6>` 命令列表；`<F7>` 光标处 TS 捕获组；`<F11>/<F12>` 引用 / 定义 |
| `<C-s>` / `<C-t>` | LSP 签名帮助 / 文档符号 |
| `<C-z>` | ZenMode；`<esc><esc>` 取消高亮 |
| `gx` | 用 `$BROWSER` 打开光标处文件/网址 |
| `K` | 统一走 `:help`（Windows 没有 `:Man`） |
| `/`、`?` | 强制 `\v`（very magic）正则搜索 |

首页 alpha 按钮（`alpha.lua`）：`f` 找文件、`e` 新建、`p` 找项目、`r` 最近文件、`t` 全文搜索、`c` 打开本配置 `init.lua`、`q` 退出。

> `f` / `t` 不是直接调 Telescope，而是先经 `user/workroot.lua` 算"工作根"再搜：从任务栏启动时进程 cwd 是 `C:\nvim\bin`，直接按 cwd 搜只会列几个 exe、grep 永远 0 条，看起来就像"首页按钮坏了"。

---

## 6. Markdown

- **表格**：`:MkTable 9x9`（或 `:MkTable 9 9`，不带参数给默认尺寸）生成表格；`vim-table-mode` 由 `:TableModeToggle` 触发
- **列表**：`:MdRenumberList` 重排编号、`:MdRenumberSelection` 只重排选区、`:MdToggleCheckbox` 切换勾选框；`bullets.vim` 在 markdown/text/gitcommit/scratch 下自动续列表
- **就地上色**：`markdown-color.lua`（纯 Lua，0.9 兼容）支持 `\color` 宏；`markdown-list.lua` 让有序列表插入时自动连贯重排
- **语法与外观**：`after\syntax\markdown.vim`、`ftplugin\markdown.lua`；`conceallevel=0`（保证反引号可见）；markdown 的 `synmaxcol` 单独放宽到 20000，长引用不会被截成半灰半白
- **浏览器预览**：`markdown-preview.nvim`（`:MarkdownPreview` / `:MarkdownPreviewToggle` / `:MarkdownPreviewStop`），样式覆盖在 `css\markdown-extra.css`，静态服务 `scripts\live-server.js`，预览缓存与进程在 `%LOCALAPPDATA%\nvim-data\mkdp`；`plugin\zz_mkdp_fix.lua` 是补丁
- **拼写**：`spell\en.utf-8.add`
- **配对**：中文成对符号（`“”‘’「」『』《》【】（）`）已加入 `matchpairs`，`%` 能在中文符号间跳

---

## 7. 启动优化与回退

**回退开关**：`vim.g.loomy_fast_boot`

```vim
" 恢复启动期同步加载（旧行为）
let g:loomy_fast_boot = 0
" 或
lua vim.g.loomy_fast_boot = false
```

2026-12-30 起两种写法都识别（此前只认 Lua 的 `false`，`let g:…=0` 因为类型是 number 不生效）。

**延后的四项（仅在快启动模式下）**

| 模块 | 平时 | 回退后 |
|---|---|---|
| `autopairs` | 首次 `InsertEnter` | 启动 |
| `lualine` | `UIEnter` | 启动 |
| `gitlinker` | `defer_fn 0` | 启动 |
| `notify` | 首次 `vim.notify` 时 setup（先还原函数再 require，避免递归） | 启动 |

另有 packer 侧懒加载（第 4 节表格），以及 `vim-illuminate` 改 `opt + User VeryLazy`，由 `init.lua` 末尾自建的 VeryLazy 事件驱动（`UIEnter` 后 80 ms；无界面时 `VimEnter` 兜底）。

**实测数字（含出处，避免混用口径）**

| 口径 | 结果 | 来源 |
|---|---|---|
| headless 完整加载（快启动模式） | 约 304–310 ms（三次） | 工作记录 2026-12-30 19:58 条，作者：WorkBuddy |
| GUI nvim-qt 内核首屏（快启动） | 中位 389.8 ms | 工作记录 2026-12-30 19:00 条，作者：WorkBuddy |
| 同上，`loomy_fast_boot=false` 回退基线 | 中位 602.2 ms（省约 212 ms，−35%） | 同上 |
| headless 快启动 vs 回退 | 592/591/610 ms vs 671/686/690 ms（省约 80–90 ms） | 工作记录 2026-12-30 19:10 条，作者：豆包（未采纳为基线） |

数字随机器状态波动，跨天比较前先同口径各测三次。`\m` 随时可看当前拆解。

**0.9 + Windows 的适配**：`vim-startuptime` 插件原生用 `jobstart{pty=1}` 起子进程，而 Windows 的 ConPTY 到 0.10 才有，0.9 必报 E903。本配置改成 `--input-file` 模式：先用 `system()` 同步跑一次 `nvim --headless -i NONE --startuptime <log> -c "qa!"`（`-i NONE` 防止子进程写坏 shada/oldfiles），再把日志交给插件可视化。代价是子进程不读 shada，比插件原生方式略快，属已知口径偏差。

---

## 8. 备份、回退与 git 边界

**改前备份**：任何改动先把原文件复制到

```
_backup_<YYYYMMDD>-<HHMM>_<主题>\
```

现存的例如 `_backup_20261230-1958_loomy_nontext\`、`_backup_startuptime_20261228\`。这些目录被 `.gitignore` 的 `_backup*` 规则排除，不进仓库，也不会被误提交。

**回退一件改动的标准动作**：从对应 `_backup_*` 拷回原文件 → 无界面起一次确认无报错 → 有界面看一次观感。

**仓库**

| 项 | 值 |
|---|---|
| 远端 | `git@github.com:lyb200/nvim-old.git` |
| 分支 | `master` |
| 提交数 | 187（截至 2026-12-30） |

**`.gitignore` 的边界**（进仓库的东西是"配置本身"，不含生成物与二进制）

- 不入库：`plugin\packer_compiled.lua`（`PackerCompile` 生成）、`*.exe`、`*.dll`、`*.bak*`、`*.old`、`_backup*`、`wget-log`
- 入库：`init.lua`、`lua\`、`after\`、`ftplugin\`、`ftdetect\`、`css\`、`scripts\`、`fonts\`、`spell\`、`plugin\zz_mkdp_fix.lua`、`.stylua.toml`

**提交节奏**：只在明确说"提交"时才 `commit` + `push`。提交说明写"是什么问题、怎么改的、怎么回退"，不写空话。

---

## 9. 已知坑（按踩过的次数排序）

1. **cwd 不可靠**：从任务栏/热键启动时 cwd 是 `C:\nvim\bin`，且 `autochdir=false`，所以 grep / 找文件必须先经 `user/workroot.lua` 给搜索起点。别再把 Telescope 直接挂到首页按钮上。
2. **`autochdir` 保持关闭**：开着会在切 buffer 时改全局 cwd，干扰 LSP 的 `root_dir`、Telescope 相对路径与 nvim-tree 当前目录。要跟文件走就用 `:cd %:p:h`。
3. **netrw 已关**：`vim.g.loaded_netrw` 与 `loaded_netrwPlugin` 两个变量都要设（只设前者不够，名字写错成 `loade_` 更无效）。
4. **`fillchars` 必须整串赋值**：`vim.opt.fillchars.eob = " "` 会被静默丢弃，要用 `vim.o.fillchars = "eob: ,lastline: "`。`lastline` 用空格才真正去掉窗口末行的 `@@@`。
5. **折行末的 `>` 关不掉**：双宽字符在行末装不下时，`src/drawline.c` 硬编码画 `>` 并走 `NonText` 高亮组，没有任何选项能关。对策只有把 `NonText` 前景设成 `Normal` 背景色（`colorscheme.lua` 已做），让它融进背景；该符号只画在屏幕上，不写进文件。
6. **markdown 的 `synmaxcol`**：全局 500，markdown/text 单独 20000。经方笔记里一条病历原文就可能上千字节，500 会让引用后半段掉回正文色，一条引用看起来半灰半白。
7. **packer 的 `event` 不保证声明顺序**：同一 event 的插件会被并成一条 autocommand 按编译表顺序加载，`requires` 也不参与排序。cmp 的 5 个补全源因此改成纯 `opt`，由 `user/cmp.lua` 在本体就绪后显式 `packer.load`；treesitter 的 4 个伴生插件同理（它们的 `plugin/*.vim` 第一行就 `require` 本体，抢跑必报错）。
8. **`ft` 懒加载与 markdown-preview 不兼容**：packer 的 `ft` 会 `packadd` 后重跑 `FileType`，导致 `ftplugin/syntax/indent` 反复加载，所以 markdown-preview、table-mode、bullets 全部改命令触发。
9. **0.9 没有 ConPTY**：任何 `jobstart{pty=1}` 的插件都会 E903，需要走 `--input-file` / `system()` 方案（见第 7 节）。
10. **带圈数字 ①-⑳ 的宽度**：内核按 Ambiguous 只给 1 列，回退宋体的全角字形会被左右裁。已用 `setcellwidths({0x2460, 0x2473, 2})` 显式按 2 列覆盖。
11. **`let g:` 与 Lua 的类型差**：Vimscript `0` 是 number，Lua 里 `== false` 不成立。判断布尔开关时要同时兼容 `false` 与 `0`（本仓第 7 节的开关已按此写）。

---

## 10. 与新版 `D:\neovim` 的关系

- **隔离**：两套配置目录、两套数据目录、两套插件管理（这里 packer，新版 lazy.nvim），互不读取；唯一共享的是同一份 `nvim-qt.exe`，单实例靠进程命令行里的 `--nvim` 目标区分归属。
- **对齐项**：字体 `AgaveNFMono:h18`、主题基调、图标集、状态栏观感、`fillchars`、`matchpairs` 中文符号、`synmaxcol` 策略。
- **版本方向**：新版是试验场（0.13 能力全、改得快），成熟且验证过的功能再移植回旧版——已移植的例子：`markdown-color` / `markdown-list`（纯 Lua，0.9 兼容）、`vim-startuptime` 的 `\m` 入口、`fillchars lastline`、`NonText` 融背景。移植时保持"纯 Lua、不依赖 0.10+ API"，否则 0.9 起不来。
- **文档**：新版「怎么用」在仓库根 `D:\neovim\README.md`，状态/日志/守则在 `D:\neovim\docs\`；本仓只有这一份 `README.md`。两个仓的文档都要求**标注作者**（豆包 / WorkBuddy），引用别人的结论要注明来源与是否复核。
