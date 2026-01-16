local mode = require("config.mode")

return {
	{
		"iamcco/markdown-preview.nvim",
		cond = function()
			return not mode.is_vscode()
		end,
		ft = { "markdown" },
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = function()
			require("lazy").load({ plugins = { "markdown-preview.nvim" } })
			vim.fn["mkdp#util#install"]()
		end,
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
		end,
		keys = {
			{
				"<leader>mp",
				ft = "markdown",
				"<cmd>MarkdownPreviewToggle<cr>",
				desc = "markdown: preview",
			},
		},
		config = function()
			vim.cmd([[do FileType]])
		end,
	},
	{
		"MeanderingProgrammer/render-markdown.nvim",
		cond = function()
			return not mode.is_vscode()
		end,
		lazy = true,
		-- enabled = false,
		-- enabled = function() return markdown_render_backend == "render-markdown" and enable_renderer end,
		opts = function()
			---@type render.md.UserConfig
			return {
				-- enabled = false,
				completions = {
					blink = { enabled = false },
					coq = { enabled = false },
					-- lsp = { enabled = true },
					filter = {
						callout = function()
							return true
						end,
						checkbox = function()
							return true
						end,
					},
				},
				render_modes = { "n", "c" },
				anti_conceal = { enabled = true },
				max_file_size = Snacks.config.bigfile.size,
				code = {
					sign = false,
					width = "full",
					right_pad = 1,
				},
				pipe_table = { preset = "double" },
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
		ft = { "markdown", "norg", "rmd", "org", "vimwiki" },
		cmd = "RenderMarkdown",
		config = function(_, opts)
			require("render-markdown").setup(opts)
			Snacks.toggle({
				name = "Render Markdown",
				get = function()
					return require("render-markdown.state").enabled
				end,
				set = function(enabled)
					local m = require("render-markdown")
					if enabled then
						m.enable()
					else
						m.disable()
					end
				end,
			}):map("<leader>um")
		end,
	},
	-- ~/.config/nvim/lua/plugins/format.lua

	{
		"stevearc/conform.nvim",
		cond = function()
			return not mode.is_vscode()
		end,
		ft = { "markdown" },
		opts = {
			format_on_save = function(bufnr)
				-- only format markdown on save
				local ft = vim.bo[bufnr].filetype
				if ft == "markdown" then
					return { timeout_ms = 2000, lsp_fallback = true }
				end
			end,
			formatters_by_ft = {
				markdown = { "prettier" },
			},
		},
	},
	{
		"stevearc/conform.nvim",
		cond = function()
			return not mode.is_vscode()
		end,
		ft = { "markdown" },
		keys = {
			{
				"<leader>cf",
				function()
					require("conform").format({ async = true })
				end,
				desc = "Format buffer",
			},
		},
	},
}
