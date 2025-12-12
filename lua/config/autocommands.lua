-- local group = vim.api.nvim_create_augroup
-- local autocmd = vim.api.nvim_create_autocmd

_G.augroup = function(name)
	return vim.api.nvim_create_augroup(("simple_%s"):format(name), { clear = true })
end
local g = vim.g

-- Highlight on yank
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup("highlight_yank"),
	pattern = "*",
	callback = function()
		vim.hl.on_yank({ higroup = "IncSearch" })
	end,
})

-- highlight URL
if g.enable_highlighturl then
	local highlighturl_group = augroup("highlighturl")
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = highlighturl_group,
		callback = function()
			hi("HighlightURL", { default = true, underline = true })
		end,
	})
	vim.api.nvim_create_autocmd({ "VimEnter", "FileType", "BufEnter", "WinEnter" }, {
		group = highlighturl_group,
		callback = function(args)
			for _, win in ipairs(vim.api.nvim_list_wins()) do
				if vim.api.nvim_win_get_buf(win) == args.buf and not vim.w[win].highlighturl_enabled then
					Util.set_url_match(win)
				end
			end
		end,
	})
end

-- restore cursour to last location
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup("last_loc"),
	callback = function(event)
		local exclude = { "gitcommit" }
		local buf = event.buf
		if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].simple_last_loc then
			return
		end
		vim.b[buf].simple_last_loc = true
		local mark = vim.api.nvim_buf_get_mark(buf, '"')
		local lcount = vim.api.nvim_buf_line_count(buf)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- check if file changed
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "TermClose", "TermLeave" }, {
	group = augroup("checktime"),
	callback = function()
		if vim.o.buftype ~= "nofile" then
			-- Schedule checktime to run safely after current event loop
			vim.schedule(function()
				vim.cmd("checktime")
			end)
		end
	end,
})


 -- project nvim stuff
local fn = vim.fn
vim.g.project_daily_first_launch = true

local function normalize(path)
	return fn.fnamemodify(fn.expand(path), ":p"):gsub("/+$", "")
end

local vault_root = normalize("~/repos/quartz/content")
local state_file = vault_root .. "/04-projects/0-daily/.project-daily-state"

local function read_state()
	if state_file == "" or fn.filereadable(state_file) == 0 then
		return nil
	end
	local lines = fn.readfile(state_file)
	return lines[1]
end

local function mark_today(today)
	vim.g.project_daily_last_open = today
	if state_file == "" then
		return
	end
	local dir = fn.fnamemodify(state_file, ":h")
	if dir ~= "" then
		fn.mkdir(dir, "p")
	end
	fn.writefile({ today }, state_file)
end

local function already_opened(today)
	if vim.g.project_daily_last_open == today then
		return true
	end
	local last = read_state()
	if last == today then
		vim.g.project_daily_last_open = today
		return true
	end
	return false
end

local function in_vault()
	local cwd = normalize(fn.getcwd())
	return vim.startswith(cwd, vault_root)
end

local function load_alpha()
	if vim.g.project_daily_first_launch then
		return -- Don't load alpha on first launch
	end

	local ok, alpha = pcall(require, "alpha")
	if not ok then
		local lazy_ok, lazy = pcall(require, "lazy")
		if lazy_ok then
			lazy.load({ plugins = { "alpha-nvim" } })
			ok, alpha = pcall(require, "alpha")
		end
	end
	if ok and alpha then
		alpha.start(false)
	end
end

local function prepare_blank_buffer()
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].buftype ~= "" or vim.api.nvim_buf_line_count(buf) ~= 1 then
		return
	end
	local line = vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]
	if line and line ~= "" then
		return
	end
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "" })
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].swapfile = false
	vim.bo[buf].modifiable = false
end

local function run_daily_once()
	if vim.g.vscode or fn.argc() > 0 or #vim.api.nvim_list_uis() == 0 then
		return
	end
	if not in_vault() then
		vim.g.project_daily_first_launch = false
		load_alpha()
		return
	end
	local today = os.date("%Y-%m-%d")
	if already_opened(today) then
		vim.g.project_daily_first_launch = false
		load_alpha()
		return
	end

	prepare_blank_buffer()

	-- Remove vim.schedule for immediate execution
	local ok, err = pcall(function()
		local daily = require("project").daily
		daily.ensure_today({ open_file = true, rollover = true })
		if daily.sync_calendar then
			daily.sync_calendar()
		end
	end)

	if not ok then
		vim.notify("Daily note startup failed: " .. err, vim.log.levels.ERROR)
		vim.g.project_daily_first_launch = false
		load_alpha()
		return
	end

	vim.g.project_daily_first_launch = false
	mark_today(today)
end

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("ProjectDailyLaunch", { clear = true }),
	once = true,
	nested = true,
	callback = run_daily_once,
})
