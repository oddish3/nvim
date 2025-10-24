-- required in which-key plugin spec in plugins/ui.lua as `require 'config.keymap'`
local wk = require 'which-key'
local ms = vim.lsp.protocol.Methods

P = vim.print

local nmap = function(key, effect)
  vim.keymap.set('n', key, effect, { silent = true, noremap = true })
end

local vmap = function(key, effect)
  vim.keymap.set('v', key, effect, { silent = true, noremap = true })
end

local imap = function(key, effect)
  vim.keymap.set('i', key, effect, { silent = true, noremap = true })
end

local cmap = function(key, effect)
  vim.keymap.set('c', key, effect, { silent = true, noremap = true })
end

-- move in command line
cmap('<C-a>', '<Home>')

-- save with ctrl+s
imap('<C-s>', '<esc>:update<cr><esc>')
nmap('<C-s>', '<cmd>:update<cr><esc>')

-- Move between windows using <ctrl> direction
nmap('<C-j>', '<C-W>j')
nmap('<C-k>', '<C-W>k')
nmap('<C-h>', '<C-W>h')
nmap('<C-l>', '<C-W>l')

-- Resize window using <shift> arrow keys
nmap('<S-Up>', '<cmd>resize +2<CR>')
nmap('<S-Down>', '<cmd>resize -2<CR>')
nmap('<S-Left>', '<cmd>vertical resize -2<CR>')
nmap('<S-Right>', '<cmd>vertical resize +2<CR>')

-- Add undo break-points
imap(',', ',<c-g>u')
imap('.', '.<c-g>u')
imap(';', ';<c-g>u')

nmap('Q', '<Nop>')

nmap('<leader>x', '<cmd>!chmod +x %<CR>')

-- keep selection after indent/dedent
vmap('>', '>gv')
vmap('<', '<gv')

-- center after search and jumps
nmap('n', 'nzz')
nmap('<c-d>', '<c-d>zz')
nmap('<c-u>', '<c-u>zz')

-- move between splits and tabs
nmap('<c-h>', '<c-w>h')
nmap('<c-l>', '<c-w>l')
nmap('<c-j>', '<c-w>j')
nmap('<c-k>', '<c-w>k')
nmap('H', '<cmd>tabprevious<cr>')
nmap('L', '<cmd>tabnext<cr>')

local function toggle_light_dark_theme()
  if vim.o.background == 'light' then
    vim.o.background = 'dark'
  else
    vim.o.background = 'light'
  end
end

-- normal mode
wk.add({
  { '<c-LeftMouse>', '<cmd>lua vim.lsp.buf.definition()<CR>', desc = 'go to definition' },
  { '<c-q>', '<cmd>q<cr>', desc = 'close buffer' },
  { '<esc>', '<cmd>noh<cr>', desc = 'remove search highlight' },
  { '[q', ':silent cprev<cr>', desc = '[q]uickfix prev' },
  { ']q', ':silent cnext<cr>', desc = '[q]uickfix next' },
  { 'gN', 'Nzzzv', desc = 'center search' },
  { 'gf', ':e <cfile><CR>', desc = 'edit file' },
  { 'gl', '<c-]>', desc = 'open help link' },
  { 'n', 'nzzzv', desc = 'center search' },
  { 'z?', ':setlocal spell!<cr>', desc = 'toggle [z]pellcheck' },
  { 'zl', ':Telescope spell_suggest<cr>', desc = '[l]ist spelling suggestions' },
}, { mode = 'n', silent = true })

-- visual mode
wk.add {
  {
    mode = { 'v' },
    { '.', ':norm .<cr>', desc = 'repat last normal mode command' },
    { '<M-j>', ":m'>+<cr>`<my`>mzgv`yo`z", desc = 'move line down' },
    { '<M-k>', ":m'<-2<cr>`>my`<mzgv`yo`z", desc = 'move line up' },
    { 'q', ':norm @q<cr>', desc = 'repat q macro' },
  },
}

-- visual with <leader>
wk.add({
  -- { "<leader>d", '"_d', desc = "delete without overwriting reg", mode = "v" },
  -- { "<leader>p", '"_dP', desc = "replace without overwriting reg", mode = "v" },
}, { mode = 'v' })

