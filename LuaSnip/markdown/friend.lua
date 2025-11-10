local ls = require 'luasnip'
local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local c = ls.choice_node
local fmt = require('luasnip.extras.fmt').fmt
local rep = require('luasnip.extras').rep

local utils = require 'utils.luasnip-latex' -- Import your utilities

ls.add_snippets('markdown', {
  -- Bold text
  s(
    {
      trig = 'bold',
      name = 'Insert bold text',
      dscr = 'Insert bold text',
      show_condition = utils.not_in_mathzone,
    },
    fmt('**{}**{}', {
      i(1, ls.SELECTION),
      i(0),
    })
  ),

  s({ trig = 'bb', name = 'Bold', show_condition = utils.not_in_mathzone, dscr = 'Insert bold text' }, { t '**', i(1), t '**', t ' ', i(0) }),

  -- Italic text
  s(
    { trig = 'italic', name = 'Insert italic text', show_condition = utils.not_in_mathzone, dscr = 'Insert italic text' },
    fmt('*{}*{}', {
      i(1, ls.SELECTION),
      i(0),
    })
  ),

  s({ trig = 'ii', name = 'Italic', show_condition = utils.not_in_mathzone, dscr = 'Insert italic text' }, { t '*', i(1), t '*', t ' ', i(0) }),

  s({ trig = 'bold and italic', name = 'Bold and Italic', show_condition = utils.not_in_mathzone, dscr = 'Insert bold and italic text' }, { t '***', i(1), t '***', t ' ', i(0) }),
  s({ trig = 'bi', name = 'Bold and Italic', show_condition = utils.not_in_mathzone, dscr = 'Insert bold and italic text' }, { t '***', i(1), t '***', t ' ', i(0) }),

  -- Highlight
  s(
    { trig = 'hh', name = 'Highlight', show_condition = utils.not_in_mathzone, dscr = 'Insert highlighted text' },
    fmt('=={}=={}', {
      i(1, ls.SELECTION),
      i(0),
    })
  ),

  -- Quoted text
  s(
    { trig = 'quote', name = 'Insert quoted text', show_condition = utils.not_in_mathzone, dscr = 'Insert quoted text' },
    fmt('> {}', {
      i(1, ls.SELECTION),
    })
  ),

  -- Inline code
  s(
    { trig = 'code', name = 'Insert inline code', dscr = 'Insert inline code', show_condition = utils.not_in_mathzone },
    fmt('`{}`{}', {
      i(1, ls.SELECTION),
      i(0),
    })
  ),

  -- Fenced code block
  s(
    { trig = 'cod', name = 'Insert fenced code block', dscr = 'Insert fenced code block', show_condition = utils.not_in_mathzone },
    fmt('```{}\n{}\n```', {
      c(1, {
        t 'python',
        t 'javascript',
        t 'typescript',
        t 'java',
        t 'c',
        t 'cpp',
        t 'csharp',
        t 'go',
        t 'rust',
        t 'sql',
        t 'bash',
        t 'shell',
        t 'json',
        t 'yaml',
        t 'markdown',
        t 'html',
        t 'css',
      }),
      i(0, ls.SELECTION),
    })
  ),

  -- Unordered list
  s(
    { trig = 'unordered list', name = 'Insert unordered list', show_condition = utils.not_in_mathzone, dscr = 'Insert unordered list' },
    fmt(
      [[
- {}
- {}
- {}
{}]],
      {
        i(1, 'first'),
        i(2, 'second'),
        i(3, 'third'),
        i(0),
      }
    )
  ),

  -- Ordered list
  s(
    { trig = 'ordered list', name = 'Insert ordered list', show_condition = utils.not_in_mathzone, dscr = 'Insert ordered list' },
    fmt(
      [[
1. {}
2. {}
3. {}
{}]],
      {
        i(1, 'first'),
        i(2, 'second'),
        i(3, 'third'),
        i(0),
      }
    )
  ),

  -- Horizontal rule
  s({ trig = 'hr', name = 'Insert horizontal rule', show_condition = utils.not_in_mathzone, dscr = 'Insert horizontal rule' }, t '---\n'),
  
  -- Task lists
  s({ trig = 'task', name = 'Task', show_condition = utils.not_in_mathzone, dscr = 'Insert task list' }, { t '- [', c(1, { t ' ', t 'x' }), t '] ', i(2, 'text'), t { '', '' }, i(0) }),
  s({ trig = 'task2', name = 'Task List 2', show_condition = utils.not_in_mathzone, dscr = 'Insert task list with 2 tasks' }, {
    t '- [',
    c(1, { t ' ', t 'x' }),
    t '] ',
    i(2, 'text'),
    t { '', '' },
    t '- [',
    c(3, { t ' ', t 'x' }),
    t '] ',
    i(4, 'text'),
    t { '', '' },
    i(0),
  }),
  s({ trig = 'task3', name = 'Task List 3', show_condition = utils.not_in_mathzone, dscr = 'Insert task list with 3 tasks' }, {
    t '- [',
    c(1, { t ' ', t 'x' }),
    t '] ',
    i(2, 'text'),
    t { '', '' },
    t '- [',
    c(3, { t ' ', t 'x' }),
    t '] ',
    i(4, 'text'),
    t { '', '' },
    t '- [',
    c(5, { t ' ', t 'x' }),
    t '] ',
    i(6, 'text'),
    t { '', '' },
    i(0),
  }),

  -- link
  s(
    { trig = 'link', name = 'Insert link [text](url)', show_condition = utils.not_in_mathzone, dscr = 'Insert link' },
    fmt('[{}]({}){}', {
      i(1, ''),
      i(2, ''),
      i(0),
    })
  ),

  -- Embed note
  s(
    { trig = 'embed', name = 'Embed note', show_condition = utils.not_in_mathzone, dscr = 'Embed another note' },
    fmt('![[{}]]{}', {
      i(1, 'note'),
      i(0),
    })
  ),

  -- Image embed
  s(
    { trig = 'img', name = 'Insert image', show_condition = utils.not_in_mathzone, dscr = 'Embed image' },
    fmt('![[{}]]{}', {
      i(1, 'image.png'),
      i(0),
    })
  ),

  -- Image with size
  s(
    { trig = 'imgs', name = 'Image with size', show_condition = utils.not_in_mathzone, dscr = 'Embed image with size' },
    fmt('![[{}|{}]]{}', {
      i(1, 'image.png'),
      i(2, '400'),
      i(0),
    })
  ),

  -- Strikethrough
  s(
    { trig = 'strikethrough', name = 'Insert strikethrough', show_condition = utils.not_in_mathzone, dscr = 'Insert strikethrough' },
    fmt('~~{}~~', {
      i(1, ls.SELECTION),
    })
  ),

  -- Tag
  s(
    { trig = 'tag', name = 'Insert tag', show_condition = utils.not_in_mathzone, dscr = 'Insert tag' },
    fmt('#{}{}', {
      i(1, 'tag'),
      i(0),
    })
  ),

  -- Nested tag
  s(
    { trig = 'ntag', name = 'Nested tag', show_condition = utils.not_in_mathzone, dscr = 'Insert nested tag' },
    fmt('#{}', {
      i(1, 'parent/child'),
    })
  ),

  -- Callouts (Obsidian style)
  s({ trig = 'note', name = 'Note', show_condition = utils.not_in_mathzone, dscr = 'Insert Note callout' }, { t '> [!NOTE]', t { '', '> ' }, i(0) }),
  s({ trig = 'nn', name = 'Note', show_condition = utils.not_in_mathzone, dscr = 'Insert Note callout' }, { t '> [!NOTE]', t { '', '> ' }, i(0) }),

  s({ trig = 'tip', name = 'Tip', show_condition = utils.not_in_mathzone, dscr = 'Insert Tip callout' }, { t '> [!TIP]', t { '', '> ' }, i(0) }),
  s({ trig = 'tt', name = 'Tip', show_condition = utils.not_in_mathzone, dscr = 'Insert Tip callout' }, { t '> [!TIP]', t { '', '> ' }, i(0) }),

  s({ trig = 'important', name = 'Important', show_condition = utils.not_in_mathzone, dscr = 'Insert Important callout' }, { t '> [!IMPORTANT]', t { '', '> ' }, i(0) }),
  s({ trig = 'imp', name = 'Important', show_condition = utils.not_in_mathzone, dscr = 'Insert Important callout' }, { t '> [!IMPORTANT]', t { '', '> ' }, i(0) }),

  s({ trig = 'warning', name = 'Warning', show_condition = utils.not_in_mathzone, dscr = 'Insert Warning callout' }, { t '> [!WARNING]', t { '', '> ' }, i(0) }),
  s({ trig = 'ww', name = 'Warning', show_condition = utils.not_in_mathzone, dscr = 'Insert Warning callout' }, { t '> [!WARNING]', t { '', '> ' }, i(0) }),

  s({ trig = 'caution', name = 'Caution', show_condition = utils.not_in_mathzone, dscr = 'Insert Caution callout' }, { t '> [!CAUTION]', t { '', '> ' }, i(0) }),
  s({ trig = 'cc', name = 'Caution', show_condition = utils.not_in_mathzone, dscr = 'Insert Caution callout' }, { t '> [!CAUTION]', t { '', '> ' }, i(0) }),

  s({ trig = 'info', name = 'Info', show_condition = utils.not_in_mathzone, dscr = 'Insert Info callout' }, { t '> [!INFO]', t { '', '> ' }, i(0) }),
  s({ trig = 'todo', name = 'Todo', show_condition = utils.not_in_mathzone, dscr = 'Insert Todo callout' }, { t '> [!TODO]', t { '', '> ' }, i(0) }),
  s({ trig = 'success', name = 'Success', show_condition = utils.not_in_mathzone, dscr = 'Insert Success callout' }, { t '> [!SUCCESS]', t { '', '> ' }, i(0) }),
  s({ trig = 'question', name = 'Question', show_condition = utils.not_in_mathzone, dscr = 'Insert Question callout' }, { t '> [!QUESTION]', t { '', '> ' }, i(0) }),
  s({ trig = 'failure', name = 'Failure', show_condition = utils.not_in_mathzone, dscr = 'Insert Failure callout' }, { t '> [!FAILURE]', t { '', '> ' }, i(0) }),
  s({ trig = 'danger', name = 'Danger', show_condition = utils.not_in_mathzone, dscr = 'Insert Danger callout' }, { t '> [!DANGER]', t { '', '> ' }, i(0) }),
  s({ trig = 'bug', name = 'Bug', show_condition = utils.not_in_mathzone, dscr = 'Insert Bug callout' }, { t '> [!BUG]', t { '', '> ' }, i(0) }),
  s({ trig = 'example', name = 'Example', show_condition = utils.not_in_mathzone, dscr = 'Insert Example callout' }, { t '> [!EXAMPLE]', t { '', '> ' }, i(0) }),
  s({ trig = 'quote', name = 'Quote', show_condition = utils.not_in_mathzone, dscr = 'Insert Quote callout' }, { t '> [!QUOTE]', t { '', '> ' }, i(0) }),

  -- Collapsible callout
  s(
    { trig = 'callc', name = 'Collapsible callout', show_condition = utils.not_in_mathzone, dscr = 'Insert collapsible callout' },
    fmt(
      [[> [!{}]
> {}]],
      {
        i(1, 'NOTE'),
        i(0),
      }
    )
  ),

  -- Callout with title
  s(
    { trig = 'callt', name = 'Callout with title', show_condition = utils.not_in_mathzone, dscr = 'Insert callout with custom title' },
    fmt(
      [[> [!{}] {}
> {}]],
      {
        i(1, 'NOTE'),
        i(2, 'Title'),
        i(0),
      }
    )
  ),

  -- Table
  s({ trig = 'table', name = 'Table 2x3', show_condition = utils.not_in_mathzone, dscr = 'Insert table with 2 rows and 3 columns' }, {
    t '| ',
    i(1, 'Column1'),
    t ' | ',
    i(2, 'Column2'),
    t ' | ',
    i(3, 'Column3'),
    t ' |',
    t { '', '' },
    t '| --- | --- | --- |',
    t { '', '' },
    t '| ',
    i(4, 'Item1'),
    t ' | ',
    i(5, 'Item2'),
    t ' | ',
    i(6, 'Item3'),
    t ' |',
    t { '', '' },
    i(0),
  }),

  -- Footnote
  s(
    { trig = 'fn', name = 'Footnote', show_condition = utils.not_in_mathzone, dscr = 'Insert footnote' },
    fmt('[^{}]', {
      i(1, '1'),
    })
  ),

  -- Footnote definition
  s(
    { trig = 'fnd', name = 'Footnote definition', show_condition = utils.not_in_mathzone, dscr = 'Insert footnote definition' },
    fmt('[^{}]: {}', {
      i(1, '1'),
      i(0),
    })
  ),

  -- Block ID
  s(
    { trig = 'blockid', name = 'Block ID', show_condition = utils.not_in_mathzone, dscr = 'Insert block ID' },
    fmt(' ^{}', {
      i(1, 'block-id'),
    })
  ),

  -- Frontmatter
  s(
    { trig = 'front', name = 'Frontmatter', show_condition = utils.not_in_mathzone, dscr = 'Insert YAML frontmatter' },
    fmt(
      [[---
title: {}
tags: [{}]
date: {}
---
{}]],
      {
        i(1, 'Title'),
        i(2, 'tag1, tag2'),
        i(3, '2024-01-01'),
        i(0),
      }
    )
  ),

  })
