local M = {}

function M.setup()
	vim.g.editor_mode = "vscode"
	vim.g.mapleader = " "
	vim.g.maplocalleader = " "

	local opt = vim.opt
	opt.number = true
	opt.relativenumber = false
	opt.clipboard = "unnamedplus"
	opt.ignorecase = true
	opt.smartcase = true
	opt.timeoutlen = 600

	_G.augroup = function(name)
		return vim.api.nvim_create_augroup(("simple_%s"):format(name), { clear = true })
	end

	vim.api.nvim_create_autocmd("TextYankPost", {
		group = augroup("highlight_yank"),
		pattern = "*",
		callback = function()
			vim.hl.on_yank({ higroup = "IncSearch" })
		end,
	})
	-- key mappings
	local map = function(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { silent = true, noremap = true, desc = desc })
	end
	local vscode = require("vscode")
	map("n", "]]", function()
		vscode.action("quarto.goToNextCell")
	end, "Next Cell")
	map("n", "[[", function()
		vscode.action("quarto.goToPreviousCell")
	end, "Prev Cell")

	-- Function to check if current line is in a code block
	local function in_code_block()
		local current_line = vim.fn.line(".")
		local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
		local in_block = false

		for i = 1, current_line do
			local line = lines[i]
			-- Check for code fence start/end (``` or ~~~)
			if line:match("^```") or line:match("^~~~") then
				in_block = not in_block
			end
		end

		return in_block
	end

	-- Function to find next header outside code blocks
	local function next_header()
		local start_pos = vim.fn.getpos(".")
		local max_attempts = 100
		local attempts = 0

		while attempts < max_attempts do
			vim.cmd("silent! /^#\\+ ")
			vim.cmd("noh")

			if not in_code_block() then
				return
			end

			attempts = attempts + 1
		end

		-- If no valid header found, return to start
		vim.fn.setpos(".", start_pos)
		print("No header found outside code blocks")
	end

	-- Function to find previous header outside code blocks
	local function prev_header()
		local start_pos = vim.fn.getpos(".")
		local max_attempts = 100
		local attempts = 0

		while attempts < max_attempts do
			vim.cmd("silent! ?^#\\+ ")
			vim.cmd("noh")

			if not in_code_block() then
				return
			end

			attempts = attempts + 1
		end

		-- If no valid header found, return to start
		vim.fn.setpos(".", start_pos)
		print("No header found outside code blocks")
	end

	map("n", "]h", next_header, "Next header")
	map("n", "[h", prev_header, "Previous header")
end
return M

-- Diagnostics (VSCode integration)
-- map("n", "<leader>wD", "<Cmd>lua vim.diagnostic.open_float()<CR>", "show diagnostics under the cursor")

-- Errors/Problems
-- map("n", "<leader>xx", "<Cmd>call VSCodeNotify('workbench.actions.view.problems')<CR>", "vs-code: problems")
-- map("n", "]d", "<Cmd>call VSCodeNotify('editor.action.marker.next')<CR>", "vs-code: next diagnostic")
-- map("n", "[d", "<Cmd>call VSCodeNotify('editor.action.marker.prev')<CR>", "vs-code: prev diagnostic")

-- Window/Split Management
-- map("n", "<leader>wv", "<Cmd>call VSCodeNotify('workbench.action.splitEditor')<CR>", "vs-code: split vertical")
-- map(
-- 	"n",
-- 	"<leader>ws",
-- 	"<Cmd>call VSCodeNotify('workbench.action.splitEditorDown')<CR>",
-- 	"vs-code: split horizontal"
-- )
-- map("n", "<leader>wc", "<Cmd>call VSCodeNotify('workbench.action.closeActiveEditor')<CR>", "vs-code: close editor")
-- map({ "n", "x" }, "<leader>w", "<Cmd>write<CR>", "vs-code: write")
-- map({ "n", "x" }, "<leader>q", "<Cmd>quit<CR>", "vs-code: quit")