-- insert mode
wk.add({
  {
    mode = { 'i' },
    { '<c-x><c-x>', '<c-x><c-o>', desc = 'omnifunc completion' },
    { '<m-->', ' <- ', desc = 'assign' },
    -- { '<m-i>', insert_r_chunk, desc = 'r code chunk' },
    { '<m-m>', ' |>', desc = 'pipe' },
  },
}, { mode = 'i' })

local function toggle_conceal()
  local lvl = vim.o.conceallevel
  if lvl > DefaultConcealLevel then
    vim.o.conceallevel = DefaultConcealLevel
  else
    vim.o.conceallevel = FullConcealLevel
  end
end

local smart_dirs = require 'misc.telescope_repos'

-- normal mode with <leader>
wk.add({
  {
    { '<leader>t', group = '[T]ask' },
    { '<leader>p', group = '[P]andoc' },
    { '<leader>pw', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx'<CR>", desc = '[w]ord' },
    { '<leader>pm', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.md'<CR>", desc = '[m]arkdown' },
    { '<leader>ph', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.html'<CR>", desc = '[h]tml' },
    { '<leader>pl', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.tex'<CR>", desc = '[l]atex' },
    { '<leader>pp', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.pdf' open=0<CR>", desc = '[p]df' },
    { '<leader>pv', "<cmd>TermExec cmd='zathura %:p:r.pdf &' open=0<CR>", desc = '[v]iew' },
    { '<leader>ps', "<cmd>TermExec cmd='python3 /Users/user/repos/scripts/splitter.py %:p:r.md %:p:r.md'<CR>", desc = '[s]plit sentences' },
    { '<leader>pu', "<cmd>TermExec cmd='python3 /Users/user/repos/scripts/unwrapper.py %:p:r.md %:p:r.md'<CR>", desc = '[u]nwrap sentences' },
    { '<leader>pi', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx --resource-path=%:p:h'<CR>", desc = 'convert to docx with [i]mages' },
    {
      '<leader>pb',
      function()
        local file = vim.fn.expand '%:p'
        local output = vim.fn.expand '%:p:r' .. '.docx'
        local bibfile = vim.fn.fnamemodify(file, ':h') .. '/references.bib'
        vim.cmd(
          "TermExec cmd='pandoc "
            .. file
            .. ' -s -o '
            .. output
            .. ' --citeproc --bibliography='
            .. bibfile
            .. " --reference-doc=/Users/user/Documents/reference.docx'"
        )
      end,
      desc = 'convert with .[b]ib file',
    },
    {
      '<leader>pa',
      function()
        local file = vim.fn.expand '%:p'
        local output = vim.fn.expand '%:p:r' .. '.docx'
        local bibfile = vim.fn.fnamemodify(file, ':h') .. '/references.bib'
        local resource_path = vim.fn.expand '%:p:h'

        local cmd = string.format(
          'TermExec cmd=\'pandoc "%s" -s -o "%s" --citeproc --bibliography="%s" --reference-doc="/Users/user/Documents/reference.docx" --resource-path="%s"\'',
          file,
          output,
          bibfile,
          resource_path
        )

        vim.cmd(cmd)
      end,
      desc = 'convert with .[b]ib file and images',
    },
    {
      '<leader>pz',
      "<cmd>TermExec cmd='source /Users/user/venv/bin/activate.fish && "
        .. "pandoc %:p -s -o %:p:r.docx -F /Users/user/repos/public/zotcite/python3/zotref.py --citep'<CR>",
      desc = '[z]otcite export',
    },
    { '<leader>m', group = 'Markdown' },
    { '<leader>mt', '<cmd>MarkdownPreviewToggle<cr>', desc = '[T]oggle Preview' },
    { '<leader>mp', '<cmd>MarkdownPreview<cr>', desc = 'Start [P]review' },
    { '<leader>ms', '<cmd>MarkdownPreviewStop<cr>', desc = '[S]top Preview' },
    { '<leader>a', group = 'anki' },
    { '<leader>c', group = '[c]ode / [c]ell / [c]hunk' },
    {
      '<leader>cu',
      function()
        local file_path = vim.fn.expand '%:p'
        local file_dir = vim.fn.expand '%:p:h'
        vim.notify('Current file (absolute): ' .. file_path, vim.log.levels.INFO)
        vim.notify('Current directory (absolute): ' .. file_dir, vim.log.levels.INFO)
      end,
      desc = 'Print [C]urrent [F]ile/Buffer Directory (Absolute)',
    },
    { '<leader>d', group = '[D]GP' },
    {
      '<leader>df',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report.md'
              end
            end
          end,
        })
      end,
      desc = '[F]ull Report (silent)',
    },
    {
      '<leader>da',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--anki-max', '50', '--functions', 'anki' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-anki.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-anki.md'
              end
            end
          end,
        })
      end,
      desc = '[A]nki Report',
    },
    {
      '<leader>db',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--functions', 'broken' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-broken.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-broken.md'
              end
            end
          end,
        })
      end,
      desc = '[B]roken report',
    },
    {
      '<leader>do',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--functions', 'orphan' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-orphan.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-orphan.md'
              end
            end
          end,
        })
      end,
      desc = '[O]rphan report',
    },
    {
      '<leader>dr',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--functions', 'recent' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-recent.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-recent.md'
              end
            end
          end,
        })
      end,
      desc = '[R]ecent report',
    },
    {
      '<leader>dl',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--functions', 'links' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-links.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-links.md'
              end
            end
          end,
        })
      end,
      desc = '[L]inks report',
    },
    {
      '<leader>ds',
      function()
        vim.fn.jobstart({ 'python3', '/Users/user/repos/scripts/garden-pruning2.py', '--functions', 'suggestions' }, {
          stdout_buffered = true,
          on_stdout = function(_, data)
            if data then
              local file = io.open('prune-report-suggestions.md', 'w')
              if file then
                for _, line in ipairs(data) do
                  file:write(line .. '\n')
                end
                file:close()
                vim.cmd.edit 'prune-report-suggestions.md'
              end
            end
          end,
        })
      end,
      desc = '[S]uggestion report',
    },
    { '<leader>dc', ":lua require'oil.actions'.refresh.callback()<cr>", desc = 'refresh oil' },
    { '<leader>e', group = '[e]dit' },
    { '<leader>f', group = '[f]ind (telescope)' },
    { '<leader>f<space>', '<cmd>Telescope buffers<cr>', desc = '[ ] buffers' },
    { '<leader>fM', '<cmd>Telescope man_pages<cr>', desc = '[M]an pages' },
    { '<leader>fb', '<cmd>Telescope current_buffer_fuzzy_find<cr>', desc = '[b]uffer fuzzy find' },
    { '<leader>fc', '<cmd>Telescope git_commits<cr>', desc = 'git [c]ommits' },
    { '<leader>fd', '<cmd>Telescope buffers<cr>', desc = '[d] buffers' },
    { '<leader>ff', '<cmd>Telescope find_files<cr>', desc = '[f]iles' },
    { '<leader>fg', '<cmd>Telescope live_grep<cr>', desc = '[g]rep' },
    { '<leader>fh', '<cmd>Telescope help_tags<cr>', desc = '[h]elp' },
    { '<leader>fj', '<cmd>Telescope jumplist<cr>', desc = '[j]umplist' },
    { '<leader>fk', '<cmd>Telescope keymaps<cr>', desc = '[k]eymaps' },
    { '<leader>fl', '<cmd>Telescope luasnip<cr>', desc = '[l]uasnip' },
    { '<leader>fm', '<cmd>Telescope marks<cr>', desc = '[m]arks' },
    { '<leader>fq', '<cmd>Telescope quickfix<cr>', desc = '[q]uickfix' },
    {
      '<leader>fs',
      function()
        smart_dirs.smart_cd()
      end,
      desc = '[S]mart directory navigation',
    },
    { '<leader>g', group = '[g]it' },
    { '<leader>gb', group = '[b]lame' },
    { '<leader>gbb', ':GitBlameToggle<cr>', desc = '[b]lame toggle virtual text' },
    { '<leader>gbc', ':GitBlameCopyCommitURL<cr>', desc = '[c]opy' },
    { '<leader>gbo', ':GitBlameOpenCommitURL<cr>', desc = '[o]pen' },
    { '<leader>gc', ':GitConflictRefresh<cr>', desc = '[c]onflict' },
    { '<leader>gd', group = '[d]iff' },
    { '<leader>gdc', ':DiffviewClose<cr>', desc = '[c]lose' },
    { '<leader>gdo', ':DiffviewOpen<cr>', desc = '[o]pen' },
    { '<leader>gs', ':Gitsigns<cr>', desc = 'git [s]igns' },
    { '<leader>cc', ':ZenMode<CR>', desc = 'toggle zenmode' },
    { '<leader>h', group = '[h]elp / [h]ide / debug' },
    { '<leader>hc', toggle_conceal, desc = '[c]onceal toggle' },
    { '<leader>ht', group = '[t]reesitter' },
    { '<leader>htt', vim.treesitter.inspect_tree, desc = 'show [t]ree' },
    { '<leader>i', group = '[i]mage' },
    { '<leader>l', group = '[l]anguage/lsp' },
    { '<leader>la', vim.lsp.buf.code_action, desc = 'code [a]ction' },
    { '<leader>ld', group = '[d]iagnostics' },
    {
      '<leader>ldd',
      function()
        vim.diagnostic.enable(false)
      end,
      desc = '[d]isable',
    },
    { '<leader>lde', vim.diagnostic.enable, desc = '[e]nable' },
    { '<leader>le', vim.diagnostic.open_float, desc = 'diagnostics (show hover [e]rror)' },
    { '<leader>o', group = 'Obsidian' },
    { '<leader>oo', '<cmd>ObsidianOpen<cr>', desc = 'Open note' },
    { '<leader>od', '<cmd>ObsidianDailies -10 0<cr>', desc = 'Daily notes' },
    -- { '<leader>op', '<cmd>ObsidianPasteImg<cr>', desc = 'Paste image' },
    { '<leader>oq', '<cmd>ObsidianQuickSwitch<cr>', desc = 'Quick switch' },
    { '<leader>os', '<cmd>ObsidianSearch<cr>', desc = 'Search' },
    { '<leader>ot', '<cmd>ObsidianTags<cr>', desc = 'Tags' },
    { '<leader>ol', '<cmd>ObsidianLinks<cr>', desc = 'Links' },
    { '<leader>ob', '<cmd>ObsidianBacklinks<cr>', desc = 'Backlinks' },
    -- { '<leader>om', '<cmd>ObsidianTemplate<cr>', desc = 'Template' },
    { '<leader>or', '<cmd>ObsidianRename<cr>', desc = 'Rename' },
    { '<leader>oc', '<cmd>ObsidianTOC<cr>', desc = 'Contents (TOC)' },
    {
      '<leader>ow',
      function()
        local Note = require 'obsidian.note'
        ---@type obsidian.Client
        local client = require('obsidian').get_client()
        assert(client)
        local picker = client:picker()
        if not picker then
          client.log.err 'No picker configured'
          return
        end
        ---@param dt number
        ---@return obsidian.Path
        local function weekly_note_path(dt)
          return client.dir / os.date('04-projects/weekly/weekly-review-%Y-%m-%d.md', dt)
        end
        ---@param dt number
        ---@return string
        local function weekly_alias(dt)
          local alias = os.date('Week of %A %B %d, %Y', dt)
          assert(type(alias) == 'string')
          return alias
        end
        local day_of_week = os.date '%A'
        assert(type(day_of_week) == 'string')
        ---@type integer
        local offset_start
        if day_of_week == 'Sunday' then
          offset_start = 1
        elseif day_of_week == 'Monday' then
          offset_start = 0
        elseif day_of_week == 'Tuesday' then
          offset_start = -1
        elseif day_of_week == 'Wednesday' then
          offset_start = -2
        elseif day_of_week == 'Thursday' then
          offset_start = -3
        elseif day_of_week == 'Friday' then
          offset_start = -4
        elseif day_of_week == 'Saturday' then
          offset_start = 2
        end
        assert(offset_start)
        local current_week_dt = os.time() + (offset_start * 3600 * 24)
        ---@type obsidian.PickerEntry
        local weeklies = {}
        for week_offset = 1, -2, -1 do
          local week_dt = current_week_dt + (week_offset * 3600 * 24 * 7)
          local week_alias = weekly_alias(week_dt)
          local week_display = week_alias
          local path = weekly_note_path(week_dt)
          if week_offset == 0 then
            week_display = week_display .. ' @current'
          elseif week_offset == 1 then
            week_display = week_display .. ' @next'
          elseif week_offset == -1 then
            week_display = week_display .. ' @last'
          end
          if not path:is_file() then
            week_display = week_display .. ' ➡️ create'
          end
          weeklies[#weeklies + 1] = {
            value = week_dt,
            display = week_display,
            ordinal = week_display,
            filename = tostring(path),
          }
        end

        -- Define the template with explicit double line breaks between sections
        local template = [[
## Progress Review (25 minutes)
- Which projects are currently active?
- Identify any projects on hold and why
- What did you work on this week?
- For each active project:
    - What specific tasks or milestones did you complete?
    - What blockers or challenges did you encounter?


## Next Week Planning (25 minutes)
- What are your 1-3 most important goals for next week?
- Which projects need the most attention right now?
- What are the specific deliverables or milestones you're targeting?
- When are your focused work blocks?


## Reflection & Adjustment (10 minutes)
- What worked well?
- What needs to change?
]]

        -- This function will insert the template into the note
        local function insert_weekly_template(note)
          -- Only insert template if the note is new or doesn't already have the template
          if note and note.content and not note.content:find '## Progress Review' then
            -- If the note has content, add a newline separator
            if #note.content > 0 and not note.content:match '\n$' then
              note.content = note.content .. '\n\n'
            end

            note.content = note.content .. template
            note:save()
          end

          return note
        end

        picker:pick(weeklies, {
          prompt_title = 'Weeklies',
          callback = function(dt)
            local path = weekly_note_path(dt)
            ---@type obsidian.Note
            local note
            if path:is_file() then
              note = Note.from_file(path)
            else
              note = client:create_note {
                id = path.name,
                dir = path:parent(),
                title = weekly_alias(dt),
                tags = { 'weekly-notes' },
              }
              -- For new notes, insert the template right away
              note = insert_weekly_template(note)
            end

            -- Open the note whether it's new or existing
            client:open_note(note)

            -- For existing notes, check if we need to add the template
            -- This will run after opening the note
            if path:is_file() then
              vim.defer_fn(function()
                -- Wait a bit for the buffer to load
                local bufnr = vim.api.nvim_get_current_buf()
                local content = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), '\n')

                -- Check if template is already in the buffer
                if not content:find '## Progress Review' then
                  -- Split the template into lines, preserving empty lines
                  local lines = {}
                  for line in (template .. '\n'):gmatch '([^\n]*)\n' do
                    table.insert(lines, line)
                  end

                  -- Add newlines if needed
                  local last_line = vim.api.nvim_buf_line_count(bufnr)
                  local last_line_content = vim.api.nvim_buf_get_lines(bufnr, last_line - 1, last_line, false)[1]
                  if last_line_content and #last_line_content > 0 then
                    vim.api.nvim_buf_set_lines(bufnr, last_line, last_line, false, { '', '' })
                    last_line = last_line + 2
                  end

                  -- Insert template at end
                  vim.api.nvim_buf_set_lines(bufnr, last_line, last_line, false, lines)

                  -- Save the buffer
                  vim.cmd 'w'
                end
              end, 100) -- 100ms delay to ensure buffer is loaded
            end
          end,
        })
      end,
      desc = 'Weekly Review',
    },
    {
      mode = { 'v' },
      -- { "<leader>o", group = "Obsidian" },
      {
        '<leader>oe',
        function()
          local title = vim.fn.input { prompt = 'Enter title (optional): ' }
          vim.cmd('ObsidianExtractNote ' .. title)
        end,
        desc = 'Extract text into new note',
      },
      {
        '<leader>ol',
        function()
          vim.cmd 'ObsidianLink'
        end,
        desc = 'Link text to an existing note',
      },
      {
        '<leader>on',
        function()
          vim.cmd 'ObsidianLinkNew'
        end,
        desc = 'Link text to a new note',
      },
      {
        '<leader>ot',
        function()
          vim.cmd 'ObsidianTags'
        end,
        desc = 'Tags',
      },
    },
    { '<leader>v', group = '[v]im' },
    { '<leader>vc', ':Telescope colorscheme<cr>', desc = '[c]olortheme' },
    { '<leader>vh', ':execute "h " . expand("<cword>")<cr>', desc = 'vim [h]elp for current word' },
    { '<leader>vl', ':Lazy<cr>', desc = '[l]azy package manager' },
    { '<leader>vm', ':Mason<cr>', desc = '[m]ason software installer' },
    { '<leader>vs', ':e $MYVIMRC | :cd %:p:h | split . | wincmd k<cr>', desc = '[s]ettings, edit vimrc' },
    { '<leader>vt', toggle_light_dark_theme, desc = '[t]oggle light/dark theme' },
    { '<leader>x', group = 'e[x]ecute' },
    { '<leader>xx', ':w<cr>:source %<cr>', desc = '[x] source %' },
  },
}, { mode = 'n' })

