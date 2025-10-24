return {
  {
    -- 'gaoDean/autolist.nvim',
    dir = '/Users/user/repos/public/autolist.nvim',
    ft = {
      'markdown',
      'text',
      'tex',
      'plaintex',
      'norg',
    },
    config = function()
      require('autolist').setup {
        lists = {
        },
      }

      -- The keybindings in question
      vim.keymap.set('i', '<tab>', '<cmd>AutolistTab<cr>')
      vim.keymap.set('i', '<s-tab>', '<cmd>AutolistShiftTab<cr>')
      vim.keymap.set('i', '<CR>', '<CR><cmd>AutolistNewBullet<cr>') -- This is the crucial one

      -- Other autolist mappings (keep or remove based on your testing needs)
      vim.keymap.set('n', 'o', 'o<cmd>AutolistNewBullet<cr>')
      vim.keymap.set('n', 'O', 'O<cmd>AutolistNewBulletBefore<cr>')
      -- vim.keymap.set('n', '<CR>', '<cmd>AutolistToggleCheckbox<cr><CR>') -- Normal mode CR might conflict with R.nvim send line, be careful
      vim.keymap.set('n', '>>', '>><cmd>AutolistRecalculate<cr>')
      vim.keymap.set('n', '<<', '<<<cmd>AutolistRecalculate<cr>')
      vim.keymap.set('n', 'dd', 'dd<cmd>AutolistRecalculate<cr>')
      vim.keymap.set('v', 'd', 'd<cmd>AutolistRecalculate<cr>')
      vim.keymap.set('n', '<leader>cn', require('autolist').cycle_next_dr, { expr = true })
      vim.keymap.set('n', '<leader>cp', require('autolist').cycle_prev_dr, { expr = true })
    end,
  },
  { -- completion
    'hrsh7th/nvim-cmp',
    event = "InsertEnter", -- Only load when entering insert mode
    lazy = true,
    dependencies = {
      {
        -- "aarnphm/luasnip-latex-snippets.nvim",
        dir = '/Users/user/repos/public/luasnip-latex-snippets.nvim',
        lazy = true,
        ft = { 'markdown', 'tex', 'latex' },
        config = function()
          require('luasnip.loaders.from_lua').load { paths = '~/.config/nvim/LuaSnip/' }
          require('luasnip-latex-snippets').setup { use_treesitter = true }
          require('luasnip').config.setup { enable_autosnippets = true }
        end,
        -- event = "BufEnter",
      },
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-nvim-lsp-signature-help',
      -- 'uga-rosa/cmp-dictionary',
      -- { 'hrsh7th/cmp-buffer', event = "BufReadPost" },
      'hrsh7th/cmp-path',
      'saadparwaiz1/cmp_luasnip',
      dir = '/Users/user/repos/public/cmp-zotcite',
      'ray-x/cmp-treesitter',
      'jmbuhr/cmp-pandoc-references',
      'L3MON4D3/LuaSnip',
      'oddish3/friendly-snippets', -- n / note
      'onsails/lspkind-nvim',
      'R-nvim/cmp-r',
    },
    config = function()
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      local function math_filter(entry, ctx)
        return require('luasnip-latex-snippets').filter_completion(entry, ctx)
      end
      local lspkind = require 'lspkind'
      local ls = require 'luasnip'

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },
        mapping = {
          ['<C-f>'] = cmp.mapping.scroll_docs(-4),
          ['<C-d>'] = cmp.mapping.scroll_docs(4),
          ['<C-n>'] = cmp.mapping.select_next_item { behavior = 'select' },
          ['<C-p>'] = cmp.mapping.select_prev_item { behavior = 'select' },
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm { select = true }, -- Accept currently selected item.
          -- Tab for snippet expansion ONLY
          ['<Tab>'] = cmp.mapping(function(fallback)
            if luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { 'i', 's' }),
          ['<C-Space>'] = cmp.mapping.complete(),
        },
        autocomplete = false,

        ---@diagnostic disable-next-line: missing-fields
        formatting = {
          format = lspkind.cmp_format {
            mode = 'symbol',
            menu = {
              dictionary = '[dictionary]',
              nvim_lsp = '[LSP]',
              nvim_lsp_signature_help = '[sig]',
              luasnip = '[snip]',
              buffer = '[buf]',
              path = '[path]',
              spell = '[spell]',
              pandoc_references = '[ref]',
              tags = '[tag]',
              treesitter = '[TS]',
              calc = '[calc]',
              latex_symbols = '[tex]',
              cmp_r = '[R]',
              emoji = '[emoji]',
            },
          },
        },
        -- autocomplete = false, -- Move to top level for clarity
        sources = {
          { name = 'path', keyword_length = 3 },
          { name = 'nvim_lsp_signature_help', keyword_length = 3 },
          { name = 'nvim_lsp' , keyword_length = 3 },
          { name = 'cmp_r' },
          { name = 'luasnip', keyword_length = 3},
          { name = 'pandoc_references' },
          { name = 'spell', keyword_length = 5 },
          { name = 'treesitter', keyword_length = 5, max_item_count = 3 },
          { name = 'cmp_zotcite' },
        },
        view = {
          entries = 'native',
        },
      }
      require('cmp_r').setup {}
      -- require('cmp_dictionary').setup {
      --   paths = { '/Users/user/.config/nvim/spell/en.utf-8.add' },
      --   -- exact_length = 2, -- Remove this if you want words of at least 2 characters
      -- }
      ls.config.setup {
        enable_autosnippets = true,
      }
    end,
  },
}
