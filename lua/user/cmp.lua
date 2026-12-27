local cmp_status_ok, cmp = pcall(require, "cmp")
if not cmp_status_ok then
  return
end

-- cmp-dap 已移除，不再需要 dap 缓冲区判断
local snip_status_ok, luasnip = pcall(require, "luasnip")
if not snip_status_ok then
  return
end

require("luasnip/loaders/from_vscode").lazy_load()

local check_backspace = function()
  local col = vim.fn.col "." - 1
  return col == 0 or vim.fn.getline("."):sub(col, col):match "%s"
end

local icons = require "user.icons"

local kind_icons = icons.kind

cmp.setup {
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body) -- For `luasnip` users.
    end,
  },

  enabled = function()
    return vim.api.nvim_buf_get_option(0, "buftype") ~= "prompt"
  end,

  mapping = cmp.mapping.preset.insert {
    -- <C-k>/<C-j> 让位给光标上下移动（keymaps.lua:98-99）。
    -- 选候选改用 <Tab>/<S-Tab>，和 D:\neovim 新版保持一致。
    -- ["<C-k>"] = cmp.mapping.select_prev_item(),
    -- ["<C-j>"] = cmp.mapping.select_next_item(),
    ["<C-b>"] = cmp.mapping(cmp.mapping.scroll_docs(-1), { "i", "c" }),
    ["<C-f>"] = cmp.mapping(cmp.mapping.scroll_docs(1), { "i", "c" }),
    -- ["<C-Space>"] = cmp.mapping(cmp.mapping.complete(), { "i", "c" }),
    ["<C-y>"] = cmp.mapping(cmp.mapping.complete(), { "i", "c" }),
    -- ["<C-y>"] = cmp.config.disable, -- Specify `cmp.config.disable` if you want to remove the default `<C-y>` mapping.
    ["<C-e>"] = cmp.mapping {
      i = cmp.mapping.abort(),
      c = cmp.mapping.close(),
    },
    -- Accept currently selected item. If none selected, `select` first item.
    -- Set `select` to `false` to only confirm explicitly selected items.
    ["<CR>"] = cmp.mapping.confirm { select = true },
    -- snippet 展开/跳格优先于补全菜单：否则输入 6x6table 之类触发词后
    -- cmp 弹窗会吃掉 Tab，表格永远展不开
    ["<Tab>"] = cmp.mapping(function(fallback)
      if luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      elseif cmp.visible() then
        cmp.select_next_item()
      else
        fallback()
      end
    end, {
      "i",
      "s",
    }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, {
      "i",
      "s",
    }),
  },
  formatting = {
    fields = { "kind", "abbr", "menu" },
    format = function(entry, vim_item)
      -- Kind icons
      vim_item.kind = string.format("%s", kind_icons[vim_item.kind])

      -- vim_item.kind = string.format('%s %s', kind_icons[vim_item.kind], vim_item.kind) -- This concatonates the icons with the name of the item kind
      -- NOTE: order matters
      vim_item.menu = ({
        -- nvim_lsp = "[LSP]",
        -- nvim_lua = "[Nvim]",
        -- luasnip = "[Snippet]",
        -- buffer = "[Buffer]",
        -- path = "[Path]",
        -- emoji = "[Emoji]",

        nvim_lsp = "",
        luasnip = "",
        buffer = "",
        path = "",
      })[entry.source.name]
      return vim_item
    end,
  },
  -- 2026-12-27：nvim_lua（cmp-nvim-lua）、emoji（cmp-emoji）来源已随插件删除
  sources = {
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "path" },
  },
  confirm_opts = {
    behavior = cmp.ConfirmBehavior.Replace,
    select = false,
  },
  -- documentation = true,
  window = {
    -- documentation = "native",
    documentation = {
      border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
      winhighlight = "NormalFloat:Pmenu,NormalFloat:Pmenu,CursorLine:PmenuSel,Search:None",
    },
    completion = {
      border = { "╭", "─", "╮", "│", "╯", "─", "╰", "│" },
      winhighlight = "NormalFloat:Pmenu,NormalFloat:Pmenu,CursorLine:PmenuSel,Search:None",
    },
  },
  experimental = {
    ghost_text = false,
    -- native_menu = false,
  },
}

-- 2026-12-27（第 3 档）：从 user/autopairs.lua 挪过来的 autopairs ↔ cmp 联动。
-- 原来在启动期 require，cmp 变懒加载后必须等 cmp 真正 setup 完再接。
local cmp_autopairs_ok, cmp_autopairs = pcall(require, "nvim-autopairs.completion.cmp")
if cmp_autopairs_ok then
  cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done { map_char = { tex = "" } })
end

-- 2026-12-27（第 3 档）：五个补全源（cmp-buffer / cmp-path / cmp-cmdline / cmp_luasnip /
-- cmp-nvim-lsp）在 plugins.lua 里是纯 opt，没有自己的加载触发，由这里统一装上。
-- 顺序在这里写死，cmp 一定先就绪，源的 after/plugin 里 require('cmp') 才拿得到。
if _G.packer_plugins then
  require("packer.load")(
    { "cmp-buffer", "cmp-path", "cmp-cmdline", "cmp_luasnip", "cmp-nvim-lsp" },
    {},
    _G.packer_plugins
  )
end