vim.api.nvim_set_keymap('i', '<C-k>', '<nop>', { noremap = true, silent = true })

vim.api.nvim_set_keymap('n', 'zz', ':Alpha<CR>', { noremap = true, silent = true })

-- Helper function to get the word under the cursor and escape it for regex
-- Define helper function only ONCE
local function get_escaped_cword()
  local word = vim.fn.expand '<cword>'
  -- Escape characters that have special meaning in Vim's regex
  -- Using the same escaping as you had: [[\/.*$^]]
  local escaped_word = vim.fn.escape(word, [[\/.*$^]])
  return escaped_word
end

-- Single, unified function for setting up the replacement prompt
local function setup_cword_replace_prompt(confirm)
  local escaped_word = get_escaped_cword()
  if escaped_word == '' then
    vim.notify('No word under cursor', vim.log.levels.WARN)
    return
  end

  -- Determine command flags based on the 'confirm' argument
  -- This now correctly uses the passed boolean value
  local cmd_flags = confirm and 'gci' or 'gI' -- gci = global, confirm, ignorecase | gI = global, Ignorecase

  -- Construct substitute command with an EMPTY replacement part
  -- Format: :%s/\<word\>//flags
  local cmd = string.format('%%s/\\<%s\\>//%s', escaped_word, cmd_flags)

  -- Use feedkeys to place the command on the command line without executing
  vim.fn.feedkeys(':' .. cmd, 'nt')

  -- Calculate how many times to press <Left> to position the cursor
  local num_left_presses = string.len(cmd_flags) + 1
  local left_keys_str = string.rep('<Left>', num_left_presses)

  -- Use nvim_feedkeys to simulate the <Left> presses
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(left_keys_str, true, false, true), 'n', false)
end

 -- disable_obsidian_frontmatter: true
