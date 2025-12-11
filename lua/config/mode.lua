local M = {}

local writing_exts = {
  md = true,
  markdown = true,
  mdx = true,
  qmd = true,
  rmd = true,
}

M.writing_patterns = {}
for ext in pairs(writing_exts) do
  table.insert(M.writing_patterns, '*.' .. ext)
  table.insert(M.writing_patterns, '*.' .. ext:upper())
end

local writing_loaded = false
local writing_loading = false
local autoload_group

local function is_writing_file(path)
  if not path or path == '' then
    return false
  end
  local ext = path:match '%.([^.]+)$'
  if not ext then
    return false
  end
  return writing_exts[ext:lower()] or false
end

local function should_force_writing()
  return vim.env.NVIM_FORCE_WRITING == '1'
end

local function should_force_base()
  return vim.env.NVIM_FORCE_BASE == '1'
end

function M.is_vscode()
  return vim.g.vscode == 1 or vim.g.vscode == true
end

local function detect_initial_mode()
  if M.is_vscode() then
    return 'vscode'
  end
  if should_force_writing() then
    return 'writing'
  end
  if should_force_base() then
    return 'base'
  end

  local argc = vim.fn.argc()
  for idx = 0, argc - 1 do
    local arg = vim.fn.argv(idx)
    if is_writing_file(arg) then
      return 'writing'
    end
  end

  return 'base'
end

M.initial_mode = detect_initial_mode()

function M.should_start_writing()
  return M.initial_mode == 'writing'
end

function M.is_writing_file(path)
  return is_writing_file(path)
end

function M.enable_writing(opts)
  if writing_loaded or writing_loading then
    return
  end
  writing_loading = true

  require('config.modes.writing').setup()

  writing_loaded = true
  writing_loading = false
  vim.g.editor_mode = 'writing'

  if autoload_group then
    pcall(vim.api.nvim_del_augroup_by_id, autoload_group)
    autoload_group = nil
  end

  if opts and opts.reason then
    vim.schedule(function()
      vim.notify(('Writing mode enabled (%s)'):format(opts.reason), vim.log.levels.INFO)
    end)
  end
end

function M.ensure_writing_autoload()
  if writing_loaded or writing_loading or M.is_vscode() or autoload_group then
    return
  end

  autoload_group = vim.api.nvim_create_augroup('WritingModeAutoload', { clear = true })
  vim.api.nvim_create_autocmd({ 'BufNewFile', 'BufReadPre' }, {
    group = autoload_group,
    pattern = M.writing_patterns,
    callback = function()
      M.enable_writing { reason = 'markdown buffer detected' }
    end,
  })
end

function M.is_writing_loaded()
  return writing_loaded
end

function M.setup_commands()
  vim.api.nvim_create_user_command('WritingMode', function()
    if writing_loaded then
      vim.notify('Writing mode already active', vim.log.levels.INFO)
      return
    end
    M.enable_writing { reason = 'manual command' }
  end, { desc = 'Load markdown-focused plugins on demand' })
end

return M
