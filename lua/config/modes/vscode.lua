local M = {}

function M.setup()
  vim.g.editor_mode = 'vscode'
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  local opt = vim.opt
  opt.number = true
  opt.relativenumber = false
  opt.clipboard = 'unnamedplus'
  opt.ignorecase = true
  opt.smartcase = true
  opt.timeoutlen = 600

  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { silent = true, noremap = true, desc = desc })
  end

  map({ 'n', 'x' }, '<leader>w', '<Cmd>write<CR>', 'vs-code: write')
  map({ 'n', 'x' }, '<leader>q', '<Cmd>quit<CR>', 'vs-code: quit')
  map('n', '<leader>ff', "<Cmd>call VSCodeNotify('workbench.action.quickOpen')<CR>", 'vs-code: quick open')
  map('n', '<leader>fg', "<Cmd>call VSCodeNotify('workbench.action.quickOpen', '%')<CR>", 'vs-code: quick open with %')
  map('n', '<leader>fb', "<Cmd>call VSCodeNotify('workbench.action.showAllEditors')<CR>", 'vs-code: editors')
  map('n', '<leader>fr', "<Cmd>call VSCodeNotify('workbench.action.openRecent')<CR>", 'vs-code: recent')
  map('n', '<leader>/', "<Cmd>call VSCodeNotify('actions.find')<CR>", 'vs-code: find')

  -- File/Project Navigation

  -- Search
  map('n', '<leader>sp', "<Cmd>call VSCodeNotify('workbench.action.findInFiles')<CR>", 'vs-code: find in files')
  map('n', '<leader>sr', "<Cmd>call VSCodeNotify('workbench.action.replaceInFiles')<CR>", 'vs-code: replace in files')

  -- Git
  map('n', '<leader>gg', "<Cmd>call VSCodeNotify('workbench.view.scm')<CR>", 'vs-code: source control')

  -- Errors/Problems
  map('n', '<leader>xx', "<Cmd>call VSCodeNotify('workbench.actions.view.problems')<CR>", 'vs-code: problems')
  map('n', ']d', "<Cmd>call VSCodeNotify('editor.action.marker.next')<CR>", 'vs-code: next diagnostic')
  map('n', '[d', "<Cmd>call VSCodeNotify('editor.action.marker.prev')<CR>", 'vs-code: prev diagnostic')

  -- Window/Split Management
  map('n', '<leader>wv', "<Cmd>call VSCodeNotify('workbench.action.splitEditor')<CR>", 'vs-code: split vertical')
  map('n', '<leader>ws', "<Cmd>call VSCodeNotify('workbench.action.splitEditorDown')<CR>", 'vs-code: split horizontal')
  map('n', '<leader>wc', "<Cmd>call VSCodeNotify('workbench.action.closeActiveEditor')<CR>", 'vs-code: close editor')

  -- Terminal
  map('n', '<leader>tt', "<Cmd>call VSCodeNotify('workbench.action.terminal.toggleTerminal')<CR>", 'vs-code: toggle terminal')
  map('n', '<leader>tn', "<Cmd>call VSCodeNotify('workbench.action.terminal.new')<CR>", 'vs-code: new terminal')

  map('n', ']]', "<Cmd>call VSCodeNotify('quarto.goToNextCell')<CR>", 'vs-code: next cell')
  map('n', '[[', "<Cmd>call VSCodeNotify('quarto.goToPreviousCell')<CR>", 'vs-code: prev cell')

  map('n', ']h', '/^#\\+ <CR>:noh<CR>', 'next header')
  map('n', '[h', '?^#\\+ <CR>:noh<CR>', 'prev header')
end

return M