function ToggleObsidianFrontmatter()
  -- Get the current client instance
  local obsidian = require 'obsidian'
  local client = obsidian.get_client()
  if not client then
    vim.notify('No active Obsidian client found', vim.log.levels.ERROR)
    return
  end

  -- Get the current note
  local current_note = client:current_note()
  if not current_note then
    vim.notify('No active note found', vim.log.levels.ERROR)
    return
  end

  -- Check if the current note has frontmatter that disables obsidian frontmatter management
  local disable_for_note = false
  if current_note.metadata and current_note.metadata.disable_obsidian_frontmatter then
    disable_for_note = current_note.metadata.disable_obsidian_frontmatter
  end

  -- Get the current configuration
  local current_config = client.opts
  
  -- Determine the new state based on note-specific setting or toggle global setting
  local new_state
  if disable_for_note then
    -- If note specifically disables it, ensure it's disabled
    new_state = true
    vim.notify('Frontmatter management disabled by note setting', vim.log.levels.INFO)
  else
    -- Toggle the global disable_frontmatter option
    new_state = not current_config.disable_frontmatter
  end
  
  current_config.disable_frontmatter = new_state
  
  -- Re-setup with the modified config
  obsidian.setup(current_config)
  
  -- Notify the user (only if we actually toggled, not if forced by note setting)
  if not disable_for_note then
    local state = current_config.disable_frontmatter and 'disabled' or 'enabled'
    vim.notify('Obsidian frontmatter management ' .. state, vim.log.levels.INFO)
  end
