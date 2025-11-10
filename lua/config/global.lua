-- Global options tuned for a lean writing environment.

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.markdown_frontmatter = true


local opt = vim.opt
local o = vim.o
o.smartcase = true
o.smartindent = true
o.ignorecase = true

opt.termguicolors = true
opt.number = true
opt.relativenumber = true
opt.signcolumn = 'yes'
opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.mouse = 'a'
opt.clipboard = 'unnamedplus'
opt.fillchars = { eob = ' ' }
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.updatetime = 200
opt.timeoutlen = 300
opt.showmode = false
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.list = false
opt.scrolloff = 6
opt.sidescrolloff = 4
opt.conceallevel = 2
opt.concealcursor = ""
-- subtle cursorline color
vim.cmd([[highlight CursorLine guibg=#2E2E2E ctermbg=236]])
local wo = vim.wo
wo.cursorline = true
wo.cursorcolumn = false
opt.completeopt = 'menuone,noselect'
opt.splitbelow = true
opt.splitright = true
opt.laststatus = 3

vim.diagnostic.config {
  virtual_text = false,
  underline = true,
  signs = true,
}

-- Treat .qmd files as Quarto/Markdown so fences inherit markdown rules.
vim.filetype.add {
  extension = { qmd = 'quarto' },
}

-- Re-use markdown parsers for Quarto buffers (inline + block grammars).
local ts = vim.treesitter
if ts and ts.language then
  ts.language.register('markdown', 'quarto')
  ts.language.register('markdown_inline', 'quarto')
end

-- Populate fenced language map so the regex highlighter recognises common engines.
do
  local existing = vim.g.markdown_fenced_languages or {}
  local seen = {}

  for _, entry in ipairs(existing) do
    seen[entry] = true
  end

  local extras = {
    'bash=sh',
    'r',
    'lua',
  }

  for _, lang in ipairs(extras) do
    if not seen[lang] then
      table.insert(existing, lang)
      seen[lang] = true
    end
  end

  vim.g.markdown_fenced_languages = existing
end


