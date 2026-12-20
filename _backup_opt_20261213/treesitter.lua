local status_ok, configs = pcall(require, "nvim-treesitter.configs")
if not status_ok then
  return
end

if vim.fn.has "win32" == 1 then
  require("nvim-treesitter.install").compilers = { "clang", "gcc" }
end

local ft_to_parser = require"nvim-treesitter.parsers".filetype_to_parsername
ft_to_parser.motoko = "typescript"

configs.setup {
  -- ensure_installed = "maintained", -- one of "all", "maintained" (parsers with maintainers), or a list of languages
  sync_install = false, -- install languages synchronously (only applied to `ensure_installed`)
  ignore_install = { "" }, -- List of parsers to ignore installing
  highlight = {
    -- use_languagetree = true,
    enable = true, -- false will disable the whole extension
    -- disable = { "css", "html" }, -- list of language that will be disabled
    -- help 的 parser 已用 :TSUpdate 重装，现与 queries/help 版本一致，
    -- 因此启用 tree-sitter 高亮（parser 2026-12-13 编译，queries 2022-11-30）
    disable = { "css", "markdown" },
    additional_vim_regex_highlighting = false,
  },
  autopairs = {
    enable = true,
  },
  indent = { enable = true, disable = { "yaml", "python", "css", "markdown", "markdown.pandoc" } },
  context_commentstring = {
    enable = true,
    enable_autocmd = false,
  },
  autotag = {
    enable = true,
    disable = { "xml" },
  },
  rainbow = {
    enable = true,
    colors = {
      "Gold",
      "Orchid",
      "DodgerBlue",
      -- "Cornsilk",
      -- "Salmon",
      -- "LawnGreen",
    },
    disable = { "html" },
  },
  --=============================================--
  --== my configs below & ensure_installed opt ==--
  --=============================================--
  textobjects = {
    select = {
      enable = true,
      lookahead = true,
      keymaps = {
        ["af"] = "@function.outer",
        ["if"] = "@function.inner",
        ["ac"] = "@class.outer",
        ["ic"] = "@class.inner",
        ["ia"] = "@parameter.inner",
      },
    },
    swap = {
      enable = true,
      swap_previous = {
        ["{a"] = "@parameter.inner",
      },
      swap_next = {
        ["}a"] = "@parameter.inner",
      },
    },
  },
  ensure_installed = { -- duplicate above
    "c",
    "cpp",
    "javascript",
    "typescript",
    "html",
    "vue",
    "tsx",
    "lua",
    "vim",
    "python",
    "markdown",
    "css",
    "yaml",
    "json",
    "bash",
    "fish",
  },
}
