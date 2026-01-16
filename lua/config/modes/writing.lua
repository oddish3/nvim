local M = {}

local function apply_writing_options()
  vim.g.editor_mode = 'writing'
  local opt = vim.opt
  opt.wrap = true
  opt.linebreak = true
  opt.breakindent = true
  opt.conceallevel = 2
  opt.concealcursor = ''
  opt.spell = true
  opt.cursorline = true
end

-- local function setup_render_markdown_perf()
--   local patterns = { 'markdown', 'quarto', 'rmd', 'mdx' }
--   local attach_group = vim.api.nvim_create_augroup('RenderMarkdownPerformance', { clear = true })
--
--   vim.api.nvim_create_autocmd('FileType', {
--     group = attach_group,
--     pattern = patterns,
--     callback = function(event)
--       local buf = event.buf
--       if vim.b[buf].render_markdown_perf_attached then
--         return
--       end
--
--       local ok_render, render = pcall(require, 'render-markdown')
--       local ok_state, state = pcall(require, 'render-markdown.state')
--       if not (ok_render and ok_state) then
--         return
--       end
--
--       vim.b[buf].render_markdown_perf_attached = true
--       local buf_group = vim.api.nvim_create_augroup(('RenderMarkdownBuf_%d'):format(buf), { clear = true })
--
--       vim.api.nvim_create_autocmd('InsertEnter', {
--         group = buf_group,
--         buffer = buf,
--         callback = function()
--           if not state.enabled then
--             return
--           end
--           vim.b[buf].render_markdown_resume = true
--           render.disable(buf)
--         end,
--       })
--
--       vim.api.nvim_create_autocmd('InsertLeave', {
--         group = buf_group,
--         buffer = buf,
--         callback = function()
--           if not vim.b[buf].render_markdown_resume then
--             return
--           end
--           vim.defer_fn(function()
--             if vim.api.nvim_buf_is_valid(buf) then
--               render.enable(buf)
--             end
--           end, 120)
--         end,
--       })
--     end,
--   })
-- end

function M.setup()
  apply_writing_options()
  require 'config.autocommands'
  require 'config.keymaps'

  require 'utils.centre'
  require 'utils.spell'
  local autocap = require 'utils.autocap'
  local frontmatter = require 'utils.frontmatter'
  local cmp = require 'utils.cmp'
  require 'utils.statusline'

  local Snacks = require 'snacks'
  local Util = _G.Util or {}
  _G.Util = Util
  Util.ui = Util.ui or {}

  local function augroup(name)
    return vim.api.nvim_create_augroup('util_' .. name, { clear = true })
  end

  Util.ui.maximize = function()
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
          vim.api.nvim_create_autocmd('ExitPre', {
            once = true,
            group = augroup 'restore_max_exit_pre',
            desc = 'restore width/height when closing Neovim while maximized',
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

  local toggles_ready = false
  local function setup_snacks_toggles()
    if toggles_ready then
      return
    end
    toggles_ready = true

    Snacks.toggle.option('spell', { name = 'spelling' }):map '<leader>us'
    Snacks.toggle.option('wrap', { name = 'wrap' }):map '<leader>uw'
    Snacks.toggle.option('relativenumber', { name = 'relative number' }):map '<leader>uL'
    Snacks.toggle.line_number():map '<leader>ul'
    Snacks.toggle.option('conceallevel', { off = 0, on = (vim.o.conceallevel > 0 and vim.o.conceallevel or 2) }):map '<leader>uC'
    Snacks.toggle.treesitter():map '<leader>uT'
    Snacks.toggle.option('background', { off = 'light', on = 'dark', name = 'dark background' }):map '<leader>ub'
    Snacks.toggle({
      name = 'frontmatter',
      get = function()
        return frontmatter.is_enabled()
      end,
      set = function(state)
        frontmatter.set_enabled(state)
      end,
    }):map '<leader>ur'
    Snacks.toggle({
      name = 'auto-capitalize',
      get = function()
        return autocap.is_enabled()
      end,
      set = function(state)
        autocap.set_enabled(state)
      end,
    }):map '<leader>ua'
    Snacks.toggle({
      name = 'completion',
      get = function()
        return cmp.is_cmp_enabled()
      end,
      set = function(state)
        cmp.set_cmp_enabled(state)
      end,
    }):map '<leader>uc'
    Util.ui.maximize():map '<leader>wm'

    Snacks.toggle({
      name = 'auto format (global)',
      get = function()
        return vim.g.autoformat ~= false
      end,
      set = function(state)
        vim.g.autoformat = state
      end,
    }):map '<leader>uf'

    Snacks.toggle({
      name = 'auto format (buffer)',
      get = function()
        return vim.b.autoformat ~= false
      end,
      set = function(state)
        vim.b.autoformat = state
      end,
    }):map '<leader>uF'
  end

  if vim.g.did_very_lazy then
    setup_snacks_toggles()
  else
    vim.api.nvim_create_autocmd('User', {
      pattern = 'VeryLazy',
      once = true,
      callback = setup_snacks_toggles,
    })
  end

  -- Lightweight footer for Markdown without Obsidian's heavy updates
  require('utils.light_footer').setup()

  -- setup_render_markdown_perf()
end

return M
