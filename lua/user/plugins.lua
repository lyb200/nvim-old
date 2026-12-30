local fn = vim.fn

-- Automatically install packer
local install_path = fn.stdpath "data" .. "/site/pack/packer/start/packer.nvim"
if fn.empty(fn.glob(install_path)) > 0 then
  PACKER_BOOTSTRAP = fn.system {
    "git",
    "clone",
    "--depth",
    "1",
    "https://github.com/wbthomason/packer.nvim",
    install_path,
  }
  print "Installing packer close and reopen Neovim..."
  vim.cmd [[packadd packer.nvim]]
end

-- Autocommand that reloads neovim whenever you save the plugins.lua file
vim.cmd [[
  augroup packer_user_config
    autocmd!
    autocmd BufWritePost plugins.lua source <afile> | PackerSync
  augroup end
]]

-- Use a protected call so we don't error out on first use
local status_ok, packer = pcall(require, "packer")
if not status_ok then
  return
end

-- my config for window
local run_cmd = "./install.sh"
if vim.fn.has "win32" == 1 then
  run_cmd = "powershell ./install.ps1"
end

-- Have packer use a popup window
packer.init {
  display = {
    open_fn = function()
      return require("packer.util").float { border = "rounded" }
    end,
  },
}

-- Install your plugins here
return packer.startup(function(use)
  -- My plugins here
  use "wbthomason/packer.nvim" -- Have packer manage itself
  use "nvim-lua/popup.nvim" -- An implementation of the Popup API from vim in Neovim
  use "nvim-lua/plenary.nvim" -- Useful lua functions used ny lots of plugins
  use "windwp/nvim-autopairs" -- Autopairs, integrates with both cmp and treesitter
  use "numToStr/Comment.nvim"
  use "kyazdani42/nvim-web-devicons"
  use {
    "kyazdani42/nvim-tree.lua",
    -- commit = "f183c7f31197ae499c3420341fb8b275636a49b8",
    cmd = {
      "NvimTreeToggle",
      "NvimTreeOpen",
      "NvimTreeClose",
      "NvimTreeFocus",
      "NvimTreeRefresh",
    },
    config = function()
      require "user.nvim-tree"
    end,
  }
  use {'akinsho/bufferline.nvim', tag = "v2.*", requires = 'kyazdani42/nvim-web-devicons'}
  -- use "akinsho/bufferline.nvim"
  use "moll/vim-bbye"
  use "nvim-lualine/lualine.nvim" -- status
  -- terminal toggle
  use {
    "akinsho/toggleterm.nvim",
    cmd = {
      "ToggleTerm",
      "ToggleTermToggleAll",
      "TermExec",
      "ToggleTermSendCurrentLine",
      "ToggleTermSendVisualLine",
      "ToggleTermSendVisualSelection",
    },
  }
  -- 2026-12-27 清理：vim-floaterm 已移除（user/floaterm.lua 整份是注释，从没生效；
  -- 终端功能由上面的 toggleterm 承担）。
  use "ahmedkhalf/project.nvim"
  -- 2026-12-27：indent-blankline 改成按文件类型懒加载。它启动时加载自耗约 50 ms，
  -- 而 markdown / text 本来就在 filetype_exclude 里（日常经方笔记压根用不到）。
  -- 只在会真的显示缩进线的代码类 ft 上加载；配置仍走 user/indentline.lua。
  use {
    "lukas-reineke/indent-blankline.nvim",
    ft = {
      "c", "cpp", "lua", "vim", "python", "javascript", "typescript", "tsx",
      "json", "yaml", "css", "html", "sh", "bash", "go", "rust", "java", "toml",
    },
    config = function()
      require "user.indentline"
    end,
  }
  use "goolord/alpha-nvim"
  -- FixCursorHold.nvim 已挪入 nvim-lspconfig 的 requires（2026-12-28 三块懒加载）。
  use "folke/which-key.nvim"
  use "unblevable/quick-scope"
  use "phaazon/hop.nvim"  -- any jump
  use {
    "andymass/vim-matchup",
    -- 2026-12-27（第 3 档）：启动时它要 source plugin 文件并拉起 treesitter 引擎（实测 35–45 ms），
    -- 而经方笔记是 markdown/text，根本用不到配对跳转。改为只在代码类 ft 上加载。
    opt = true,
    ft = {
      "html", "xml", "xhtml", "latex", "tex",
      "c", "cpp", "lua", "python", "javascript", "typescript", "tsx",
      "rust", "go", "java", "sh", "bash", "css", "json", "yaml",
    },
  }
  use "nacro90/numb.nvim"
  use "monaqa/dial.nvim"
  use "norcalli/nvim-colorizer.lua"
  use "windwp/nvim-spectre"
  use "folke/zen-mode.nvim"
  use "karb94/neoscroll.nvim"
  use "folke/todo-comments.nvim"
  use "kevinhwang91/nvim-bqf"
  use "ThePrimeagen/harpoon"
  use "MattesGroeger/vim-bookmarks"
  -- use "lunarvim/vim-solidity"
  use "tpope/vim-surround"
  -- use "ur4ltz/surround.nvim"
  use "tpope/vim-repeat"
  -- use "Shatur/neovim-session-manager"
  use "rcarriga/nvim-notify"
  -- 2026-12-27 清理：tversteeg/registers.nvim 已移除（按 " 自动弹寄存器窗，未自定义、
  -- 日常用不上；删除后 " 回到原生行为）。
  -- use "metakirby5/codi.vim"
  -- 2026-12-27（第 3 档）：NeoZoom 只在按 <space><CR> 触发 :NeoZoomToggle 时才用，
  -- 启动期它自己 require('neo-zoom') 实测约 55 ms，改成命令触发。
  use {
    "nyngwang/NeoZoom.lua",
    branch = "neo-zoom-original",
    opt = true,
    cmd = "NeoZoomToggle",
  }
  use {
    "iamcco/markdown-preview.nvim",
    run = "cd app && npm install",
    -- 不用 ft 加载：packer 的 ft 加载会 packadd 后重跑 FileType，
    -- 导致 ftplugin/syntax/indent 反复加载。改为命令触发，用时才加载。
    cmd = { "MarkdownPreview", "MarkdownPreviewToggle", "MarkdownPreviewStop" },
  }
  -- 2026-12-27 清理：ghillb/cybu.nvim 已移除。它当时抢占 H / L 做 buffer 切换弹窗，
  -- 删除后 H / L 回到 user/keymaps.lua:128-129 的 :bnext / :bprevious（行为不变，少一层弹窗）。
  use {
    "dhruvasagar/vim-table-mode",
    opt = true,
    -- 同理去掉 ft：表格工具按命令使用即可
    cmd = "TableModeToggle",
  }
  use {
    "dkarter/bullets.vim",
    opt = true,
    ft = { "markdown", "text", "gitcommit", "scratch" },
  } -- 对部分文件进行自动编号或重复插入 - or *

  use "machakann/vim-highlightedyank"

  -- Colorschemes
  -- use "folke/tokyonight.nvim"
  -- use "lunarvim/colorschemes" -- A bunch of colorschemes you can try out
  use "lunarvim/darkplus.nvim"
  -- use "rose-pine/neovim"
  -- use "rebelot/kanagawa.nvim"
  use "ajmwagar/vim-deus" -- my favorite colorsche
  -- use "theniceboy/nvim-deus"
  -- use "morhetz/gruvbox"

  -- cmp plugins
  use { -- The completion plugin
    "hrsh7th/nvim-cmp",
    -- commit = "d93104244c3834fbd8f3dd01da9729920e0b5fe7",
    -- 2026-12-27（第 3 档）：补全只在插入模式出现，把 cmp 本体与 setup 延到 InsertEnter。
    -- 2026-12-28（三块懒加载）：LuaSnip / friendly-snippets 改由 requires 带入——
    -- packer 加载 cmp 时先装 requires，user/cmp.lua 顶部 require luasnip 才拿得到；
    -- 不再启动期加载（实测 luasnip+mdsnippets 启动自耗 ~110ms）。
    event = "InsertEnter",
    requires = { "L3MON4D3/LuaSnip", "rafamadriz/friendly-snippets" },
    -- requires 只管注册/安装顺序；运行时先装依赖靠 wants（packer compile.lua 输出 wants，
    -- load.lua loader_apply_wants 在 packadd 本体前递归装载）。实测 requires 不预载。
    wants = { "LuaSnip", "friendly-snippets" },
    config = function()
      require "user.cmp"
    end,
  }
  -- 2026-12-27（第 3 档）：这几个补全源都有 after/plugin 脚本，会在启动期 require('cmp')，
  -- 所以必须跟 nvim-cmp 一起延到 InsertEnter（spec 顺序上 nvim-cmp 在前，先加载先 setup）。
  -- 五个补全源改为纯 opt，由 user/cmp.lua 在 nvim-cmp 就绪后**显式** packer.load 装载。
  -- 为什么不用 event = "InsertEnter"：packer 会把同 event 的插件并成一条 au，按 compiled
  -- 里插件表的顺序加载，声明顺序说了不算；而这些源的 after/plugin 第一行就 require('cmp')，
  -- 排在 nvim-cmp 之前就报 "module 'cmp' not found"（实测过，requires 也不参与排序）。
  use { "hrsh7th/cmp-buffer", opt = true } -- buffer completions
  use { "hrsh7th/cmp-path", opt = true } -- path completions
  use { "hrsh7th/cmp-cmdline", opt = true } -- cmdline completions
  use { "saadparwaiz1/cmp_luasnip", opt = true } -- snippet completions
  use { "hrsh7th/cmp-nvim-lsp", opt = true }
  -- 2026-12-27 清理：cmp-emoji（表情补全）、cmp-nvim-lua（Lua API 补全）已移除，
  -- 笔记里不用 emoji；改配置时 lua_ls 本身就能补 Lua。
  -- use 'David-Kunz/cmp-npm' -- doesn't seem to work

  -- snippets
  -- 2026-12-28（三块懒加载）：opt，由 nvim-cmp 的 requires 在 InsertEnter 时带入。
  -- mdsnippets 的 require 从 init.lua 挪到这里：它顶部 pcall require luasnip，
  -- 启动期 require 会把 LuaSnip 整个拉起来；挪到 LuaSnip 加载后执行，
  -- 其内部 FileType autocmd + 当前 buffer 补装逻辑不变。
  use {
    "L3MON4D3/LuaSnip", --snippet engine
    opt = true,
    config = function()
      require "user.mdsnippets"
    end,
  }
  use { "rafamadriz/friendly-snippets", opt = true } -- a bunch of snippets to use

  -- LSP
  -- 2026-12-28（三块懒加载）：LSP 全家桶延到首个真实文件（BufReadPre/BufNewFile）。
  -- 首页 alpha 不触发这两个事件，启动期不再 require lspconfig/null-ls/lsp_signature
  -- （实测启动自耗 ~200ms）。null-ls / lsp_signature / FixCursorHold 作为 requires
  -- 随 lspconfig 一起装载（packer 先装 requires 再跑 config，user.lsp 里 pcall 都拿得到）。
  -- 以文件直接启动时 BufReadPre 在启动期触发，LSP 照常就绪，行为不变。
  use {
    "neovim/nvim-lspconfig", -- enable LSP
    opt = true,
    event = { "BufReadPre", "BufNewFile" },
    requires = {
      { "jose-elias-alvarez/null-ls.nvim", opt = true }, -- for formatters and linters
      { "ray-x/lsp_signature.nvim", opt = true },
      { "antoinemadec/FixCursorHold.nvim", opt = true }, -- needed to fix lsp doc highlight
    },
    wants = { "null-ls.nvim", "lsp_signature.nvim", "FixCursorHold.nvim" },
    config = function()
      require "user.lsp"
    end,
  }
  -- 2026-12-27 清理：nlsp-settings.nvim（用 json 配 LSP，未实际用）、SchemaStore.nvim
  -- （JSON schema 列表）、filipdutescu/renamer.nvim（<F2> 重命名，与 LSP 原生 rename 重复）
  -- 均已移除。
  -- 2026-12-28：symbols-outline 改命令触发（:SymbolsOutline 用时才加载）。
  use {
    "simrat39/symbols-outline.nvim",
    opt = true,
    cmd = { "SymbolsOutline", "SymbolsOutlineOpen", "SymbolsOutlineClose" },
    config = function()
      require "user.symbol-outline"
    end,
  }
  use {
    "folke/trouble.nvim",
    cmd = "TroubleToggle",
  }
  -- 2026-12-27 清理：github/copilot.vim 已移除（AI 补全在本机是启动耗时第一大项，
  -- 且常与中文笔记输入冲突）。user/copilot.lua 一并删除。
  -- 2026-12-30 启动优化：从 start 改 opt + VeryLazy，保留全部功能，消除启动期 ~23ms sourcing
  use { "RRethy/vim-illuminate", opt = true, event = "User VeryLazy " }

  -- Telescope
  -- 2026-12-27（第 3 档）：telescope 改成"首次 require('telescope…') 才加载"。
  -- 现有键位/首页按钮本来就是 <cmd>lua require('telescope.builtin')…</cmd>，无需启动期就绪；
  -- setup 挪到加载时执行（config）。
  -- 注意：首页 alpha 的 f / r / t 三个按钮写的是 `:Telescope find_files` 这类**命令**，
  -- 不是 lua require；没有 cmd 桩就会报 E492（Not an editor command）。
  -- packer 的 cmd 桩在加载完插件后会把原命令原样重跑，所以这里只需登记 "Telescope"。
  use {
    "nvim-telescope/telescope.nvim",
    opt = true,
    module_pattern = "^telescope",
    cmd = "Telescope",
    config = function()
      require "user.telescope"
    end,
  }
  use "tom-anders/telescope-vim-bookmarks.nvim"
  -- 2026-12-27 清理：telescope-media-files（图片预览）、telescope-ui-select
  -- （lsp 选择器换 telescope 界面，配置里一直是注释状态）已移除；file_browser 保留。
  use "nvim-telescope/telescope-file-browser.nvim"

  -- Treesitter
  -- 2026-12-28（三块懒加载）：TS 族延到首个真实文件（BufReadPre/BufNewFile，
  -- 不用 FileType——alpha 首页会设 filetype=alpha 误触发）。BufReadPre 先于
  -- FileType，插件的 FileType autocmd 注册得上，高亮/rainbow/context 照常 attach。
  -- 四个 TS  companion 作为 requires 随本体装载；user.treesitter 与 user.ts-context
  -- 的 require 从 init.lua 挪到 config。TS 命令登记 cmd 桩，未加载时 :TSUpdate 等仍可用。
  use {
    "nvim-treesitter/nvim-treesitter",
    opt = true,
    event = { "BufReadPre", "BufNewFile" },
    cmd = {
      "TSInstall", "TSInstallInfo", "TSUpdate", "TSUninstall",
      "TSEnable", "TSDisable", "TSBufEnable", "TSBufDisable",
      "TSModuleInfo", "TSEditQuery",
    },
    run = ":TSUpdate",
    requires = {
      { "JoosepAlviste/nvim-ts-context-commentstring", opt = true },
      { "p00f/nvim-ts-rainbow", opt = true },
      { "windwp/nvim-ts-autotag", opt = true },
      { "romgrk/nvim-treesitter-context", opt = true },
    },
    -- 注意：四个 companion 不能用 wants 预载——它们的 plugin/*.vim 第一行就
    -- require nvim-treesitter 模块，先于本体装载必报错（实测）。改为 config 里
    -- 本体 packadd 之后显式 packer.load（与 user/cmp.lua 装补全源同一模式）。
    config = function()
      if _G.packer_plugins then
        require("packer.load")(
          { "nvim-ts-context-commentstring", "nvim-ts-rainbow", "nvim-ts-autotag", "nvim-treesitter-context" },
          {},
          _G.packer_plugins
        )
      end
      require "user.treesitter"
      require "user.ts-context"
    end,
  }

  -- Git
  use {
    "lewis6991/gitsigns.nvim", -- Git integration: signs, hunk actions, blame, etc.
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      require "user.gitsigns"
    end,
  }
  use "f-person/git-blame.nvim" -- Show git blame info
  use "ruifm/gitlinker.nvim" -- Generate shareable file permalinks for several git hosts.
  use {
    "tpope/vim-fugitive",
    cmd = {
      "G",
      "Git",
      "GEdit",
      "Gsplit",
      "Gdiffsplit",
      "Gread",
      "GWrite",
      "Ggrep",
      "GMove",
      "GDelete",
      "GBrowse",
    },
  } -- Git commands in nvim
  use "tpope/vim-rhubarb" -- Fugitive-companion to interact with github

  -- A simple plugin for opening urls in browser
  use { "lyb200/vim-open-url" }

  -- 2026-12-28：启动耗时可视化（:StartupTime），与新版 D:\neovim 同款插件，
  -- 便于新旧版按同一口径拆解启动耗时。命令触发，启动零开销。
  -- 0.9-Windows 适配：插件 0.12 以下分支用 jobstart{pty=1} 起子进程，而 Windows
  -- 的 ConPTY 到 nvim 0.10 才有，0.9 必报 E903（实测）。改为 --input-file 模式：
  -- system() 同步跑一次 nvim --headless --startuptime 生成日志（无 pty 依赖），
  -- 再交给插件可视化。-i NONE 防止子进程退出时写坏用户 shada/oldfiles。
  -- 口径差异：子进程 headless 且不含 shada 读取，比插件原生子进程略快，属已知偏差。
  use {
    "dstein64/vim-startuptime",
    opt = true,
    cmd = "StartupTime",
    config = function()
      vim.g.startuptime_tries = 10
      if vim.fn.has("win32") == 1 and vim.fn.has("nvim-0.10") == 0 then
        vim.api.nvim_create_user_command("StartupTime", function(opts)
          local log = vim.fn.tempname()
          vim.fn.system({
            vim.v.progpath, "--headless", "-i", "NONE",
            "--startuptime", log, "-c", "qa!",
          })
          vim.fn["startuptime#StartupTime"]("", "--input-file", log)
        end, { nargs = "*", bar = true })
      end
    end,
  }

  -- Automatically set up your configuration after cloning packer.nvim
  -- Put this at the end after all plugins
  if PACKER_BOOTSTRAP then
    require("packer").sync()
  end
end)
