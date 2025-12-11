local mode = require 'config.mode'

if mode.is_vscode() then
  require('config.modes.vscode').setup()
  require('config.lazy').setup()
  return
end

vim.g.editor_mode = mode.initial_mode
require 'config.global'
require('config.lazy').setup()

mode.setup_commands()

if mode.should_start_writing() then
  mode.enable_writing { reason = 'startup auto-detect' }
else
  require('config.modes.base').setup()
  mode.ensure_writing_autoload()
end