end

-- Alternative function that only checks frontmatter setting without toggling
function CheckAndApplyObsidianFrontmatterSetting()
  local obsidian = require 'obsidian'
  local client = obsidian.get_client()
  if not client then
    return
  end

  local current_note = client:current_note()
  if not current_note then
    return
  end

  -- Check if the current note has frontmatter that disables obsidian frontmatter management
  if current_note.metadata and current_note.metadata.disable_obsidian_frontmatter then
    local current_config = client.opts
    current_config.disable_frontmatter = current_note.metadata.disable_obsidian_frontmatter
    obsidian.setup(current_config)
  end
end

wk.add({
  { '<leader>u', group = '[U]tilities' },
  {
    '<leader>us',
    -- Use an anonymous function to call the unified function with confirm = false
    function()
      setup_cword_replace_prompt(false)
    end,
    desc = 'Global Replace cword (No Confirm)', -- Updated description for clarity
  },
  {
    '<leader>uc',
    -- Use an anonymous function to call the unified function with confirm = true
    function()
      setup_cword_replace_prompt(true)
    end,
    desc = 'Global Replace cword (Confirm)', -- Updated description for clarity
  },
  { '<leader>of', ToggleObsidianFrontmatter, desc = '[T]oggle Obsidian Frontmatter Off/On' },
}, { mode = 'n', silent = true })

