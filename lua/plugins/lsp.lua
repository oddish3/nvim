return {
  {
  'neovim/nvim-lspconfig',
  event = 'VeryLazy',
  -- enable = false,
  dependencies = {
    { 'williamboman/mason.nvim', cmd = { 'Mason', 'MasonInstall' } },
    { 'williamboman/mason-lspconfig.nvim', cmd = 'Mason' },
    { 'WhoIsSethDaniel/mason-tool-installer.nvim' },
    {
      'folke/lazydev.nvim',
      ft = 'lua', -- only load on lua files
      opts = {
        library = {
          -- See the configuration section for more details
          -- Load luvit types when the `vim.uv` word is found
          { path = 'luvit-meta/library', words = { 'vim%.uv' } },
        },
      },
    },
    { 'Bilal2453/luvit-meta', lazy = true }, -- optional `vim.uv` typings
    { -- optional completion source for require statements and module annotations
      'hrsh7th/nvim-cmp',
      opts = function(_, opts)
        opts.sources = opts.sources or {}
        table.insert(opts.sources, {
          name = 'lazydev',
          group_index = 0, -- set group index to 0 to skip loading LuaLS completions
        })
      end,
    },
  },
  config = function()
    local lspconfig = require('lspconfig')
    local util = require('lspconfig.util')

    -- Load mason on demand
    require('mason').setup({ max_concurrent_installers = 2 })
    
    -- Only setup mason-lspconfig when actually needed
    vim.api.nvim_create_autocmd("FileType", {
      pattern = { "lua", "python", "r", "markdown", "javascript", "typescript", "typst", "rust" },
      callback = function()
        require('mason-lspconfig').setup {
          automatic_installation = true,
        }
      end,
      once = true,
    })
    
    -- Defer mason-tool-installer to when it's actually needed
    vim.api.nvim_create_autocmd("BufReadPost", {
      callback = function()
        vim.defer_fn(function() 
          require('mason-tool-installer').setup {
            ensure_installed = {
              'black',
              'stylua',
              'shfmt',
              'isort',
              'tree-sitter-cli',
              'jupytext',
              'air',
              'prettier',
              'tinymist',
              'markdown_oxide',
            },
          }
        end, 100)
      end,
      once = true,
    })

    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
      callback = function(event)

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        assert(client, 'LSP client not found')

        ---@diagnostic disable-next-line: inject-field
        client.server_capabilities.document_formatting = true

      end,
    })

    local lsp_flags = {
      allow_incremental_sync = true,
      debounce_text_changes = 150,
    }

    vim.lsp.handlers['textDocument/hover'] = vim.lsp.with(vim.lsp.handlers.hover, { border = require('misc.style').border })
    vim.lsp.handlers['textDocument/signatureHelp'] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = require('misc.style').border })

    local capabilities = vim.lsp.protocol.make_client_capabilities()
    capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())
    capabilities.textDocument.completion.completionItem.snippetSupport = true

    require('lspconfig').r_language_server.setup {
      on_attach = function(client, _)
        client.server_capabilities.documentFormattingProvider = false
        client.server_capabilities.documentRangeFormattingProvider = false
      end,
    }

    lspconfig.ts_ls.setup {
      capabilities = capabilities,
      flags = lsp_flags,
      filetypes = { 'js', 'javascript', 'typescript', 'ojs' },
    }

    require('lspconfig')['tinymist'].setup {
      settings = {
        formatterMode = 'typstyle',
        exportPdf = 'onType',
        semanticTokens = 'disable',
      },
    }

    lspconfig.lua_ls.setup {
      capabilities = capabilities,
      flags = lsp_flags,
      settings = {
        Lua = {
          completion = {
            callSnippet = 'Replace',
          },
          runtime = {
            version = 'LuaJIT',
            -- plugin = lua_plugin_paths, -- handled by lazydev
          },
          diagnostics = {
            disable = { 'trailing-space' },
          },
          workspace = {
            -- library = lua_library_files, -- handled by lazydev
            checkThirdParty = false,
          },
          doc = {
            privateName = { '^_' },
          },
          telemetry = {
            enable = false,
          },
        },
      },
    }

    require('lspconfig').air.setup {
      on_attach = function(_, bufnr)
        vim.api.nvim_create_autocmd('BufWritePre', {
          buffer = bufnr,
          callback = function()
            vim.lsp.buf.format()
          end,
        })
      end,
    }

    -- See https://github.com/neovim/neovim/issues/23291
    -- disable lsp watcher.
    -- Too lags on linux for python projects
    -- because pyright and nvim both create too many watchers otherwise
    if capabilities.workspace == nil then
      capabilities.workspace = {}
      capabilities.workspace.didChangeWatchedFiles = {}
    end
    capabilities.workspace.didChangeWatchedFiles.dynamicRegistration = false

    lspconfig.pyright.setup {
      capabilities = capabilities,
      flags = lsp_flags,
      settings = {
        python = {
          analysis = {
            autoSearchPaths = true,
            useLibraryCodeForTypes = true,
            diagnosticMode = 'workspace',
          },
        },
      },
      root_dir = function(fname)
        return util.root_pattern('.git', 'setup.py', 'setup.cfg', 'pyproject.toml', 'requirements.txt')(fname) or util.path.dirname(fname)
      end,
    }

    local spell_words = {}
    for word in io.open(vim.fn.stdpath('config') .. '/spell/en.utf-8.add', 'r'):lines() do
      table.insert(spell_words, word)
    end

    lspconfig.ltex.setup {
      filetypes = { 'markdown' },
      settings = {
        ltex = {
          language = 'en-GB',
          enabled = true,
          dictionary = {
            ['en-GB'] = spell_words,
          },
          disabledRules = {
            ['en-GB'] = {
              'OXFORD_SPELLING_Z_NOT_S', -- Stops suggesting '-ize' over '-ise'
              -- Add any other rule IDs you want to disable here
            },
          },
        },
      },
    }
  end,
}
}
