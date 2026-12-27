-- 2026-12-27：SchemaStore.nvim 已删，原先的 schemastore.json.schemas() 改为空列表。
-- 以后需要某个 json schema（如 package.json）时，在这里手写 { { fileMatch = ..., url = ... } }。
return {
  init_options = {
    provideFormatter = false,
  },
  settings = {
    json = {
      schemas = {},
    },
  },
  setup = {
    commands = {
      -- Format = {
      --   function()
      --     vim.lsp.buf.range_formatting({}, { 0, 0 }, { vim.fn.line "$", 0 })
      --   end,
      -- },
    },
  },
}
