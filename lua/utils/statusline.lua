local M = {}

_G.ProjectSymlink = function()
  local path = vim.g.project_current_path or require('project').current_project_path()
  return path and vim.fn.fnamemodify(path, ':t') or '(no project)'
end

vim.cmd [[
let g:currentmode = {
\ 'n'       : '%#String# NORMAL ',
\ 'no'      : '%#String# O-PENDING ',
\ 'v'       : '%#Search# VISUAL ',
\ 'V'       : '%#IncSearch# V-LINE ',
\ "\<C-V>"  : '%#Title# V-BLOCK ',
\ 's'       : '%#ModeMsg# SELECT ',
\ 'S'       : '%#ModeMsg# S-LINE ',
\ "\<C-S>"  : '%#ModeMsg# S-BLOCK ',
\ 'i'       : '%#ModeMsg# INSERT ',
\ 'ic'      : '%#ModeMsg# INSERT-C ',
\ 'ix'      : '%#ModeMsg# INSERT-X ',
\ 'R'       : '%#Substitute# REPLACE ',
\ 'Rc'      : '%#Substitute# REPLACE-C ',
\ 'Rv'      : '%#Substitute# V-REPLACE ',
\ 'Rx'      : '%#Substitute# REPLACE-X ',
\ 'c'       : '%#CurSearch# COMMAND ',
\ 't'       : '%#ModeMsg# TERMINAL ',
\ }
]]

vim.o.statusline = table.concat {
  '%{%g:currentmode[mode()]%}',
  ' ',
  '%{%reg_recording()%}',
  ' %* %t | %y | %*',
  ' %=',
  ' c:%c l:%l/%L %p%%',
  ' %#NonText# ',
  '%{v:lua.ProjectSymlink()}',
  ' %*',
}

return M
