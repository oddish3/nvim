-- Minimal Neovim configuration focused on Markdown writing.

require 'config.global'
require 'config.lazy'
require 'config.autocommands'
require 'config.keymaps'

require 'utils.centre'
require 'utils.spell'
require 'utils.autocap'
require 'utils.frontmatter'
require 'utils.statusline'

local Snacks = require 'snacks'
local Util = _G.Util or {}
_G.Util = Util
Util.ui = Util.ui or {}

-- Helper function to create augroup
local function augroup(name)
  return vim.api.nvim_create_augroup('util_' .. name, { clear = true })
end

-- Define maximize function in Util.ui
Util.ui.maximize = function()
  ---@type {k:string, v:any}[]?
  local maximized = nil
  return Snacks.toggle {
    name = 'maximize',
    get = function()
      return maximized ~= nil
    end,
    set = function(state)
      if state then
        maximized = {}
        local function set(k, v)
          table.insert(maximized, 1, { k = k, v = vim.o[k] })
          vim.o[k] = v
        end
        set('winwidth', 999)
        set('winheight', 999)
        set('winminwidth', 10)
        set('winminheight', 4)
        vim.cmd 'wincmd ='
        -- `QuitPre` seems to be executed even if we quit a normal window, so we don't want that
        -- `VimLeavePre` might be another consideration? Not sure about differences between the 2
        vim.api.nvim_create_autocmd('ExitPre', {
          once = true,
          group = augroup 'restore_max_exit_pre',
          desc = 'Restore width/height when close Neovim while maximized',
          callback = function()
            Util.ui.maximize():set(false)
          end,
        })
      else
        if maximized then
          for _, opt in ipairs(maximized) do
            vim.o[opt.k] = opt.v
          end
          maximized = nil
          vim.cmd 'wincmd ='
        end
      end
    end,
  }
end

vim.api.nvim_create_autocmd('User', {
  pattern = 'VeryLazy',
  callback = function()
    Snacks.toggle.option('spell', { name = 'spelling' }):map '<leader>us'
    Snacks.toggle.option('wrap', { name = 'wrap' }):map '<leader>uw'
    Snacks.toggle.option('relativenumber', { name = 'relative number' }):map '<leader>uL'
    Snacks.toggle.line_number():map '<leader>ul'
    Snacks.toggle.option('conceallevel', { off = 0, on = (vim.o.conceallevel > 0 and vim.o.conceallevel or 2) }):map '<leader>uc'
    Snacks.toggle.treesitter():map '<leader>uT'
    Snacks.toggle.option('background', { off = 'light', on = 'dark', name = 'dark background' }):map '<leader>ub'
    -- Now you can use the maximize toggle
    Util.ui.maximize():map '<leader>wm'
  end,
})

-- Snacks.toggle({
--   name = 'auto format (global)',
--   get = function()
--     return vim.g.autoformat ~= false
--   end,
--   set = function(state)
--     vim.g.autoformat = state
--   end,
-- }):map '<leader>uf'
--
-- Snacks.toggle({
--   name = 'auto format (buffer)',
--   get = function()
--     return vim.b.autoformat ~= false
--   end,
--   set = function(state)
--     vim.b.autoformat = state
--   end,
-- }):map '<leader>uF'


