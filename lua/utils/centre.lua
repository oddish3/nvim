local M = {}

_G.augroup = function(name)
  return vim.api.nvim_create_augroup(('simple_%s'):format(name), { clear = true })
end

local function maintain_center_padding()
    local line = vim.api.nvim_win_get_cursor(0)[1]
    local total_lines = vim.api.nvim_buf_line_count(0)
    local win_height = vim.api.nvim_win_get_height(0)
    local needed_padding = math.floor(win_height / 2) - 5
    local current_padding = total_lines - line
    
    if current_padding < needed_padding then
      local lines_to_add = needed_padding - current_padding
      local padding = {}
      for i = 1, lines_to_add do
        table.insert(padding, "")
      end
      vim.api.nvim_buf_set_lines(0, -1, -1, false, padding)
    end
  end

local function remove_trailing_empty_lines()
  local total_lines = vim.api.nvim_buf_line_count(0)
  local last_non_empty = total_lines
  
  -- Find the last non-empty line
  for i = total_lines, 1, -1 do
    local line = vim.api.nvim_buf_get_lines(0, i - 1, i, false)[1]
    if line ~= "" then
      last_non_empty = i
      break
    end
  end
  
  -- Remove trailing empty lines
  if last_non_empty < total_lines then
    vim.api.nvim_buf_set_lines(0, last_non_empty, -1, false, {})
  end
end

vim.api.nvim_create_autocmd({"InsertEnter", "InsertLeave", "CursorMovedI"}, {
  pattern = "*.md",
  callback = maintain_center_padding,
})

-- Only remove padding when leaving buffer (not on save)
vim.api.nvim_create_autocmd("BufLeave", {
  pattern = "*.md",
  callback = remove_trailing_empty_lines,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown", 
  callback = function()
    vim.opt_local.scrolloff = 999
  end,
})

-- auto trim trailing whitespace (silenced)
vim.api.nvim_create_autocmd('BufWritePost', {
  pattern = '*.md',
  group = augroup 'trim_whitespace',
  callback = function()
    local curpos = vim.api.nvim_win_get_cursor(0)
    -- Silent substitution - no output messages
    vim.cmd [[silent! keeppatterns %s/\s\+$//e]]
    vim.api.nvim_win_set_cursor(0, curpos)
  end,
})

return M
