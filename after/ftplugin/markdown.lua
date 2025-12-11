local opt = vim.opt_local

opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.showbreak = '| '
opt.spell = true
opt.conceallevel = 2
opt.concealcursor = ''
opt.colorcolumn = ''

local mode = require 'config.mode'
if not mode.is_vscode() then
  mode.enable_writing { reason = 'markdown ftplugin' }
end
