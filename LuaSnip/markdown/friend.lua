local ls = require("luasnip")
local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local c = ls.choice_node
local fmt = require("luasnip.extras.fmt").fmt
local rep = require("luasnip.extras").rep

local utils = require("utils.luasnip-latex")

ls.add_snippets("markdown", {

	s("today", {
		f(function()
			return os.date("%Y-%m-%d")
		end, {}),
	}),

	-- today + N days (e.g., today7 = week from now)
	s(
		{
			trig = "today(%d+)",
			regTrig = true,
			snippetType = "autosnippet",
			name = "Date N days from today",
		},
		f(function(_, parent)
			local days = tonumber(parent.snippet.captures[1])
			if not days then
				return os.date("%Y-%m-%d")
			end
			local time = os.time() + (days * 24 * 60 * 60)
			return os.date("%Y-%m-%d", time)
		end, {})
	),

	s(
		{
			trig = "todaym(%d+)",
			regTrig = true,
			snippetType = "autosnippet",
			name = "Date N days before today",
		},
		f(function(_, parent)
			local days = tonumber(parent.snippet.captures[1])
			if not days then
				return os.date("%Y-%m-%d")
			end
			local time = os.time() - (days * 24 * 60 * 60)
			return os.date("%Y-%m-%d", time)
		end, {})
	),
	s(
		{ trig = "Newpage", name = "Insert docx page break" },
		fmt(
			[[
```{{=openxml}}
<w:p>
  <w:r>
    <w:br w:type="page"/>
  </w:r>
</w:p>
```
]],
			{}
		)
	),

	-- Bold text
	-- s(
	--   {
	--     trig = 'bold',
	--     name = 'Insert bold text',
	--     show_condition = utils.not_in_mathzone,
	--   },
	--   fmt('**{}**{}', {
	--     i(1, ls.SELECTION),
	--     i(0),
	--   })
	-- ),

	s({ trig = "bb", name = "Bold", show_condition = utils.not_in_mathzone }, { t("**"), i(1), t("**"), t(" "), i(0) }),

	-- Italic text
	-- s(
	--   { trig = 'italic', name = 'Insert italic text', show_condition = utils.not_in_mathzone, name = 'Insert italic text' },
	--   fmt('*{}*{}', {
	--     i(1, ls.SELECTION),
	--     i(0),
	--   })
	-- ),

	s({ trig = "ii", name = "Italic", show_condition = utils.not_in_mathzone }, { t("*"), i(1), t("*"), t(" "), i(0) }),

	-- s(
	--   { trig = 'bold and italic', name = 'Bold and Italic', show_condition = utils.not_in_mathzone, name = 'Insert bold and italic text' },
	--   { t '***', i(1), t '***', t ' ', i(0) }
	-- ),
	s(
		{ trig = "bi", name = "Bold and Italic", show_condition = utils.not_in_mathzone },
		{ t("***"), i(1), t("***"), t(" "), i(0) }
	),

	-- Highlight
	s(
		{ trig = "hh", name = "Highlight", show_condition = utils.not_in_mathzone },
		fmt("=={}=={}", {
			i(1, ls.SELECTION),
			i(0),
		})
	),

	-- Quoted text
	s(
		{ trig = "quote", name = "Insert quoted text", show_condition = utils.not_in_mathzone },
		fmt("> {}", {
			i(1, ls.SELECTION),
		})
	),

	-- Inline code
	s(
		{ trig = "inlinecode", name = "Insert inline code", show_condition = utils.not_in_mathzone },
		fmt("`{}`{}", {
			i(1, ls.SELECTION),
			i(0),
		})
	),

	-- Fenced code block
	s(
		{ trig = "cod", name = "Insert fenced code block" },
		fmt("```{{{}}}\n{}\n```", { i(1, "language"), i(2, ls.SELECTION) })
	),
	s(
		{ trig = "Cod", name = "Insert fenced code block" },
		fmt("```{{{}}}\n{}\n```", { i(1, "language"), i(2, ls.SELECTION) })
	),

	-- Unordered list
	s(
		{ trig = "unordered list", name = "Insert unordered list", show_condition = utils.not_in_mathzone },
		fmt(
			[[
- {}
- {}
- {}
{}]],
			{
				i(1, "first"),
				i(2, "second"),
				i(3, "third"),
				i(0),
			}
		)
	),

	-- Ordered list
	s(
		{ trig = "ordered list", name = "Insert ordered list", show_condition = utils.not_in_mathzone },
		fmt(
			[[
1. {}
2. {}
3. {}
{}]],
			{
				i(1, "first"),
				i(2, "second"),
				i(3, "third"),
				i(0),
			}
		)
	),

	-- Horizontal rule
	s({ trig = "hr", name = "Insert horizontal rule", show_condition = utils.not_in_mathzone }, t("---\n")),

	-- link
	s(
		{ trig = "link", name = "Insert link", show_condition = utils.not_in_mathzone },
		fmt("[{}]({}){}", {
			i(1, "text"),
			i(2, "url"),
			i(0),
		})
	),

	-- Embed note
	s(
		{ trig = "embed", name = "Embed note", show_condition = utils.not_in_mathzone },
		fmt("![[{}]]{}", {
			i(1, "note"),
			i(0),
		})
	),

	-- Image embed
	s(
		{ trig = "img", name = "Insert image", show_condition = utils.not_in_mathzone },
		fmt("![[{}]]{}", {
			i(1, "image.png"),
			i(0),
		})
	),

	-- Image with size
	s(
		{ trig = "imgs", name = "Image with size", show_condition = utils.not_in_mathzone },
		fmt("![[{}|{}]]{}", {
			i(1, "image.png"),
			i(2, "400"),
			i(0),
		})
	),

	-- Strikethrough
	s(
		{ trig = "strikethrough", name = "Insert strikethrough", show_condition = utils.not_in_mathzone },
		fmt("~~{}~~", {
			i(1, ls.SELECTION),
		})
	),

	-- Tag
	s(
		{ trig = "tag", name = "Insert tag", show_condition = utils.not_in_mathzone },
		fmt("#{}{}", {
			i(1, "tag"),
			i(0),
		})
	),

	-- Nested tag
	s(
		{ trig = "ntag", name = "Nested tag", show_condition = utils.not_in_mathzone },
		fmt("#{}", {
			i(1, "parent/child"),
		})
	),

	-- Callouts (Obsidian style)
	s(
		{ trig = "note", show_condition = utils.not_in_mathzone, name = "Note callout" },
		{ t("> [!NOTE]"), t({ "", "> " }), i(0) }
	),

	s(
		{ trig = "tip", show_condition = utils.not_in_mathzone, name = "Tip callout" },
		{ t("> [!TIP]"), t({ "", "> " }), i(0) }
	),

	s(
		{ trig = "important", show_condition = utils.not_in_mathzone, name = "Important callout" },
		{ t("> [!IMPORTANT]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "imp", show_condition = utils.not_in_mathzone, name = "Insert Important callout" },
		{ t("> [!IMPORTANT]"), t({ "", "> " }), i(0) }
	),

	s(
		{ trig = "warning", show_condition = utils.not_in_mathzone, name = "Insert Warning callout" },
		{ t("> [!WARNING]"), t({ "", "> " }), i(0) }
	),

	s(
		{ trig = "caution", show_condition = utils.not_in_mathzone, name = "Insert Caution callout" },
		{ t("> [!CAUTION]"), t({ "", "> " }), i(0) }
	),

	s(
		{ trig = "info", show_condition = utils.not_in_mathzone, name = "Insert Info callout" },
		{ t("> [!INFO]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "todo", show_condition = utils.not_in_mathzone, name = "Insert Todo callout" },
		{ t("> [!TODO]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "success", show_condition = utils.not_in_mathzone, name = "Insert Success callout" },
		{ t("> [!SUCCESS]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "question", show_condition = utils.not_in_mathzone, name = "Insert Question callout" },
		{ t("> [!QUESTION]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "failure", show_condition = utils.not_in_mathzone, name = "Insert Failure callout" },
		{ t("> [!FAILURE]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "danger", show_condition = utils.not_in_mathzone, name = "Insert Danger callout" },
		{ t("> [!DANGER]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "bug", show_condition = utils.not_in_mathzone, name = "Insert Bug callout" },
		{ t("> [!BUG]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "example", show_condition = utils.not_in_mathzone, name = "Insert Example callout" },
		{ t("> [!EXAMPLE]"), t({ "", "> " }), i(0) }
	),
	s(
		{ trig = "quote", show_condition = utils.not_in_mathzone, name = "Insert Quote callout" },
		{ t("> [!QUOTE]"), t({ "", "> " }), i(0) }
	),

	-- Collapsible callout
	s(
		{ trig = "callc", show_condition = utils.not_in_mathzone, name = "Insert collapsible callout" },
		fmt(
			[[> [!{}]
> {}]],
			{
				i(1, "NOTE"),
				i(0),
			}
		)
	),

	-- Callout with title
	s(
		{ trig = "callt", show_condition = utils.not_in_mathzone, name = "Insert callout with custom title" },
		fmt(
			[[> [!{}] {}
> {}]],
			{
				i(1, "NOTE"),
				i(2, "Title"),
				i(0),
			}
		)
	),

	-- Table
	s({ trig = "table", show_condition = utils.not_in_mathzone, name = "Insert table with 2 rows and 3 columns" }, {
		t("| "),
		i(1, "Column1"),
		t(" | "),
		i(2, "Column2"),
		t(" | "),
		i(3, "Column3"),
		t(" |"),
		t({ "", "" }),
		t("| --- | --- | --- |"),
		t({ "", "" }),
		t("| "),
		i(4, "Item1"),
		t(" | "),
		i(5, "Item2"),
		t(" | "),
		i(6, "Item3"),
		t(" |"),
		t({ "", "" }),
		i(0),
	}),

	-- Footnote
	s(
		{ trig = "fn", show_condition = utils.not_in_mathzone, name = "Insert footnote" },
		fmt("[^{}]", {
			i(1, "1"),
		})
	),

	-- Footnote definition
	s(
		{ trig = "fnd", show_condition = utils.not_in_mathzone, name = "Insert footnote definition" },
		fmt("[^{}]: {}", {
			i(1, "1"),
			i(0),
		})
	),

	-- Block ID
	s(
		{ trig = "blockid", show_condition = utils.not_in_mathzone, name = "Insert block ID" },
		fmt(" ^{}", {
			i(1, "block-id"),
		})
	),

	-- Frontmatter
	s(
		{ trig = "front", show_condition = utils.not_in_mathzone, name = "Insert YAML frontmatter" },
		fmt(
			[[---
title: {}
tags: [{}]
date: {}
---
{}]],
			{
				i(1, "Title"),
				i(2, "tag1, tag2"),
				i(3, "2024-01-01"),
				i(0),
			}
		)
	),
})
