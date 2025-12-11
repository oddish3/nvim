local map = vim.keymap.set
local opts = { noremap = true, silent = true }

map("n", "<leader>ew", "<cmd>write<cr>", vim.tbl_extend("force", opts, { desc = "Save current buffer" }))
map("n", "<leader>eq", "<cmd>wqa!<cr>", vim.tbl_extend("force", opts, { desc = "editor: write quit all" }))

-- stop ctrl n trigger completion from dictionary/wordlist
-- vim.keymap.set("i", "<C-n>", "<Nop>", { noremap = true })

local wk = require("which-key")
local pick = function()
	return require("snacks").picker
end

wk.add({
	{ "<esc>", "<cmd>noh<cr>", desc = "remove search highlight" },
  { "<leader>e", group = "editor" },
	{ "<leader>f", group = "[f]ind (picker)" },
	-- we have autocomplete for citations but note picker is nice
	{
		"<leader>fz",
		function()
			require("zotero").picker()
		end,
		desc = "[z]otero",
	},
	{
		"<leader>fZ",
		function()
			require("zotero").note_picker()
		end,
		desc = "[Z]otero note",
	},
	{
		"<leader>f<space>",
		function()
			pick().buffers()
		end,
		desc = "[ ] buffers",
	},
	{
		"<leader>ff",
		function()
			pick().files()
		end,
		desc = "[f]iles",
	},
	{
		"<leader>fg",
		function()
			pick().grep()
		end,
		desc = "[g]rep",
	},
	{
		"<leader>fr",
		function()
			pick().recent()
		end,
		desc = "[r]ecents",
	},
	{
		"<leader>fk",
		function()
			pick().keymaps()
		end,
		desc = "[k]eymaps",
	},
	-- Luasnip snippets picker (using custom source)
	{
		"<leader>fl",
		function()
			pick().pick("snippets")
		end,
		desc = "[l]uasnip",
	},

	-- PROJECTS module
	{ "<leader>p", group = "Projects" },
	{
		"<leader>pf",
		function()
			pick().files({
				cwd = "/Users/user/repos/quartz/content/current/",
			})
		end,
		desc = "[f]iles",
	},
	{ "<leader>pp", ":Project<cr>", desc = "[P]roject list / switch" },
	{ "<leader>pd", ":Deadlines<cr>", desc = "View [D]eadlines" },
	{ "<leader>pm", ":Meet<cr>", desc = "Add [m]eeting note" },
	{
		"<leader>pM",
		function()
			Snacks.picker.files({
				cwd = "/Users/user/repos/quartz/content/current/meeting/",
				matcher = { sort_empty = true },
				sort = { fields = { "file:desc" } },
			})
		end,
		desc = "pick [M]eeting note",
	},
	{ "<leader>pt", ":Todo<cr>", desc = "Open [T]odo list" },
	{ "<leader>pT", ":Task<cr>", desc = "Add new [T]ask" },
	{ "<leader>pn", ":MeetingTodos<cr>", desc = "Appe[n]d meeting todos" },
	{ "<leader>pc", ":Code<cr>", desc = "Open code_repo in [c]ode" },
	{ "<leader>po", ":Data<cr>", desc = "Open [O]ther (secondary dir)" },
	{ "<leader>pz", ":Log<cr>", desc = "Monthly [Z] log" },
	-- { '<leader>pC', ':OpenLink!<cr>', desc = 'Open link in [C]ode' },
	{ "<leader>pb", ":LinkCode<cr>", desc = "create link + open code" },
	{ "<leader>oD", ":Dailies <cr>", desc = "Daily notes picker" },

	-- obsidian
	{ "<leader>o", group = "Obsidian" },
	-- { '<leader>ot', ':e /Users/user/repos/quartz/content<cr>', desc = 'obsidian [t]odo' },
	{ "<leader>oo", ":Obsidian open<cr>", desc = "[o]pen (in obsidian)" },
	{ "<leader>on", ":Obsidian new<cr>", desc = "[n]ew note" },
	{ "<leader>of", ":Obsidian follow_link vsplit<cr>", desc = "Obsidian follow link (vsplit)" },
	{ "<leader>od", ":Obsidian today <cr>", desc = "[d]aily notes" },
	{ "<leader>oq", ":Obsidian quick_switch<cr>", desc = "[q]uick switch" },
	{ "<leader>os", ":Obsidian search<cr>", desc = "[s]earch" },
	{ "<leader>ot", ":Obsidian tags<cr>", desc = "[t]ags" },
	{ "<leader>ol", ":Obsidian links<cr>", desc = "[l]inks" },
	{ "<leader>ob", ":Obsidian backlinks<cr>", desc = "[b]acklinks" },
	{ "<leader>or", ":Obsidian rename<cr>", desc = "[r]ename" },
	{ "<leader>oc", ":Obsidian toc<cr>", desc = "[c]ontents (TOC)" },
	{
		"<leader>oe",
		function()
			-- Get the visually selected text
			local start_pos = vim.fn.getpos("'<")
			local end_pos = vim.fn.getpos("'>")
			local lines = vim.fn.getline(start_pos[2], end_pos[2])

			-- Check if we got valid lines
			if not lines or #lines == 0 then
				vim.notify("No text selected", vim.log.levels.WARN)
				return
			end

			-- Handle single line selection with column ranges
			if #lines == 1 then
				lines[1] = string.sub(lines[1], start_pos[3], end_pos[3])
			else
				-- Handle multi-line selection
				lines[1] = string.sub(lines[1], start_pos[3])
				lines[#lines] = string.sub(lines[#lines], 1, end_pos[3])
			end

			local selected_text = table.concat(lines, "\n")

			-- Prompt for title
			local title = vim.fn.input({ prompt = "Enter note title: " })
			if title == "" then
				return
			end

			-- Replace selection with Obsidian link
			vim.cmd("normal! gv")
			vim.cmd("normal! c[[" .. title .. "]]")
			vim.api.nvim_input("<Esc>")

			-- Create new note and insert extracted content
			vim.cmd("Obsidian new " .. title)
			vim.api.nvim_put(vim.split(selected_text, "\n"), "l", true, true)
		end,
		desc = "[e]xtract text into new note",
		mode = "v",
	},
	-- {
	-- 	mode = { "v" },
	-- 	-- { "<leader>o", group = "Obsidian" },
	-- 	{
	-- 		"<leader>oe",
	-- 		function()
	-- 			local title = vim.fn.input({ prompt = "Enter title (optional): " })
	-- 			vim.cmd("Obsidian ExtractNote " .. title)
	-- 		end,
	-- 		desc = "[e]xtract text into new note",
	-- 	},
	-- },
	-- pandoc
	{ "<leader>pa", group = "[P]andoc" },
	-- Utilities
	{
		"<leader>paC",
		function()
			local file = vim.fn.expand("%:p")
			local script = "/Users/user/repos/scripts/extract-citations.py"
			local master_bib = "/Users/user/repos/quartz/content/bib.bib"
			vim.cmd(string.format('TermExec cmd=\'python %s "%s" "%s"\'', script, file, master_bib))
		end,
		desc = "extract [C]itations to local bib",
	},
	{
		"<leader>paE",
		function()
			local file = vim.fn.expand("%:p")
			local script = "/Users/user/repos/scripts/extract-table.py"
			local xml_file = vim.fn.expand("%:p:r") .. ".xml"
			vim.cmd(string.format('TermExec cmd=\'python %s "%s" "%s"\'', script, file, xml_file))
		end,
		desc = "extract [E]lements/Table to local file (XML)",
	},
	{
		"<leader>paR",
		"<cmd>TermExec cmd='python3 /Users/user/repos/scripts/splitter.py %:p:r.md %:p:r.md'<CR>",
		desc = "Split [R]ows/Sentences",
	},
	{
		"<leader>paU",
		"<cmd>TermExec cmd='python3 /Users/user/repos/scripts/unwrapper.py %:p:r.md %:p:r.md'<CR>",
		desc = "[U]nwrap Sentences",
	},
	-- Conversion
	{
		"<leader>pah",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.html --lua-filter=/Users/user/repos/scripts/remove-dates.lua'<CR>",
		desc = "Convert to [h]TML",
	},
	{ "<leader>paw", group = "[w]ord" },
	{
		"<leader>paw0",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx --lua-filter=/Users/user/repos/scripts/remove-dates.lua'<CR>",
		desc = "Convert to [W]ord",
	},
	{
		"<leader>paw1",
		'<cmd>TermExec cmd=\'pandoc "%:p" -o "%:p:r.docx" --lua-filter=/Users/user/repos/scripts/include-files.lua --lua-filter=/Users/user/repos/scripts/remove-dates.lua\'<CR>',
		desc = "Convert to Word with [i]ncluded Files/Table",
	},
	{
		"<leader>paw2",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx --resource-path=%:p:h --lua-filter=/Users/user/repos/scripts/remove-dates.lua'<CR>",
		desc = "Convert to Word with E[X]ternal Images",
	},
  	{
		"<leader>paw3",
		'<cmd>TermExec cmd=\'pandoc "%:p" -o "%:p:r.docx" --lua-filter=/Users/user/repos/scripts/include-files.lua --lua-filter=/Users/user/repos/scripts/remove-dates.lua\'<CR>',
		desc = "include [t]able to word",
	},
  	{
		"<leader>paw4",
		"<cmd>TermExec cmd='pandoc %:p -s -o %:p:r.docx --citeproc --bibliography=%:p:h/references.bib --reference-doc=/Users/user/Documents/reference.docx'<CR>",
		desc = "[A]dvanced Word (Cites, Images, Ref-Doc)",
	},
	{
		"<leader>pal",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.tex --lua-filter=/Users/user/repos/scripts/remove-dates.lua'<CR>",
		desc = "Convert to [l]aTeX",
	},
	{
		"<leader>pam",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.md --lua-filter=/Users/user/repos/scripts/remove-dates.lua'<CR>",
		desc = "Convert to [m]arkdown",
	},
	{
		"<leader>pap",
		"<cmd>TermExec cmd='pandoc %:p -o %:p:r.pdf --lua-filter=/Users/user/repos/scripts/remove-dates.lua' open=0><CR>",
		desc = "Convert to [p]DF",
	},
		-- { "<leader>pav", "<cmd>TermExec cmd='zathura %:p:r.pdf &' open=0<CR>", desc = "[v]iew" }, -- do something like vscode tasks
  { "<leader>m", group = "[m]arkdown" },
	{ "<leader>y", group = "[Y]ank" },
  {
		"<leader>yp",
		":YankPath <cr>",
		desc = "Yank path picker",
	},
	{ "<leader>d", group = "[D]GP" },
	{
		"<leader>df",
		function()
			vim.fn.jobstart({ "python3", "/Users/user/repos/scripts/garden-pruning2.py" }, {
				stdout_buffered = true,
				on_stdout = function(_, data)
					if data then
						local file = io.open("prune-report.md", "w")
						if file then
							for _, line in ipairs(data) do
								file:write(line .. "\n")
							end
							file:close()
							vim.cmd.edit("prune-report.md")
						end
					end
				end,
			})
		end,
		desc = "[F]ull Report (silent)",
	},
	{
		"<leader>da",
		function()
			vim.fn.jobstart(
				{ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--anki-max", "50", "--functions", "anki" },
				{
					stdout_buffered = true,
					on_stdout = function(_, data)
						if data then
							local file = io.open("prune-report-anki.md", "w")
							if file then
								for _, line in ipairs(data) do
									file:write(line .. "\n")
								end
								file:close()
								vim.cmd.edit("prune-report-anki.md")
							end
						end
					end,
				}
			)
		end,
		desc = "[A]nki Report",
	},
	{
		"<leader>db",
		function()
			vim.fn.jobstart({ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--functions", "broken" }, {
				stdout_buffered = true,
				on_stdout = function(_, data)
					if data then
						local file = io.open("prune-report-broken.md", "w")
						if file then
							for _, line in ipairs(data) do
								file:write(line .. "\n")
							end
							file:close()
							vim.cmd.edit("prune-report-broken.md")
						end
					end
				end,
			})
		end,
		desc = "[B]roken report",
	},
	{
		"<leader>do",
		function()
			vim.fn.jobstart({ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--functions", "orphan" }, {
				stdout_buffered = true,
				on_stdout = function(_, data)
					if data then
						local file = io.open("prune-report-orphan.md", "w")
						if file then
							for _, line in ipairs(data) do
								file:write(line .. "\n")
							end
							file:close()
							vim.cmd.edit("prune-report-orphan.md")
						end
					end
				end,
			})
		end,
		desc = "[O]rphan report",
	},
	{
		"<leader>dr",
		function()
			vim.fn.jobstart({ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--functions", "recent" }, {
				stdout_buffered = true,
				on_stdout = function(_, data)
					if data then
						local file = io.open("prune-report-recent.md", "w")
						if file then
							for _, line in ipairs(data) do
								file:write(line .. "\n")
							end
							file:close()
							vim.cmd.edit("prune-report-recent.md")
						end
					end
				end,
			})
		end,
		desc = "[R]ecent report",
	},
	{
		"<leader>dl",
		function()
			vim.fn.jobstart({ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--functions", "links" }, {
				stdout_buffered = true,
				on_stdout = function(_, data)
					if data then
						local file = io.open("prune-report-links.md", "w")
						if file then
							for _, line in ipairs(data) do
								file:write(line .. "\n")
							end
							file:close()
							vim.cmd.edit("prune-report-links.md")
						end
					end
				end,
			})
		end,
		desc = "[L]inks report",
	},
	{
		"<leader>ds",
		function()
			vim.fn.jobstart(
				{ "python3", "/Users/user/repos/scripts/garden-pruning2.py", "--functions", "suggestions" },
				{
					stdout_buffered = true,
					on_stdout = function(_, data)
						if data then
							local file = io.open("prune-report-suggestions.md", "w")
							if file then
								for _, line in ipairs(data) do
									file:write(line .. "\n")
								end
								file:close()
								vim.cmd.edit("prune-report-suggestions.md")
							end
						end
					end,
				}
			)
		end,
		desc = "[S]uggestion report",
	},
	{ "<leader>dc", ":lua require'oil.actions'.refresh.callback()<cr>", desc = "refresh oil" },
})

-- Git integration
-- map('n', '<leader>gg', '<cmd>Neogit<cr>', vim.tbl_extend('force', opts, { desc = 'Open Neogit' }))

vim.api.nvim_set_keymap("n", "zz", ":Alpha<CR>", { noremap = true, silent = true })

-- Add undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

vim.keymap.set("n", ">", ">>", { desc = "Indent current line" })
vim.keymap.set("n", "<", "<<", { desc = "Indent current line" })