-- set keybinds for both INSERT and VISUAL.
vim.api.nvim_set_keymap('i', '<C-n>', '<Plug>luasnip-next-choice', {})
vim.api.nvim_set_keymap('s', '<C-n>', '<Plug>luasnip-next-choice', {})
vim.api.nvim_set_keymap('i', '<C-p>', '<Plug>luasnip-prev-choice', {})
vim.api.nvim_set_keymap('s', '<C-p>', '<Plug>luasnip-prev-choice', {})

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'oil',
  callback = function(event)
    vim.keymap.set('n', 'C-r', function()
      require('oil.actions').refresh.callback()
    end, { desc = 'refresh oil', buffer = event.buf })
  end,
})

-- Iterate through incomplete tasks in telescope
-- You can confirm in your teminal lamw25wmal with:
-- rg "^\s*-\s\[ \]" test-markdown.md
vim.keymap.set('n', '<leader>tt', function()
  require('telescope.builtin').grep_string(require('telescope.themes').get_ivy {
    prompt_title = 'Incomplete Tasks',
    -- search = "- \\[ \\]", -- Fixed search term for tasks
    -- search = "^- \\[ \\]", -- Ensure "- [ ]" is at the beginning of the line
    search = '^\\s*- \\[ \\]', -- also match blank spaces at the beginning
    search_dirs = { vim.fn.getcwd() }, -- Restrict search to the current working directory
    use_regex = true, -- Enable regex for the search term
    initial_mode = 'normal', -- Start in normal mode
    layout_config = {
      preview_width = 0.5, -- Adjust preview width
    },
    additional_args = function()
      return { '--no-ignore' } -- Include files ignored by .gitignore
    end,
  })
end, { desc = '[P]Search for incomplete tasks' })

-- Iterate throuth completed tasks in telescope lamw25wmal
vim.keymap.set('n', '<leader>tc', function()
  require('telescope.builtin').grep_string(require('telescope.themes').get_ivy {
    prompt_title = 'Completed Tasks',
    -- search = [[- \[x\] `done:]], -- Regex to match the text "`- [x] `done:"
    -- search = "^- \\[x\\] `done:", -- Matches lines starting with "- [x] `done:"
    -- search = '^\\s*- \\[x\\] `done:', -- also match blank spaces at the beginning
    search = '^\\s*- \\[x\\] ',
    search_dirs = { vim.fn.getcwd() }, -- Restrict search to the current working directory
    use_regex = true, -- Enable regex for the search term
    initial_mode = 'normal', -- Start in normal mode
    layout_config = {
      preview_width = 0.5, -- Adjust preview width
    },
    additional_args = function()
      return { '--no-ignore' } -- Include files ignored by .gitignore
    end,
  })
end, { desc = '[P]Search for completed tasks' })
