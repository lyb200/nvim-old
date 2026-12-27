-- =====================================================================
--  旧环境（Neovim 0.9 + packer.nvim）markdown-preview 补丁
--
--  现象：:MarkdownPreview 报
--        E492: Not an editor command: MarkdownPreview
--        Error in packer_compiled: .../packer.nvim/lua/packer/load.lua:91
--
--  原因：markdown-preview.nvim 的 plugin/mkdp.vim 只在 markdown buffer 的
--        FileType / BufEnter 事件里用 `command! -buffer` 定义命令：
--            autocmd FileType * ... call s:init_command()
--        而 packer 的 cmd 懒加载流程是
--            delcommand  ->  packadd  ->  重放原命令
--        packadd 只注册了那条 autocmd，命令要等下一个 FileType 事件才出现，
--        于是 packer 重放时命令还不存在，直接 E492。
--
--  修法：在 packer 之后（文件名 zz_ 前缀保证最后加载）定义全局同名命令，
--        自己 packadd 并直接调用 autoload 函数，绕开 -buffer 命令的时序问题。
--        文件名必须排在 packer_compiled.lua 之后，否则会被它覆盖。
-- =====================================================================

-- =====================================================================
--  预览样式：中文两端对齐（与插件版本解耦）
--
--  mkdp 的 g:mkdp_markdown_css 指向的文件会**整体替换**内置
--  app/_static/markdown.css（app/routes.js 直接把该文件当
--  /_static/markdown.css 吐出去），所以交给它的必须是
--  "内置样式 + 自己的规则"的完整一份，不能只放自己的规则。
--
--  这里改为运行时拼接，不再手工复制：
--    css/markdown-extra.css     只放本仓库自己的规则（唯一要维护的文件）
--    <cache>/mkdp/markdown.css  启动时由 内置样式 + 上面那份 拼出来
--  插件升级换了内置 CSS 会自动重建（比较内置/本地文件的 mtime+大小），
--  改了自己的 extra.css 也会自动重建，不需要任何手工同步。
-- =====================================================================
local function mkdp_build_css()
  local extra = vim.fn.fnamemodify((vim.env.LOCALAPPDATA or "") .. "/nvim/css/markdown-extra.css", ":p")
  if vim.fn.filereadable(extra) == 0 then
    return nil
  end

  -- 找插件内置样式：packpath 下的 pack/*/{opt,start}/markdown-preview.nvim
  local builtin = nil
  for _, pat in ipairs({
    "pack/*/opt/markdown-preview.nvim/app/_static/markdown.css",
    "pack/*/start/markdown-preview.nvim/app/_static/markdown.css",
    "opt/markdown-preview.nvim/app/_static/markdown.css",
    "start/markdown-preview.nvim/app/_static/markdown.css",
  }) do
    local hit = vim.fn.globpath(vim.o.packpath, pat, false, true)
    if #hit > 0 then
      builtin = hit[1]
      break
    end
  end
  if not builtin or vim.fn.filereadable(builtin) == 0 then
    return nil -- 找不到就不接管，保持插件默认样式
  end

  -- 放在 data 目录：稳定，不受 TEMP 清理影响（stdpath("cache") 在本机会落到
  -- %TEMP%\nvim 下，被清理后预览就没样式了，所以不用 cache）
  local outdir = vim.fn.stdpath("data") .. "/mkdp"
  local target = outdir .. "/markdown.css"
  local stampf = outdir .. "/markdown.css.stamp"

  local function readall(p)
    local f = io.open(p, "rb")
    if not f then return nil end
    local s = f:read("*a")
    f:close()
    return s
  end

  local stamp = table.concat({
    builtin, tostring(vim.fn.getfsize(builtin)), tostring(vim.fn.getftime(builtin)),
    extra, tostring(vim.fn.getfsize(extra)), tostring(vim.fn.getftime(extra)),
  }, "|")

  if vim.fn.filereadable(target) == 1 and readall(stampf) == stamp then
    return target -- 已是最新，直接用
  end

  local base, add = readall(builtin), readall(extra)
  if not base or not add then
    return nil
  end

  vim.fn.mkdir(outdir, "p")
  local out = io.open(target, "wb")
  if not out then
    return nil
  end
  out:write(base)
  out:write("\n\n")
  out:write(add)
  out:close()

  local sf = io.open(stampf, "wb")
  if sf then
    sf:write(stamp)
    sf:close()
  end
  return target
end

local built_ok, built_css = pcall(mkdp_build_css)
if built_ok and built_css then
  vim.g.mkdp_markdown_css = built_css
end

local function ensure_loaded()
  if vim.fn.exists("g:loaded_mkdp") == 0 then
    vim.cmd("packadd markdown-preview.nvim")
  end
  -- autoload 函数按名加载，不依赖 -buffer 命令
  if vim.fn.exists("*mkdp#util#open_preview_page") == 0 then
    vim.cmd("runtime! autoload/mkdp/util.vim")
  end
end

vim.api.nvim_create_user_command("MarkdownPreview", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#open_preview_page()")
end, { nargs = 0, desc = "浏览器预览（补丁版）" })

vim.api.nvim_create_user_command("MarkdownPreviewToggle", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#toggle_preview()")
end, { nargs = 0, desc = "切换预览（补丁版）" })

vim.api.nvim_create_user_command("MarkdownPreviewStop", function()
  ensure_loaded()
  vim.cmd("call mkdp#util#stop_preview()")
end, { nargs = 0, desc = "停止预览（补丁版）" })