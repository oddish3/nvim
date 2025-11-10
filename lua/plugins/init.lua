return {
  {
    'oddish3/do-stata.nvim',
    ft = { 'stata' }, -- only load for Stata files
    opts = {
      stata_ver = 'StataMP',
    },
  },
  {
    'm4xshen/hardtime.nvim',
    lazy = false,
    dependencies = { 'MunifTanjim/nui.nvim' },
    opts = {},
  },
  {
    'lewis6991/gitsigns.nvim',
    -- event = "LazyFile",
    keys = {
      {
        ']h',
        function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            require('gitsigns.actions').nav_hunk 'next'
          end
        end,
        desc = 'git: next hunk',
      },
      {
        '[h',
        function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            require('gitsigns.actions').nav_hunk 'prev'
          end
        end,
        desc = 'git: prev hunk',
      },
      {
        '<leader>hb',
        function()
          require('gitsigns.actions').blame_line { full = true }
        end,
        desc = 'git: blame line',
      },
      {
        '[H',
        function()
          require('gitsigns.actions').nav_hunk 'first'
        end,
        desc = 'git: first hunk',
      },
      {
        '[H',
        function()
          require('gitsigns.actions').nav_hunk 'last'
        end,
        desc = 'git: last hunk',
      },
      {
        '<leader>hp',
        function()
          require('gitsigns.actions').preview_hunk_inline()
        end,
        desc = 'git: preview hunk inline',
      },
      {
        '<leader>hP',
        function()
          require('gitsigns.actions').preview_hunk()
        end,
        desc = 'git: preview hunk',
      },
      { '<leader>hR', ':Gitsigns reset_buffer<CR>', desc = 'git: reset buffer' },
      { '<leader>hS', ':Gitsigns stage_buffer<CR>', desc = 'git: stage buffer' },
      { '<leader>hs', ':Gitsigns stage_hunk<CR>', mode = { 'n', 'v' }, desc = 'git: stage hunk' },
      { '<leader>hr', ':Gitsigns reset_hunk<CR>', mode = { 'n', 'v' }, desc = 'git: reset hunk' },
      { '<leader>hh', ':Gitsigns setqflist<CR>', mode = { 'n', 'v' }, desc = 'git: set qflist' },
      { 'ih', ':<C-U>Gitsigns select_hunk<CR>', mode = { 'o', 'x' }, desc = 'git: select hunk' },
    },
    ---@type Gitsigns.Config
    opts = {
      numhl = true,
      attach_to_untracked = true,
      _new_sign_calc = true,
      _refresh_staged_on_update = true,
    },
  },
  -- Visuals & interface
  {
    'HakonHarnes/img-clip.nvim',
    event = 'VeryLazy',
    opts = {
      default = {
        dir_path = '/Users/user/repos/quartz/content/assets',
        relative_to_current_file = false,
        relative_template_path = true, -- This generates relative links
        file_name = '%Y-%m-%d-%H-%M-%S',
      },
    },
    keys = {
      { '<leader>ip', '<cmd>PasteImage<cr>', desc = 'Paste image from system clipboard' },
    },
  },
  {
    'rebelot/kanagawa.nvim',
    priority = 1000,
    lazy = false,
    config = function()
      require('kanagawa').setup {
        colors = {
          theme = {
            all = {
              ui = {
                bg_gutter = 'none',
              },
            },
          },
        },
      }
      vim.cmd.colorscheme 'kanagawa'
      vim.api.nvim_set_hl(0, 'TermCursor', { fg = '#A6E3A1', bg = '#A6E3A1' })
    end,
  },
  { 'nvim-tree/nvim-web-devicons', lazy = true },
  {
    'goolord/alpha-nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      local alpha = require 'alpha'
      local dashboard = require 'alpha.themes.dashboard'

      dashboard.section.buttons.val = {
        dashboard.button('e', '  > New file', ':ene <BAR> startinsert <CR>'),
        dashboard.button('f', '󰈞  > Find files', ':Telescope find_files<CR>'),
        dashboard.button('r', '  > Recent', ':Telescope oldfiles<CR>'),
        dashboard.button('s', '  > Settings', ':e $MYVIMRC<CR>'),
        dashboard.button('q', '󰅚  > Quit NVIM', ':qa<CR>'),
      }

      alpha.setup(dashboard.opts)
    end,
  },
  -- Core writing helpers
  {
    'obsidian-nvim/obsidian.nvim',
    version = '*',
    -- enabled = false,
    lazy = true,
    event = {
      'BufReadPre *.md',
      'BufNewFile *.md',
      'BufReadPre *.qmd',
      'BufNewFile *.qmd',
    },
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    opts = {
      legacy_commands = false,
      workspaces = {
        {
          name = 'vault',
          path = '/Users/user/repos/quartz/content',
        },
      },
      note_id_func = function(title)
        if title ~= nil and title ~= '' then
          -- Lowercase, replace spaces with dashes
          return title:gsub('%s+', '-'):gsub('[^%w%-]', ''):lower()
        else
          -- Fallback if no title is provided
          return tostring(os.date '%Y-%m-%d')
        end
      end,

      frontmatter = {
        enabled = false,
      },

      daily_notes = {
        folder = '04-projects/0-daily',
      },

      backlinks = {
        parse_headers = true,
      },

      completion = {
        nvim_cmp = true,
        min_chars = 1,
        match_case = false,
        create_new = true,
      },

      preferred_link_style = 'wiki',

      ui = {
        enable = true,
      },
    },
  },
  {
    'oddish3/autolist.nvim',
    ft = { 'markdown', 'text', 'tex', 'plaintex', 'norg' },
    config = function()
      require('autolist').setup {}

      vim.api.nvim_create_autocmd('FileType', {
        pattern = { 'markdown', 'text', 'tex', 'plaintex', 'norg' },
        callback = function(event)
          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
          end
          -- map('i', '<Tab>', '<cmd>AutolistTab<cr>', 'Autolist indent forward')
          map('i', '<S-Tab>', '<cmd>AutolistShiftTab<cr>', 'Autolist indent backward')
          map('i', '<CR>', '<CR><cmd>AutolistNewBullet<cr>', 'Autolist new bullet')
          map('n', 'o', 'o<cmd>AutolistNewBullet<cr>', 'Autolist new bullet below')
          map('n', 'O', 'O<cmd>AutolistNewBulletBefore<cr>', 'Autolist new bullet above')
          map('n', 'dd', 'dd<cmd>AutolistRecalculate<cr>', 'Autolist recalc after delete')
          map('v', 'd', 'd<cmd>AutolistRecalculate<cr>', 'Autolist recalc visual delete')
        end,
      })
    end,
  },
  -- Navigation & editing ergonomics
  {
    'nvim-telescope/telescope.nvim',
    cmd = 'Telescope',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'benfowler/telescope-luasnip.nvim' },
      { 'nvim-telescope/telescope-ui-select.nvim' },
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      {
        -- 'jmbuhr/telescope-zotero.nvim',
        dir = '/Users/user/repos/public/telescope-zotero.nvim',
        dependencies = {
          { 'kkharji/sqlite.lua' },
        },
        -- cmd = 'Telescope zotero',
        config = function()
          require('zotero').setup {
            notes = {
              dir = '/Users/user/repos/quartz/content/reference-bank/papers',
              filename = function(item)
                return (item.citekey or 'untitled') .. '.md'
              end,
            },
          }
        end,
      },
    },
    config = function()
      local telescope = require 'telescope'
      local actions = require 'telescope.actions'
      local telescope_config = require 'telescope.config'
      local vimgrep_arguments = { unpack(telescope_config.values.vimgrep_arguments) }
      table.insert(vimgrep_arguments, '--glob')
      table.insert(vimgrep_arguments, '!docs/*')

      telescope.setup {
        defaults = {
          vimgrep_arguments = vimgrep_arguments,
          path_display = { 'smart' },
          layout_strategy = 'flex',
          layout_config = { prompt_position = 'top' },
          sorting_strategy = 'ascending',
          mappings = {
            i = {
              ['<esc>'] = actions.close,
              ['<C-j>'] = actions.move_selection_next,
              ['<C-k>'] = actions.move_selection_previous,
            },
          },
        },
        pickers = {
          find_files = {
            hidden = true,
            find_command = { 'rg', '--files', '--hidden', '--glob', '!.git/*' },
          },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
          fzf = {
            fuzzy = true,
            case_mode = 'smart_case',
          },
        },
      }

      telescope.load_extension 'fzf'
      telescope.load_extension 'ui-select'
      telescope.load_extension 'zotero'
    end,
  },
  {
    'folke/which-key.nvim',
    event = 'VeryLazy', -- you had "LazyFile", usually "VeryLazy" is standard
    lazy = true,
    enabled = true,
    opts = {
      plugins = {
        presets = {
          operators = false,
          motions = false,
          text_objects = false,
        },
      },
      win = {
        border = 'rounded', -- or "single", your choice
      },
      spec = {
        { '<BS>', desc = 'treesitter: decrement selection', mode = 'x' },
        { '<C-Space>', desc = 'treesitter: increment selection', mode = { 'x', 'n' } },
        {
          mode = { 'n', 'v' },
          -- { '<leader>a', group = 'avante', icon = { icon = ' ', color = 'cyan' } },
          -- { '<leader><tab>', group = 'tabs' },
          { '<leader>c', group = 'code' },
          { '<leader>f', group = 'file/find' },
          { '<leader>g', group = 'git' },
          { '<leader>h', group = 'hunks' },
          { '<leader>q', group = 'quit/session' },
          { '<leader>s', group = 'search' },
          { '<leader>u', group = 'ui', icon = { icon = '󰙵 ', color = 'cyan' } },
          { '<leader>x', group = 'diagnostics/quickfix', icon = { icon = '󱖫 ', color = 'green' } },
          { '[', group = 'prev' },
          { ']', group = 'next' },
          { 'g', group = 'goto' },
          { 'gs', group = 'surround' },
          { 'z', group = 'fold' },
          {
            '<leader>b',
            group = 'buffer',
            expand = function()
              return require('which-key.extras').expand.buf()
            end,
          },
          {
            '<leader>w',
            group = 'windows',
            proxy = '<C-W>',
            expand = function()
              return require('which-key.extras').expand.win()
            end,
          },
          { 'gx', desc = 'util: open with system app' },
        },
      },
      disable = { ft = { 'minifiles' } },
    },
    keys = {
      {
        '<leader>u',
        group = 'ui',
        icon = { icon = '󰙵 ', color = 'cyan' },
      },
      {
        '<leader>?',
        function()
          require('which-key').show { global = false }
        end,
        desc = 'which-key: buffer keymaps',
      },
      {
        '<C-W><Space>',
        function()
          require('which-key').show { keys = '<C-W>', loop = true }
        end,
        desc = 'which-key: window hydra mode',
      },
    },
  },
  {
    'stevearc/oil.nvim',
    cmd = 'Oil',
    keys = {
      { '-', '<cmd>Oil<cr>', desc = 'Open Oil file explorer' },
    },
    opts = {
      default_file_explorer = true,
      view_options = {
        show_hidden = true,
      },
    },
  },
  {
    'akinsho/toggleterm.nvim',
    keys = [[<c-\>]],
    cmd = { 'ToggleTerm' },
    opts = {
      open_mapping = [[<c-\>]],
      direction = 'float',
    },
  },
  {
    'ggandor/leap.nvim',
    config = function()
      vim.keymap.set({ 'n', 'x', 'o' }, 's', '<Plug>(leap-forward)')
      vim.keymap.set({ 'n', 'x', 'o' }, 'S', '<Plug>(leap-backward)')
      vim.keymap.set('n', 'gs', '<Plug>(leap-from-window)')

      local leap = require 'leap'
      leap.opts.preview = function(ch0, ch1, ch2)
        return not (ch1:match '%s' or (ch0:match '%a' and ch1:match '%a' and ch2:match '%a'))
      end

      leap.opts.equivalence_classes = {
        ' \t\r\n',
        '([{',
        ')]}',
        '\'"`',
      }

      require('leap.user').set_repeat_keys('<enter>', '<backspace>')
    end,
  },
  { 'wellle/targets.vim', event = 'VeryLazy' },
  -- {
  --   'kylechui/nvim-surround',
  --   version = '*',
  --   event = 'VeryLazy',
  --   config = true,
  -- },
  {
    'numToStr/Comment.nvim',
    event = 'VeryLazy',
    opts = {},
  },

  -- Snippets & completion
  {
    'L3MON4D3/LuaSnip',
    event = 'InsertEnter',
    dependencies = {
      {
        dir = '/Users/user/repos/public/luasnip-latex-snippets.nvim',
        -- 'oddish3/luasnip-latex-snippets.nvim',
        ft = { 'markdown', 'tex', 'latex' },
        cond = function()
          return vim.fn.isdirectory '/Users/user/repos/public/luasnip-latex-snippets.nvim' == 1
        end,
        config = function()
          local ok, latex_snippets = pcall(require, 'luasnip-latex-snippets')
          if not ok then
            vim.notify('luasnip-latex-snippets not available; skipping LaTeX snippet setup', vim.log.levels.DEBUG)
          else
            latex_snippets.setup {
              use_treesitter = true,
              block_markdown_text_snippets_in_math = true,
              disable_math_snippets_in_text_commands = true,
            }
          end
          require('luasnip').config.setup { enable_autosnippets = true }
          require('luasnip.loaders.from_lua').load { paths = '~/.config/nvim/LuaSnip/' }
        end,
      },
      -- { 'rafamadriz/friendly-snippets', event = 'InsertEnter' },
    },
    config = function()
      local ls = require 'luasnip'
      ls.config.set_config {
        history = true,
        updateevents = 'TextChanged,TextChangedI',
        enable_autosnippets = true,
        store_selection_keys = '<C-s>',
      }

      -- require('luasnip.loaders.from_vscode').lazy_load()

      -- vim.keymap.set({ 'i', 's' }, '<C-l>', function()
      --   if ls.expand_or_locally_jumpable() then
      --     ls.expand_or_jump()
      --   end
      -- end, { silent = true, desc = 'Expand or jump snippet' })

      vim.keymap.set({ 'i', 's' }, '<C-h>', function()
        if ls.jumpable(-1) then
          ls.jump(-1)
        end
      end, { silent = true, desc = 'Jump to previous snippet' })

      vim.keymap.set({ 'i', 's' }, '<C-j>', function()
        if ls.choice_active() then
          ls.change_choice(1)
        end
      end, { silent = true, desc = 'Cycle snippet choice' })
    end,
  },
  {
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      'L3MON4D3/LuaSnip',
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'saadparwaiz1/cmp_luasnip',
      'lukas-reineke/cmp-under-comparator',
      'hrsh7th/cmp-nvim-lsp',
      -- 'jmbuhr/cmp-pandoc-references',
      {
        dir = '/Users/user/repos/public/cmp-pandoc-references',
      },
      'ray-x/cmp-treesitter',
    },
    config = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'

      local function undo_break()
        local keys = vim.api.nvim_replace_termcodes('<C-g>u', true, true, true)
        vim.api.nvim_feedkeys(keys, 'n', true)
      end

      cmp.setup {
        -- enabled = function()
        --   local context = require 'cmp.config.context'
        --   -- Disable in comments
        --   if vim.api.nvim_get_mode().mode == 'c' then
        --     return true
        --   end
        --
        --   -- Check if in math environment using your utils
        --   local utils = require 'utils.luasnip-latex'
        --   if utils.in_mathzone() then
        --     return false
        --   end
        --
        --   return not context.in_treesitter_capture 'comment' and not context.in_syntax_group 'Comment'
        -- end,
        snippet = {},
        matching = {
          disallow_fuzzy_matching = false,
          disallow_fullfuzzy_matching = false,
          disallow_partial_fuzzy_matching = false,
          disallow_partial_matching = false,
          disallow_prefix_unmatching = false,
        },
        sorting = {
          comparators = {
            cmp.config.compare.offset,
            cmp.config.compare.exact,
            cmp.config.compare.score,
            cmp.config.compare.recently_used,
            cmp.config.compare.locality,
            require('cmp-under-comparator').under,
            cmp.config.compare.kind,
            cmp.config.compare.sort_text,
            cmp.config.compare.length,
            cmp.config.compare.order,
          },
        },
        window = {
          completion = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered(),
        },
        mapping = cmp.mapping.preset.insert {
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-d>'] = cmp.mapping.scroll_docs(4),
          ['<C-u>'] = cmp.mapping.scroll_docs(-4),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping(function(fallback)
            if cmp.visible() then
              undo_break()
              cmp.confirm { select = true }
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<Tab>'] = cmp.mapping(function(fallback)
            if luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
              return
            end
            if cmp.visible() then
              local entry = cmp.get_selected_entry()
              if not entry then
                cmp.select_next_item { behavior = cmp.SelectBehavior.Select }
              else
                undo_break()
                cmp.confirm { select = true }
              end
              return
            end
            fallback()
          end, { 'i', 's' }),
          ['<S-Tab>'] = cmp.mapping(function(fallback)
            if luasnip.jumpable(-1) then
              luasnip.jump(-1)
            elseif cmp.visible() then
              cmp.select_prev_item()
            else
              fallback()
            end
          end, { 'i', 's', 'v' }),
        },
        formatting = {},
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          { name = 'pandoc_references', max_item_count = 3 },
          { name = 'luasnip' },
          { name = 'treesitter', keyword_length = 3 },
        }, {
          { name = 'path' },
          { name = 'buffer', keyword_length = 3 },
        }),
      }

      cmp.event:on('confirm_done', function(event)
        local source = event.entry and event.entry.source or {}
        if source.name ~= 'nvim_lsp' then
          return
        end
        local item = event.entry and event.entry.completion_item or {}
        local label = item.label
        if type(label) ~= 'string' or not label:match '^%[!' then
          return
        end
        vim.schedule(function()
          local row, col = unpack(vim.api.nvim_win_get_cursor(0))
          local right = vim.api.nvim_buf_get_text(0, row - 1, col, row - 1, col + 1, {})[1]
          if right == ']' then
            vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col + 1, { '' })
            return
          end
          if col > 0 then
            local left = vim.api.nvim_buf_get_text(0, row - 1, col - 1, row - 1, col, {})[1]
            if left == ']' then
              vim.api.nvim_buf_set_text(0, row - 1, col - 1, row - 1, col, { '' })
              vim.api.nvim_win_set_cursor(0, { row, col - 1 })
            end
          end
        end)
      end)
    end,
  },
  -- Treesitter for Markdown/Lua
  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    event = { 'BufReadPre', 'BufNewFile' },
    main = 'nvim-treesitter.configs',
    opts = {
      ensure_installed = {
        'markdown',
        'markdown_inline',
        'r',
        'bash',
      },
      highlight = {
        enable = true,
        additional_vim_regex_highlighting = { 'markdown' },
      },
      indent = { enable = false },
    },
  },

  -- Git tooling
  {
    'lewis6991/gitsigns.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
      signcolumn = true,
      attach_to_untracked = false,
      current_line_blame = false,
    },
  },
  -- {
  --   "OXY2DEV/markview.nvim",
  --   lazy = false,
  -- },
  {
    'folke/snacks.nvim',
    opts = {
      toggle = {
        map = function(mode, lhs, rhs, opts)
          opts = vim.tbl_extend('force', { silent = true, desc = opts and opts.desc or nil }, opts or {})
          vim.keymap.set(mode, lhs, rhs, opts)
        end,
      },
      image = {
        doc = {
          enabled = true,
          inline = false, -- render inline in buffer
          float = true, -- disable floating fallback
          -- conceal the math source when rendered
          conceal = function(lang, type)
            return type == 'math'
          end,
        },
        convert = {
          magick = {
            math = { '-density', '300', '{src}[{page}]' }, -- removed -trim
          },
        },
        math = {
          enabled = true,
          latex = {
            font_size = 'normalsize',
            packages = { 'amsmath', 'amssymb', 'amsfonts', 'mathtools' },
          },
        },
      },
    },
  },
  -- interactive global search and replace
  {
    'MagicDuck/grug-far.nvim',
    opts = {
      headerMaxWidth = 50,
      windowCreationCommand = 'botright vsplit',
    },
    cmd = 'GrugFar',
    keys = {
      {
        '<leader>sr',
        function()
          local grug = require 'grug-far'
          local ext = vim.bo.buftype == '' and vim.fn.expand '%:e'
          grug.open {
            transient = true,
            prefills = {
              filesFilter = ext and ext ~= '' and '*.' .. ext or nil,
            },
          }
        end,
        mode = { 'n', 'v' },
        desc = 'search: open and replace',
      },
      {
        '<leader>sw',
        function()
          local grug = require 'grug-far'
          grug.open {
            transient = true,
            prefills = { search = vim.fn.expand '<cword>' },
          }
        end,
        mode = { 'n', 'v' },
        desc = 'search: open and replace (cursor word)',
      },
    },
  },
  {
    'Bekaboo/dropbar.nvim',
    version = false,
    enabled = true,
    -- event = "LazyFile",
    ---@type dropbar_configs_t
    opts = {
      bar = {
        enable = function(buf, win, _)
          if not vim.api.nvim_buf_is_valid(buf) or not vim.api.nvim_win_is_valid(win) or vim.fn.win_gettype(win) ~= '' or vim.wo[win].winbar ~= '' then
            return false
          end

          local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
          if stat and stat.size > Snacks.config.bigfile.size then
            return false
          end

          return vim.bo[buf].ft == 'markdown'
            or pcall(vim.treesitter.get_parser, buf)
            or not vim.tbl_isempty(vim.lsp.get_clients {
              bufnr = buf,
              method = 'textDocument/documentSymbol',
            })
        end,
        hover = false,
        sources = function(buf, _)
          local sources = require 'dropbar.sources'
          local utils = require 'dropbar.utils'
          if vim.bo[buf].ft == 'markdown' then
            return { sources.markdown }
          end
          return { utils.source.fallback { sources.lsp, sources.treesitter } }
        end,
      },
    },
    config = function()
      vim.keymap.set('n', '<leader>;', '<cmd>lua require("dropbar.api").pick()<cr>', { desc = 'dropbar: pick' })
    end,
  },
  -- added
  { 'mason-org/mason.nvim', opts = { ensure_installed = { 'markdownlint', 'typos' } } },
  {
    'mfussenegger/nvim-lint',
    event = { 'BufReadPost', 'BufNewFile' },
    config = function()
      local lint = require 'lint'
      local warned_missing = false

      lint.linters_by_ft = {
        markdown = { 'markdownlint' },
      }

      lint.linters.markdownlint = vim.tbl_extend('force', lint.linters.markdownlint or {}, {
        condition = function(ctx)
          if vim.fn.executable 'markdownlint' ~= 1 then
            if not warned_missing then
              warned_missing = true
              vim.notify('markdownlint executable not found; skipping markdown linting', vim.log.levels.WARN)
            end
            return false
          end
          return vim.fs.find({ '.markdownlint.jsonc', '.markdownlint.yaml', '.markdownlint.yml' }, { path = ctx.filename, upward = true })[1]
        end,
      })

      vim.api.nvim_create_autocmd({ 'BufWritePost', 'InsertLeave' }, {
        callback = function()
          lint.try_lint()
        end,
      })
    end,
  },
  {
    'neovim/nvim-lspconfig',
    config = function()
      local util = require 'lspconfig.util'

      vim.lsp.config('markdown_oxide', {
        cmd = { 'markdown-oxide' },
        filetypes = { 'markdown' },
        root_dir = util.root_pattern '.git',
        capabilities = {
          workspace = {
            didChangeWatchedFiles = { dynamicRegistration = true },
          },
        },
      })

      vim.lsp.enable 'markdown_oxide'
    end,
  },
  {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown' },
    build = function()
      require('lazy').load { plugins = { 'markdown-preview.nvim' } }
      vim.fn['mkdp#util#install']()
    end,
    init = function()
      vim.g.mkdp_filetypes = { 'markdown' }
    end,
    keys = {
      {
        '<leader>cp',
        ft = 'markdown',
        '<cmd>MarkdownPreviewToggle<cr>',
        desc = 'markdown: preview',
      },
    },
    config = function()
      vim.cmd [[do FileType]]
    end,
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    -- enabled = function() return markdown_render_backend == "render-markdown" and enable_renderer end,
    opts = function()
      ---@type render.md.UserConfig
      return {
        enabled = false,
        completions = {
          blink = { enabled = false },
          coq = { enabled = false },
          lsp = { enabled = true },
          filter = {
            callout = function()
              return true
            end,
            checkbox = function()
              return true
            end,
          },
        },
        render_modes = { 'n', 'c' },
        anti_conceal = { enabled = true },
        max_file_size = Snacks.config.bigfile.size,
        code = {
          sign = false,
          width = 'full',
          right_pad = 1,
        },
        pipe_table = { preset = 'double' },
        latex = { enabled = false },
        win_options = {
          conceallevel = { rendered = 2 },
        },
        callout = {
          --stylua: ignore start
          note      = { raw = '[!note]',      rendered = '󰋽 Note',      highlight = 'RenderMarkdownInfo',    category = 'github'   },
          tip       = { raw = '[!tip]',       rendered = '󰌶 Tip',       highlight = 'RenderMarkdownSuccess', category = 'github'   },
          important = { raw = '[!important]', rendered = '󰅾 Important', highlight = 'RenderMarkdownHint',    category = 'github'   },
          warning   = { raw = '[!warning]',   rendered = '󰀪 Warning',   highlight = 'RenderMarkdownWarn',    category = 'github'   },
          caution   = { raw = '[!caution]',   rendered = '󰳦 Caution',   highlight = 'RenderMarkdownError',   category = 'github'   },
          abstract  = { raw = '[!abstract]',  rendered = '󰨸 Abstract',  highlight = 'RenderMarkdownInfo',    category = 'obsidian' },
          summary   = { raw = '[!summary]',   rendered = '󰨸 Summary',   highlight = 'RenderMarkdownInfo',    category = 'obsidian' },
          tldr      = { raw = '[!tldr]',      rendered = '󰨸 Tldr',      highlight = 'RenderMarkdownInfo',    category = 'obsidian' },
          info      = { raw = '[!info]',      rendered = '󰋽 Info',      highlight = 'RenderMarkdownInfo',    category = 'obsidian' },
          todo      = { raw = '[!todo]',      rendered = '󰗡 Todo',      highlight = 'RenderMarkdownInfo',    category = 'obsidian' },
          hint      = { raw = '[!hint]',      rendered = '󰌶 Hint',      highlight = 'RenderMarkdownSuccess', category = 'obsidian' },
          success   = { raw = '[!success]',   rendered = '󰄬 Success',   highlight = 'RenderMarkdownSuccess', category = 'obsidian' },
          check     = { raw = '[!check]',     rendered = '󰄬 Check',     highlight = 'RenderMarkdownSuccess', category = 'obsidian' },
          done      = { raw = '[!done]',      rendered = '󰄬 Done',      highlight = 'RenderMarkdownSuccess', category = 'obsidian' },
          question  = { raw = '[!question]',  rendered = '󰘥 Question',  highlight = 'RenderMarkdownWarn',    category = 'obsidian' },
          help      = { raw = '[!help]',      rendered = '󰘥 Help',      highlight = 'RenderMarkdownWarn',    category = 'obsidian' },
          faq       = { raw = '[!faq]',       rendered = '󰘥 Faq',       highlight = 'RenderMarkdownWarn',    category = 'obsidian' },
          attention = { raw = '[!attention]', rendered = '󰀪 Attention', highlight = 'RenderMarkdownWarn',    category = 'obsidian' },
          failure   = { raw = '[!failure]',   rendered = '󰅖 Failure',   highlight = 'RenderMarkdownError',   category = 'obsidian' },
          fail      = { raw = '[!fail]',      rendered = '󰅖 Fail',      highlight = 'RenderMarkdownError',   category = 'obsidian' },
          missing   = { raw = '[!missing]',   rendered = '󰅖 Missing',   highlight = 'RenderMarkdownError',   category = 'obsidian' },
          danger    = { raw = '[!danger]',    rendered = '󱐌 Danger',    highlight = 'RenderMarkdownError',   category = 'obsidian' },
          error     = { raw = '[!error]',     rendered = '󱐌 Error',     highlight = 'RenderMarkdownError',   category = 'obsidian' },
          bug       = { raw = '[!bug]',       rendered = '󰨰 Bug',       highlight = 'RenderMarkdownError',   category = 'obsidian' },
          example   = { raw = '[!example]',   rendered = '󰉹 Example',   highlight = 'RenderMarkdownHint' ,   category = 'obsidian' },
          quote     = { raw = '[!quote]',     rendered = '󱆨 Quote',     highlight = 'RenderMarkdownQuote',   category = 'obsidian' },
          cite      = { raw = '[!cite]',      rendered = '󱆨 Cite',      highlight = 'RenderMarkdownQuote',   category = 'obsidian' },
          --stylua: ignore end
        },
      }
    end,
    ft = { 'markdown', 'norg', 'rmd', 'org', 'vimwiki' },
    cmd = 'RenderMarkdown',
    config = function(_, opts)
      require('render-markdown').setup(opts)
      Snacks.toggle({
        name = 'Render Markdown',
        get = function()
          return require('render-markdown.state').enabled
        end,
        set = function(enabled)
          local m = require 'render-markdown'
          if enabled then
            m.enable()
          else
            m.disable()
          end
        end,
      }):map '<leader>um'
    end,
  },
  {
    dir = '/Users/user/repos/public/project.nvim',
    dependencies = { 'nvim-telescope/telescope.nvim' },
    cmd = { 'Project', 'Projects', 'Deadlines', 'MeetingTodos', 'Code', 'Data', 'Todo', 'Meet', 'Task', 'Log', 'LinkCode' },
    config = function()
      local project = require 'project'
      project.setup {
        -- projects_root = vim.fn.expand('~/repos/quartz/content/04-projects'),
        -- current_link = vim.fn.expand('~/repos/quartz/content/current'),
        -- meta_todo = vim.fn.expand('~/path/to/quartz/content/04-projects/todo.md'),
        -- quarto_dir = vim.fn.expand('~/path/to/quartz/content/quarto'),
        -- meta_project_name = 'Meta',
      }
      require 'project.commands' -- create the :Project, :Todo, :Log, … commands
    end,
  },
}
