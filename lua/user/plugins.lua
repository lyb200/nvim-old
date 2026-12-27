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
  use "antoinemadec/FixCursorHold.nvim" -- This is needed to fix lsp doc highlight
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
    -- 2026-12-27（第 3 档）：补全只在插入模式出现，把 cmp 本体与 setup 延到 InsertEnter；
    -- LuaSnip / friendly-snippets 仍启动加载（user/cmp.lua 顶部 require 它们，顺序不能反）。
    event = "InsertEnter",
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
  use "L3MON4D3/LuaSnip" --snippet engine
  use "rafamadriz/friendly-snippets" -- a bunch of snippets to use

  -- LSP
  use "neovim/nvim-lspconfig" -- enable LSP
  -- 2026-12-27 清理：nlsp-settings.nvim（用 json 配 LSP，未实际用）、SchemaStore.nvim
  -- （JSON schema 列表）、filipdutescu/renamer.nvim（<F2> 重命名，与 LSP 原生 rename 重复）
  -- 均已移除。
  use "jose-elias-alvarez/null-ls.nvim" -- for formatters and linters
  use "simrat39/symbols-outline.nvim"
  use "ray-x/lsp_signature.nvim"
  use {
    "folke/trouble.nvim",
    cmd = "TroubleToggle",
  }
  -- 2026-12-27 清理：github/copilot.vim 已移除（AI 补全在本机是启动耗时第一大项，
  -- 且常与中文笔记输入冲突）。user/copilot.lua 一并删除。
  use "RRethy/vim-illuminate"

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
  use {
    "nvim-treesitter/nvim-treesitter",
    run = ":TSUpdate",
  }
  use "JoosepAlviste/nvim-ts-context-commentstring"
  use "p00f/nvim-ts-rainbow"
  use "windwp/nvim-ts-autotag"
  use "romgrk/nvim-treesitter-context"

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

  -- Automatically set up your configuration after cloning packer.nvim
  -- Put this at the end after all plugins
  if PACKER_BOOTSTRAP then
    require("packer").sync()
  end
end)
