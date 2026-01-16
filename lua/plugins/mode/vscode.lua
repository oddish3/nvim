local vscode = {
	-- Add VSCode-specific plugin specs here as needed.
	-- {
	-- 	"oddish3/autolist.nvim",
	-- 	-- enabled = false,
	-- 	ft = { "quarto", "markdown" },
	-- 	config = function()
	-- 		require("autolist").setup({})
	--
	-- 		vim.opt.formatlistpat = [[\v^\s*([-*+]|\d+[.)])\s*]]
	-- 		vim.opt.comments = "b:-"
	-- 		local map = function(mode, lhs, rhs, desc)
	-- 			vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
	-- 		end
	-- 		map("i", "<S-Tab>", "<cmd>AutolistShiftTab<cr>", "Autolist indent backward")
	-- 		map("i", "<CR>", "<cmd>AutolistNewBullet<cr>", "Autolist new bullet")
	-- 		map("n", "o", "o<cmd>AutolistNewBullet<cr>", "Autolist new bullet below")
	-- 		map("n", "O", "O<cmd>AutolistNewBulletBefore<cr>", "Autolist new bullet above")
	-- 		map("v", "d", "d<cmd>AutolistRecalculate<cr>", "Autolist recalc visual delete")
	-- 	end,
	-- },
}

return vscode
