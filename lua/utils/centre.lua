local M = {}
-- Store the global default scrolloff value at startup
local global_original_scrolloff = vim.o.scrolloff

vim.api.nvim_create_user_command('ToggleCenteredMode', function()
  local buf = vim.api.nvim_get_current_buf()
  local win = vim.api.nvim_get_current_win()

  -- Use a window variable (vim.w) to track the state *for this window*.
  -- Using a buffer variable (vim.b) could lead to confusion if the same
  -- buffer is open in multiple windows.
  local is_centered = vim.w[win].centered_mode

  if not is_centered then
    -- Store the window's original scrolloff in a window variable
    vim.w[win].original_scrolloff = vim.wo[win].scrolloff
    -- Set the window variable state
    vim.w[win].centered_mode = true
    -- Set window-local scrolloff (use vim.wo for window-local options)
    vim.wo[win].scrolloff = 999
    -- Optional: Center the view once when turning it on
    vim.cmd 'normal! zz'
    print('Centered mode ON (Window: ' .. win .. ')')
  else
    -- Restore the original window-local scrolloff from the window variable,
    -- or fall back to the global default if not found (e.g., after config reload)
    vim.wo[win].scrolloff = vim.w[win].original_scrolloff or global_original_scrolloff
    -- Clear the window variable state
    vim.w[win].centered_mode = nil
    vim.w[win].original_scrolloff = nil -- Clean up stored value
    print('Centered mode OFF (Window: ' .. win .. ')')
    -- Optional: Recenter based on new scrolloff value if needed
    -- vim.cmd("normal! z.")
  end
end, {})

-- Map to a key
vim.keymap.set('n', '<leader>cc', ':ToggleCenteredMode<CR>', { noremap = true, silent = true, desc = 'Toggle Centered Mode' })

-- If this is in its own file like lua/utils/centre.lua, you might need:
-- local M = {}
-- return M
-- And then require it in your init.lua: require('utils.centre')
-- If it's directly in init.lua, you don't need the M table.

return M
