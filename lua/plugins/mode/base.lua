local fn = vim.fn
local function normalize(path)
	return fn.fnamemodify(fn.expand(path), ":p"):gsub("/+$", "")
end

local vault_root = normalize("~/repos/quartz/content")

local base = {
	{
		"ywpkwon/yank-path.nvim",
		config = function()
			require("yank-path").setup({
				prompt = "Yank which path?",
				default_mapping = false,
				use_oil = true, -- enable built-in Oil.nvim integration
			})
		end,
	},
	{
		dir = "/Users/user/repos/public/picker-zotero.nvim",
		dependencies = {
			"folke/snacks.nvim",
			"kkharji/sqlite.lua",
		},
	},
	{
		"oddish3/do-stata.nvim",
		ft = { "stata" }, -- only load for Stata files
		opts = {
			stata_ver = "StataMP",
		},
	},
	{
		"lewis6991/gitsigns.nvim",
		-- event = "LazyFile",
		keys = {
			{
				"]h",
				function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						require("gitsigns.actions").nav_hunk("next")
					end
				end,
				desc = "git: next hunk",
			},
			{
				"[h",
				function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						require("gitsigns.actions").nav_hunk("prev")
					end
				end,
				desc = "git: prev hunk",
			},
			{
				"<leader>hb",
				function()
					require("gitsigns.actions").blame_line({ full = true })
				end,
				desc = "git: blame line",
			},
			{
				"[H",
				function()
					require("gitsigns.actions").nav_hunk("first")
				end,
				desc = "git: first hunk",
			},
			{
				"[H",
				function()
					require("gitsigns.actions").nav_hunk("last")
				end,
				desc = "git: last hunk",
			},
			{
				"<leader>hp",
				function()
					require("gitsigns.actions").preview_hunk_inline()
				end,
				desc = "git: preview hunk inline",
			},
			{
				"<leader>hP",
				function()
					require("gitsigns.actions").preview_hunk()
				end,
				desc = "git: preview hunk",
			},
			{ "<leader>hR", ":Gitsigns reset_buffer<CR>", desc = "git: reset buffer" },
			{ "<leader>hS", ":Gitsigns stage_buffer<CR>", desc = "git: stage buffer" },
			{ "<leader>hs", ":Gitsigns stage_hunk<CR>", mode = { "n", "v" }, desc = "git: stage hunk" },
			{ "<leader>hr", ":Gitsigns reset_hunk<CR>", mode = { "n", "v" }, desc = "git: reset hunk" },
			{ "<leader>hh", ":Gitsigns setqflist<CR>", mode = { "n", "v" }, desc = "git: set qflist" },
			{ "ih", ":<C-U>Gitsigns select_hunk<CR>", mode = { "o", "x" }, desc = "git: select hunk" },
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
		"HakonHarnes/img-clip.nvim",
		event = "VeryLazy",
		opts = {
			default = {
				dir_path = "/Users/user/repos/quartz/content/assets",
				relative_to_current_file = false,
				relative_template_path = true, -- This generates relative links
				file_name = "%Y-%m-%d-%H-%M-%S",
			},
		},
		keys = {
			{ "<leader>ip", "<cmd>PasteImage<cr>", desc = "Paste image from system clipboard" },
		},
	},
	{
		"rebelot/kanagawa.nvim",
		priority = 1000,
		lazy = false,
		config = function()
			require("kanagawa").setup({
				colors = {
					theme = {
						all = {
							ui = {
								bg_gutter = "none",
							},
						},
					},
				},
			})
			vim.cmd.colorscheme("kanagawa")
			vim.api.nvim_set_hl(0, "TermCursor", { fg = "#A6E3A1", bg = "#A6E3A1" })
		end,
	},
	{ "nvim-tree/nvim-web-devicons", lazy = true },
	{
		"goolord/alpha-nvim",
		lazy = true,
		cmd = "Alpha",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local alpha = require("alpha")
			local dashboard = require("alpha.themes.dashboard")
			local pick = function()
				return require("snacks").picker
			end

			dashboard.section.buttons.val = {
				dashboard.button("e", "  > New file", ":ene <BAR> startinsert <CR>"),
				dashboard.button("f", "󰈞  > Find files", function()
					pick().files()
				end),
				dashboard.button("r", "  > Recent", function()
					pick().recent()
				end),
				dashboard.button("s", "  > Settings", ":e $MYVIMRC<CR>"),
				dashboard.button("q", "󰅚  > Quit NVIM", ":qa<CR>"),
			}

			alpha.setup(dashboard.opts)
		end,
	},
	-- Core writing helpers
	{
		"obsidian-nvim/obsidian.nvim",
		version = "*",
		-- enabled = false,
		-- lazy = true,
		-- cmd = { "Obsidian" },
		-- event = {
		-- 	"BufReadPre *.md",
		-- 	"BufNewFile *.md",
		-- 	"BufReadPre *.qmd",
		-- 	"BufNewFile *.qmd",
		-- },
		opts = {
			legacy_commands = false,
			notes_subdir = "concept-bank",
			new_notes_location = "notes_subdir",
			workspaces = {
				{
					name = "vault",
					path = "/Users/user/repos/quartz/content",
				},
			},
			note_id_func = function(title)
				if title ~= nil and title ~= "" then
					-- Lowercase, replace spaces with dashes
					return title:gsub("%s+", "-"):gsub("[^%w%-]", ""):lower()
				else
					-- Fallback if no title is provided
					return tostring(os.date("%Y-%m-%d"))
				end
			end,

			frontmatter = {
				enabled = false,
			},

			daily_notes = {
				folder = "04-projects/0-daily",
			},

			backlinks = {
				parse_headers = true,
			},

			completion = {
				-- nvim_cmp = true,
				min_chars = 1,
				match_case = false,
				create_new = true,
			},

			preferred_link_style = "wiki",

			ui = {
				enable = false,
			},
			footer = {
				enabled = false,
			},
			checkbox = {
				order = { " ", "x" },
			},
		},
	},
	{
		"oddish3/autolist.nvim",
		-- enabled = false,
		ft = { "markdown", "text", "tex", "plaintex", "norg" },
		config = function()
			require("autolist").setup({})

			vim.api.nvim_create_autocmd("FileType", {
				pattern = { "markdown", "text", "tex", "plaintex", "norg" },
				callback = function(event)
					local map = function(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
					end
					-- map('i', '<Tab>', '<cmd>AutolistTab<cr>', 'Autolist indent forward')
					map("i", "<S-Tab>", "<cmd>AutolistShiftTab<cr>", "Autolist indent backward")
					map("i", "<CR>", "<CR><cmd>AutolistNewBullet<cr>", "Autolist new bullet")
					map("n", "o", "o<cmd>AutolistNewBullet<cr>", "Autolist new bullet below")
					map("n", "O", "O<cmd>AutolistNewBulletBefore<cr>", "Autolist new bullet above")
					map("n", "dd", "dd<cmd>AutolistRecalculate<cr>", "Autolist recalc after delete")
					map("v", "d", "d<cmd>AutolistRecalculate<cr>", "Autolist recalc visual delete")
				end,
			})
		end,
	},
	{
		"folke/which-key.nvim",
		event = "VeryLazy", -- you had "LazyFile", usually "VeryLazy" is standard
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
				border = "rounded", -- or "single", your choice
			},
			spec = {
				{ "<BS>", desc = "treesitter: decrement selection", mode = "x" },
				{ "<C-Space>", desc = "treesitter: increment selection", mode = { "x", "n" } },
				{
					mode = { "n", "v" },
					-- { '<leader>a', group = 'avante', icon = { icon = ' ', color = 'cyan' } },
					-- { '<leader><tab>', group = 'tabs' },
					{ "<leader>c", group = "code" },
					{ "<leader>f", group = "file/find" },
					{ "<leader>g", group = "git" },
					{ "<leader>h", group = "hunks" },
					{ "<leader>q", group = "quit/session" },
					{ "<leader>s", group = "search" },
					{ "<leader>u", group = "ui", icon = { icon = "󰙵 ", color = "cyan" } },
					-- { "<leader>x", group = "diagnostics/quickfix", icon = { icon = "󱖫 ", color = "green" } },
					{ "[", group = "prev" },
					{ "]", group = "next" },
					{ "g", group = "goto" },
					{ "gs", group = "surround" },
					{ "z", group = "fold" },
					{
						"<leader>b",
						group = "buffer",
						expand = function()
							return require("which-key.extras").expand.buf()
						end,
					},
					{
						"<leader>w",
						group = "windows",
						proxy = "<C-W>",
						expand = function()
							return require("which-key.extras").expand.win()
						end,
					},
					{ "gx", desc = "util: open with system app" },
				},
			},
			disable = { ft = { "minifiles" } },
		},
		keys = {
			{
				"<leader>u",
				group = "ui",
				icon = { icon = "󰙵 ", color = "cyan" },
			},
			{
				"<leader>?",
				function()
					require("which-key").show({ global = false })
				end,
				desc = "which-key: buffer keymaps",
			},
			-- {
			-- 	"<C-W><Space>",
			-- 	function()
			-- 		require("which-key").show({ keys = "<C-W>", loop = true })
			-- 	end,
			-- 	desc = "which-key: window hydra mode",
			-- },
		},
	},
	{
		"stevearc/oil.nvim",
		cmd = "Oil",
		keys = {
			{ "-", "<cmd>Oil<cr>", desc = "Open Oil file explorer" },
		},
		opts = {
			default_file_explorer = true,
			delete_to_trash = true,
			view_options = {
				show_hidden = true,
			},
		},
	},
	{
		"akinsho/toggleterm.nvim",
		keys = { [[<c-\>]] },
		cmd = { "ToggleTerm", "TermExec" },
		opts = {
			open_mapping = [[<c-\>]],
			direction = "float",
		},
	},
	{
		"ggandor/leap.nvim",
		config = function()
			vim.keymap.set({ "n", "x", "o" }, "s", "<Plug>(leap-forward)")
			vim.keymap.set({ "n", "x", "o" }, "S", "<Plug>(leap-backward)")
			vim.keymap.set("n", "gs", "<Plug>(leap-from-window)")

			local leap = require("leap")
			leap.opts.preview = function(ch0, ch1, ch2)
				return not (ch1:match("%s") or (ch0:match("%a") and ch1:match("%a") and ch2:match("%a")))
			end

			leap.opts.equivalence_classes = {
				" \t\r\n",
				"([{",
				")]}",
				"'\"`",
			}

			require("leap.user").set_repeat_keys("<enter>", "<backspace>")
		end,
	},
	{ "wellle/targets.vim", event = "VeryLazy" },
	{
		"numToStr/Comment.nvim",
		event = "VeryLazy",
		opts = {},
	},
	-- Snippets & completion
	{
		"L3MON4D3/LuaSnip",
		event = "InsertEnter",
		-- enabled = false,
		dependencies = {
			{
				dir = "/Users/user/repos/public/luasnip-latex-snippets.nvim",
				-- 'oddish3/luasnip-latex-snippets.nvim',
				ft = { "markdown", "tex", "latex" },
				cond = function()
					return vim.fn.isdirectory("/Users/user/repos/public/luasnip-latex-snippets.nvim") == 1
				end,
				config = function()
					local ok, latex_snippets = pcall(require, "luasnip-latex-snippets")
					if not ok then
						vim.notify(
							"luasnip-latex-snippets not available; skipping LaTeX snippet setup",
							vim.log.levels.DEBUG
						)
					else
						latex_snippets.setup({
							use_treesitter = true,
							block_markdown_text_snippets_in_math = true,
							disable_math_snippets_in_text_commands = true,
						})
					end
					require("luasnip").config.setup({ enable_autosnippets = true })
					require("luasnip.loaders.from_lua").load({ paths = "~/.config/nvim/LuaSnip/" })
				end,
			},
			-- { 'rafamadriz/friendly-snippets', event = 'InsertEnter' },
		},
		config = function()
			local ls = require("luasnip")
			ls.config.set_config({
				history = true,
				updateevents = "TextChanged,TextChangedI",
				enable_autosnippets = true,
				store_selection_keys = "<C-s>",
			})

			-- require('luasnip.loaders.from_vscode').lazy_load()

			-- vim.keymap.set({ 'i', 's' }, '<C-l>', function()
			--   if ls.expand_or_locally_jumpable() then
			--     ls.expand_or_jump()
			--   end
			-- end, { silent = true, desc = 'Expand or jump snippet' })

			vim.keymap.set({ "i", "s" }, "<C-h>", function()
				if ls.jumpable(-1) then
					ls.jump(-1)
				end
			end, { silent = true, desc = "Jump to previous snippet" })

			vim.keymap.set({ "i", "s" }, "<C-j>", function()
				if ls.choice_active() then
					ls.change_choice(1)
				end
			end, { silent = true, desc = "Cycle snippet choice" })
		end,
	},
	{
		"saghen/blink.cmp",
		enabled = function()
			local cmp_utils = require("utils.cmp")
			return cmp_utils.is_cmp_enabled()
		end,
		version = "1.*",
		event = "InsertEnter",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"onsails/lspkind.nvim",
			{
				"saghen/blink.compat",
				opts = {},
				dependencies = {
					{ dir = "/Users/user/repos/public/cmp-pandoc-references" },
					"ray-x/cmp-treesitter",
				},
			},
		},
		config = function()
			local blink = require("blink.cmp")
			local cmp_utils = require("utils.cmp")
			local lspkind = require("lspkind")

			-- Load your custom utils and the snippet filter
			local utils = require("utils.luasnip-latex")
			local has_latex_filter, latex_filter = pcall(require, "luasnip-latex-snippets.filter")
			if not has_latex_filter then
				latex_filter = nil
			end

			local compat_specs = {
				{
					id = "pandoc_references",
					module = "cmp-pandoc-references",
					provider = { max_items = 5 },
				},
			}

			local default_sources = { "snippets", "path", "buffer" }
			local provider_overrides = {
				snippets = {
					module = "blink.cmp.sources.snippets",
					opts = { use_show_condition = true, show_autosnippets = false },
					score_offset = 4,
				},
			}

			for _, spec in ipairs(compat_specs) do
				if pcall(require, spec.module) then
					table.insert(default_sources, 1, spec.id)
					provider_overrides[spec.id] = vim.tbl_deep_extend("force", {
						name = spec.id,
						module = "blink.compat.source",
					}, spec.provider or {})
				end
			end

			if provider_overrides["pandoc_references"] then
				provider_overrides["pandoc_references"] =
					vim.tbl_deep_extend("force", provider_overrides["pandoc_references"], {
						score_offset = 1000,
						opts = { trigger_characters = { "@" } },
					})
			end

			blink.setup({
				enabled = function()
					if not cmp_utils.is_cmp_enabled() then
						return false
					end
					return true
				end,
				snippets = { preset = "luasnip" },

				keymap = {
					preset = "none",

					-- Insert preset default mappings:
					["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
					["<C-e>"] = { "cancel" },
					["<C-b>"] = { "scroll_documentation_up" },
					["<C-f>"] = { "scroll_documentation_down" },
					["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
					["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
					["<CR>"] = { "accept", "fallback" },
					["<Up>"] = { "select_prev", "fallback" },
					["<Down>"] = { "select_next", "fallback" },
					["<C-p>"] = { "select_prev", "fallback" },
					["<C-n>"] = { "select_next", "fallback" },
				},
				completion = {
					list = { selection = { preselect = true } },
					accept = { auto_brackets = { enabled = true } },
					menu = {
						draw = {
							columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind" } },
						},
					},
					documentation = {
						auto_show = true,
						auto_show_delay_ms = 150,
						window = { border = "rounded" },
					},
				},
				appearance = {
					kind_icons = lspkind.symbol_map,
					-- use_nvim_cmp_as_default = true,
				},
				sources = {
					default = default_sources,
					providers = provider_overrides,

					per_filetype = {
						markdown = { "pandoc_references", "lsp", "snippets", "path", "buffer" },
					},

					transform_items = function(ctx, items)
						local ok_math, in_mathzone = pcall(utils.in_mathzone)
						if not ok_math then
							in_mathzone = false
						end
						if in_mathzone and (vim.bo.filetype == "markdown" or vim.bo.filetype == "tex") then
							local ok, parser = pcall(vim.treesitter.get_parser)
							if ok and parser then
								pcall(function()
									parser:parse()
								end)
							end
						end

						-- 1. Prepare context for Pandoc filtering
						local col = ctx.cursor[2]
						local line = ctx.cursor[1] - 1
						local line_text = vim.api.nvim_buf_get_lines(0, line, line + 1, false)[1] or ""
						local text_before = string.sub(line_text, 1, col)
						local citation_query = text_before:match("(@[%w%-_:]*)$")

						return vim.tbl_filter(function(item)
							-- =============================================
							-- LOGIC 1: MATH ZONES (Strict Snippets Only)
							-- =============================================
							if in_mathzone then
								-- Rule A: If it's not a snippet, remove it immediately
								if item.source_id ~= "snippets" then
									return false
								end

								-- Rule B: If it IS a snippet, check if it's a registered math snippet
								if latex_filter and latex_filter.is_registered_math_trigger then
									return latex_filter.is_registered_math_trigger(item.label)
								end

								return true
							end

							-- =============================================
							-- LOGIC 2: PANDOC CITATIONS (Strict Matching)
							-- =============================================
							if item.source_id == "pandoc_references" then
								if not citation_query then
									return false
								end

								local label = item.label:lower()
								local query = citation_query:lower()
								if vim.startswith(label, query) or vim.startswith("@" .. label, query) then
									return true
								else
									return false
								end
							end

							return true
						end, items)
					end,
				},
			})
		end,
	},
	-- Treesitter for Markdown/Lua
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		event = { "BufReadPre", "BufNewFile" },
		main = "nvim-treesitter.configs",
		opts = {
			ensure_installed = {
				"markdown",
				"markdown_inline",
				"r",
				"bash",
			},
			highlight = {
				enable = true,
				additional_vim_regex_highlighting = false,
			},
			indent = { enable = false },
		},
	},
	{
		"folke/snacks.nvim",
		opts = {
			toggle = {
				map = function(mode, lhs, rhs, opts)
					opts = vim.tbl_extend("force", { silent = true, desc = opts and opts.desc or nil }, opts or {})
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
						return type == "math"
					end,
				},
				convert = {
					magick = {
						math = { "-density", "300", "{src}[{page}]" }, -- removed -trim
					},
				},
				math = {
					enabled = true,
					latex = {
						font_size = "normalsize",
						packages = { "amsmath", "amssymb", "amsfonts", "mathtools" },
					},
				},
			},
			picker = {
				enabled = true,
				sources = {
					snippets = {
						supports_live = false,
						preview = "preview",
						format = function(item, picker)
							local name = require("snacks").picker.util.align(item.name, picker.align_1 + 5)
							return {
								{ name, item.ft == "" and "Conceal" or "DiagnosticWarn" },
								{ item.description },
							}
						end,
						finder = function(_, ctx)
							local luasnip = require("luasnip")
							local snippets = {}

							-- Get all snippets safely
							local all_snips = luasnip.get_snippets("all")
							if all_snips then
								for _, snip in ipairs(all_snips) do
									snip.ft = ""
									table.insert(snippets, snip)
								end
							end

							-- Get filetype-specific snippets
							local ft_snips = luasnip.get_snippets(vim.bo.ft)
							if ft_snips then
								for _, snip in ipairs(ft_snips) do
									snip.ft = vim.bo.ft
									table.insert(snippets, snip)
								end
							end

							-- Calculate alignment
							local align_1 = 0
							for _, snip in pairs(snippets) do
								align_1 = math.max(align_1, #snip.name)
							end
							ctx.picker.align_1 = align_1

							-- Build items
							local items = {}
							for _, snip in pairs(snippets) do
								local docstring = snip:get_docstring()
								if type(docstring) == "table" then
									docstring = table.concat(docstring)
								end
								local name = snip.name
								local description = table.concat(snip.description)
								description = name == description and "" or description
								table.insert(items, {
									text = name .. " " .. description, -- search string
									name = name,
									description = description,
									trigger = snip.trigger,
									ft = snip.ft,
									preview = {
										ft = snip.ft,
										text = docstring,
									},
								})
							end
							return items
						end,
						confirm = function(picker, item)
							picker:close()
							local expand = {}
							require("luasnip").available(function(snippet)
								if snippet.trigger == item.trigger then
									table.insert(expand, snippet)
								end
								return snippet
							end)
							if #expand > 0 then
								vim.cmd(":startinsert!")
								vim.defer_fn(function()
									require("luasnip").snip_expand(expand[1])
								end, 50)
							else
								require("snacks").notify.warn("No snippet to expand")
							end
						end,
					},
				},
			},
		},
	},
	-- interactive global search and replace
	{
		"MagicDuck/grug-far.nvim",
		opts = {
			headerMaxWidth = 50,
			windowCreationCommand = "botright vsplit",
		},
		cmd = "GrugFar",
		keys = {
			{
				"<leader>sr",
				function()
					local grug = require("grug-far")
					local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
					grug.open({
						transient = true,
						prefills = {
							filesFilter = ext and ext ~= "" and "*." .. ext or nil,
						},
					})
				end,
				mode = { "n", "v" },
				desc = "search: open and replace",
			},
			{
				"<leader>sw",
				function()
					local grug = require("grug-far")
					grug.open({
						transient = true,
						prefills = { search = vim.fn.expand("<cword>") },
					})
				end,
				mode = { "n", "v" },
				desc = "search: open and replace (cursor word)",
			},
		},
	},
	{
		"Bekaboo/dropbar.nvim",
		version = false,
		enabled = true,
		-- event = "LazyFile",
		---@type dropbar_configs_t
		opts = {
			bar = {
				enable = function(buf, win, _)
					if
						not vim.api.nvim_buf_is_valid(buf)
						or not vim.api.nvim_win_is_valid(win)
						or vim.fn.win_gettype(win) ~= ""
						or vim.wo[win].winbar ~= ""
					then
						return false
					end

					local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
					if stat and stat.size > Snacks.config.bigfile.size then
						return false
					end

					return vim.bo[buf].ft == "markdown"
						or pcall(vim.treesitter.get_parser, buf)
						or not vim.tbl_isempty(vim.lsp.get_clients({
							bufnr = buf,
							method = "textDocument/documentSymbol",
						}))
				end,
				hover = false,
				sources = function(buf, _)
					local sources = require("dropbar.sources")
					local utils = require("dropbar.utils")
					if vim.bo[buf].ft == "markdown" then
						return { sources.markdown }
					end
					return { utils.source.fallback({ sources.lsp, sources.treesitter }) }
				end,
			},
		},
		config = function()
			vim.keymap.set("n", "<leader>;", '<cmd>lua require("dropbar.api").pick()<cr>', { desc = "dropbar: pick" })
		end,
	},
	{
		dir = "/Users/user/repos/public/project.nvim",
		lazy = false,
		cmd = {
			"Project",
			"Projects",
			"Deadlines",
			"MeetingTodos",
			"Code",
			"Data",
			"Todo",
			"Meet",
			"Task",
			"Log",
			"LinkCode",
		},
		config = function()
			local project = require("project")
			project.setup({
				projects_root = vault_root .. "/04-projects",
				current_link = vault_root .. "/current",
				quarto_dir = vault_root .. "/quarto",
				daily = {
					daily_dir = vault_root .. "/04-projects/0-daily",
					template = vault_root .. "/templates/daily-note.md",
					state_file = vault_root .. "/04-projects/0-daily/.project-daily-state",
					skip_weekends = true,
					calendar_on_start = true,
				},
			})
			require("project.commands") -- create the :Project, :Todo, :Log, … commands
		end,
	},
	{
		-- For a local copy
		dir = "/Users/user/repos/public/transclude.nvim",
		enabled = false,

		-- Load for markdown files
		ft = "markdown",

		-- Configuration goes in the config function
		config = function()
			require("transclude").setup({
				notes_dir = "/Users/user/repos/quartz/content",
				highlight_group = "Folded",
			})
		end,
	},
	{
		"tpope/vim-abolish",
		event = "VeryLazy",
		config = function()
			-- Abolish handles casing (lower, Title, UPPER) automatically
			vim.cmd([[
  " --- 1. HEALTH ECONOMICS (Forced Uppercase) ---
  " We use iabbrev here so that nhs, Nhs, and NHS all become NHS.
  iabbrev nhs NHS
  iabbrev nhss NHS
  iabbrev qaly QALY
  iabbrev qalys QALYs
  iabbrev qualy QALY
  iabbrev qualys QALYs
  iabbrev qlay QALY
  iabbrev icer ICER
  iabbrev icers ICERs
  iabbrev hta HTA
  iabbrev nice NICE
  iabbrev rct RCT
  iabbrev rcts RCTs
  iabbrev hrqol HRQoL
  iabbrev qol QoL

  " --- 2. TYPOS & CONTRACTIONS (Case-Sensitive) ---
  " Use Abolish here so 'wont' -> 'won't' and 'Wont' -> 'Won't'
  Abolish teh the
  Abolish {wa,we}rent{,nt} {wa,we}ren't
  Abolish {wo,ca,is,do,does,did,has,have,had,ai}nt {wo,ca,is,do,does,did,has,have,had,ai}n't
  Abolish {shoul,coul,woul}dnt {shoul,coul,woul}dn't
  Abolish {i,they,you,we}ve {i,they,you,we}'ve
  Abolish {theyr,your,that,ther,who,what,wher,how,he,she}s {theyr,your,that,ther,who,what,wher,how,he,she}'s
  Abolish {i,you,he,she,they,it,who}ll {i,you,he,she,they,it,who}'ll
  Abolish {you,she,he,they,we,i,it}d {you,she,he,they,we,i,it}'d
  Abolish {shoul,coul,woul,might,must}ve {shoul,coul,woul,might,must}'ve
]])
		end,
	},
	{ "nvim-mini/mini.bracketed", version = "*" },
}

return base
