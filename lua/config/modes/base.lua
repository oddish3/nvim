local M = {}

function M.setup()
  vim.g.editor_mode = 'base'

  local opt = vim.opt
  opt.wrap = false
  opt.linebreak = false
  opt.breakindent = false
  opt.conceallevel = 0
  opt.concealcursor = ''
  opt.spell = false
  opt.cursorline = false

  require 'config.autocommands'
  require 'config.keymaps'
  require 'utils.statusline'
end

return M
