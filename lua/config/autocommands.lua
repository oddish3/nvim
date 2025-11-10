-- local group = vim.api.nvim_create_augroup
-- local autocmd = vim.api.nvim_create_autocmd

vim.api.nvim_create_user_command('RememberSeed', function()
  local vault_path = vim.fn.expand('~/repos/quartz/content/concept-bank')
  -- Recursive grep with shuf for randomization
  local cmd = string.format(
    "grep -rl '\\- seed' %s 2>/dev/null | grep '\\.md$' | shuf -n 1",
    vault_path
  )
  local file = vim.fn.system(cmd):gsub('\n', '')
  
  if file ~= '' and vim.fn.filereadable(file) == 1 then
    vim.cmd('edit ' .. vim.fn.fnameescape(file))
  else
    print('No files with "seed" tag found')
  end
end, {})
