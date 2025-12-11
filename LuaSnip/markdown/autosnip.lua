local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local f = ls.function_node
local t = ls.t -- text node
local fmt = require("luasnip.extras.fmt").fmt

local utils = require("utils.luasnip-latex") -- Import your utilities

local function wrap_or_fallback(open, close)
	return function(_, snip)
		local sel = snip.env.LS_SELECT_RAW
		if sel and #sel > 0 then
			local res = {}
			for _, line in ipairs(sel) do
				res[#res + 1] = open .. line .. close
			end
			return res
		end
		return snip.captures[1] or ""
	end
end

ls.add_snippets("markdown", {
	s({
		trig = "%-[cC][lL]",
		name = "Checklist",
		regTrig = true,
		wordTrig = false,
		trigEngine = "pattern",
		show_condition = utils.not_in_mathzone,
		condition = utils.not_in_mathzone,
	}, {
		t({ "- [ ] " }),
		i(1),
	}),
	--  VISUAL SELECTION
	-- Bold
	s(
		{ trig = "([bB])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(wrap_or_fallback("**", "**"), {})
	),

	-- Italic
	s(
		{ trig = "([iI])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(wrap_or_fallback("*", "*"), {})
	),

	-- Bold and Italic
	s(
		{ trig = "([aA])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(wrap_or_fallback("***", "***"), {})
	),

	-- Markdown list (unordered)
	s(
		{ trig = "([lL])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(wrap_or_fallback("- ", ""), {})
	),

	-- Markdown list (ordered)
	s(
		{ trig = "([nN])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(function(_, snip)
			local sel = snip.env.LS_SELECT_RAW
			if sel and #sel > 0 then
				local res = {}
				for i, line in ipairs(sel) do
					res[#res + 1] = i .. ". " .. line
				end
				return res
			end
			return snip.captures[1] or ""
		end, {})
	),

	-- markdown checkbox
	s(
		{ trig = "([cC])", regTrig = true, wordTrig = false, condition = utils.not_in_mathzone },
		f(wrap_or_fallback("- [ ] ", ""), {})
	),
	-- end VISUAL SELECTION
	s({
		trig = "(",
		show_condition = utils.not_in_mathzone,
		name = "Parentheses Autopair",
		-- Only trigger if not in comment/string
		condition = utils.not_in_mathzone, -- use the local function
		-- Optional: Higher priority if needed to override other completions
		-- priority = 1100,
	}, {
		t({ "(" }),
		i(1), -- First tab stop: inside the parentheses
		t({ ")" }),
		t({ " " }),
		i(0), -- Second tab stop (index 0 is the final position): after the parentheses
	}),

-- 	s(
-- 		{ trig = "Newpage", name = "Insert docx page break" },
-- 		fmt(
-- 			[[
-- ```{{=openxml}}
-- <w:p>
--   <w:r>
--     <w:br w:type="page"/>
--   </w:r>
-- </w:p>
-- ```
-- ]],
-- 			{}
-- 		)
-- 	),

	-- Curly Braces (Simple): { -> {<cursor>} -> {}<cursor>
	s({
		trig = "{",
		name = "Curly Braces Autopair",
		show_condition = utils.not_in_mathzone,
		condition = utils.not_in_mathzone, -- use the local function
		-- Give slightly lower priority than the block version below if both use '{'
		-- priority = 1000,
	}, {
		t({ "{" }),
		i(1),
		t({ "}" }),
		t({ " " }),
		i(0),
	}),

	-- Curly Braces (Block Style): { -> {\n  <cursor>\n} -> {}\n<cursor>
	-- This is often preferred for code blocks.
	-- Note: Triggering might need adjustment (e.g., '{<CR>' or a different trigger)
	-- if you want both simple and block styles available easily.
	-- Or use a condition based on the preceding character (e.g., trigger if '{' follows whitespace/newline)
	s(
		{
			trig = "{", -- Same trigger, rely on priority/condition or user choice in menu
			show_condition = utils.not_in_mathzone,
			name = "Curly Braces Block Autopair",
			condition = utils.not_in_mathzone, -- use the local function
			priority = 1100, -- Higher priority to suggest this first in code?
		},
		fmt( -- Use fmt to handle indentation better
			[[
      {{
        {}
      }}
      ]],
			{ i(1) }, -- Content node for fmt
			{ indent_at = "{" } -- Tell fmt to calculate indentation relative to the line with '{'
		)
	),

	-- Double Quotes: " -> "<cursor>" -> ""<cursor>
	s({
		trig = '"',
		name = "Double Quotes Autopair",
		-- CRITICAL condition: Avoid triggering inside existing strings/comments
		condition = utils.not_in_mathzone, -- use the local function
		show_condition = utils.not_in_mathzone,
	}, {
		t({ '"' }),
		i(1),
		t({ '"' }),
		t({ " " }),
		i(0),
	}),

	-- Single Quotes: ' -> '<cursor>' -> ''<cursor>
	s({
		trig = "'",
		show_condition = utils.not_in_mathzone,
		name = "Single Quotes Autopair",
		-- CRITICAL condition: Avoid triggering inside existing strings/comments
		condition = utils.not_in_mathzone, -- use the local function
	}, {
		t({ "'" }),
		i(1),
		t({ "'" }),
		t({ " " }),
		i(0),
	}),

	-- Backticks: ` -> `<cursor>` -> ``<cursor>
	s({
		trig = "`",
		name = "Backticks Autopair",
		-- CRITICAL condition: Avoid triggering inside existing strings/comments/code blocks
		condition = utils.not_in_mathzone, -- use the local function
		show_condition = utils.not_in_mathzone,
	}, {
		t({ "`" }),
		i(1),
		t({ "`" }),
		t({ " " }),
		i(0),
	}),

	s(
		{
			trig = "(%d+)pp", -- regex pattern: one or more digits followed by "pp"
			condition = utils.not_in_mathzone, -- Use the local function
			regTrig = true,
			wordTrig = true, -- ensures trigger is matched as a whole word
			name = "Converts numeric pp to percent",
			show_condition = utils.not_in_mathzone,
		},
		f(function(args, snip)
			local num = snip.captures[1]
			if num then
				return num .. "%"
			else
				return "pp"
			end
		end)
	),

	-- Additional snippet for testing
	-- s(
	--   {
	--     trig = 'Aanki',
	--     show_condition = utils.not_in_mathzone,
	--     condition = utils.not_in_mathzone, -- Use the local function
	--     regTrig = false,
	--     name = 'anki',
	--   },
	--   fmt(
	--     [[
	--     <!-- anki-cards -->
	--     {}
	--     ]],
	--     { i(1) }
	--   )
	-- ),
	--
	-- s(
	--   {
	--     trig = 'Ddeck',
	--     condition = utils.not_in_mathzone, -- Use the local function
	--     show_condition = utils.not_in_mathzone,
	--     regTrig = false,
	--     name = 'anki deck',
	--   },
	--
	--   fmt(
	--     [[
	--   {}/{}/{}
	--
	--   {}
	-- ]],
	--     { i(1, 'Basic'), i(2, 'Default'), i(3, 'Tag'), i(4) }
	--   )
	-- ),
}, { type = "autosnippets" })
