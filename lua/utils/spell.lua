local M = {}

-- Set spell checking to British English
vim.o.spell = true
vim.o.spelllang = 'en_gb'

-- -- Default mapping for other filetypes
vim.api.nvim_set_keymap('i', '<C-l>', '<c-g>u<Esc>[s1z=`]a<c-g>u', { noremap = true, silent = true })

return M
