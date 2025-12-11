local mode = require 'config.mode'

local plugins = {}

vim.list_extend(plugins, require 'plugins.shared')

if mode.is_vscode() then
  vim.list_extend(plugins, require 'plugins.mode.vscode')
else
  vim.list_extend(plugins, require 'plugins.mode.base')
  vim.list_extend(plugins, require 'plugins.lang.markdown')
end

return plugins
