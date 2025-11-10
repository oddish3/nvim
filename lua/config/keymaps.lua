local map = vim.keymap.set
local opts = { noremap = true, silent = true }

map('n', '<leader>ww', '<cmd>write<cr>', vim.tbl_extend('force', opts, { desc = 'Save current buffer' }))
map('n', '<leader>qq', '<cmd>wqa!<cr>', vim.tbl_extend('force', opts, { desc = 'editor: write quit all' }))

local wk = require 'which-key'

wk.add {
  { '<esc>', '<cmd>noh<cr>', desc = 'remove search highlight' },
  -- telescope
  { '<leader>f', group = '[f]ind (telescope)' },
  { '<leader>f<space>', '<cmd>Telescope buffers<cr>', desc = '[ ] buffers' },
  { '<leader>ff', '<cmd>Telescope find_files<cr>', desc = '[f]iles' },
  { '<leader>fg', '<cmd>Telescope live_grep<cr>', desc = '[g]rep' },
  { '<leader>fk', '<cmd>Telescope keymaps<cr>', desc = '[k]eymaps' },
  { '<leader>fl', '<cmd>Telescope luasnip<cr>', desc = '[l]uasnip' },
  { '<leader>fz', '<cmd>Telescope zotero<cr>', desc = '[z]otero' }, 
  { '<leader>fZ', '<cmd>Telescope zotero zotero_notes<cr>', desc = '[Z]otero Note' },

  -- PROJECTS module
  { '<leader>p', group = 'Projects' },
  { '<leader>pp', ':Project<cr>', desc = '[P]roject list / switch' },
  { '<leader>pd', ':Deadlines<cr>', desc = 'View [D]eadlines' },
  { '<leader>pm', ':Meet<cr>', desc = 'Add [M]eeting note' },
  { '<leader>pt', ':Todo<cr>', desc = 'Open [T]odo list' },
  { '<leader>pT', ':Task<cr>', desc = 'Add new [T]ask' },
  { '<leader>pn', ':MeetingTodos<cr>', desc = 'Appe[n]d meeting todos' },
  { '<leader>pc', ':Code<cr>', desc = 'Open in [c]ode' },
  { '<leader>po', ':Data<cr>', desc = 'Open [O]ther (secondary dir)' },
  { '<leader>pz', ':Log<cr>', desc = 'Monthly [Z] log' },
  { '<leader>pC', ':OpenLink!<cr>', desc = 'Open link in [C]ode' },
  { '<leader>pb', ':LinkCode<cr>', desc = 'create link + open code' },


  -- obsidian
  { '<leader>o', group = 'Obsidian' },
  -- { '<leader>ot', ':e /Users/user/repos/quartz/content<cr>', desc = 'obsidian [t]odo' },
  { '<leader>oo', ':Obsidian open<cr>', desc = 'Open note' },
  { '<leader>on', ':Obsidian new<cr>', desc = 'Obsidian new note' },
  { '<leader>of', ':Obsidian follow_link<cr>', desc = 'Obsidian follow link' },
  { '<leader>od', ':Obsidian dailies -10 0<cr>', desc = 'Daily notes' },
  { '<leader>oq', ':Obsidian quick_switch<cr>', desc = 'Quick switch' },
  { '<leader>os', ':Obsidian search<cr>', desc = 'Search' },
  { '<leader>ot', ':Obsidian tags<cr>', desc = 'Tags' },
  { '<leader>ol', ':Obsidian links<cr>', desc = 'Links' },
  { '<leader>ob', ':Obsidian backlinks<cr>', desc = 'Backlinks' },
  { '<leader>or', ':Obsidian rename<cr>', desc = 'Rename' },
  { '<leader>oc', ':Obsidian toc<cr>', desc = 'Contents (TOC)' },
  {
    '<leader>ow',
    function()
      -- Check for the global 'Obsidian' object.
      if not Obsidian or not Obsidian.dir then
        print 'Error: Global "Obsidian" object not available. Is obsidian.nvim loaded?'
        return
      end

      local Path = require 'obsidian.path'
      local Note = require 'obsidian.note'
      local pickers = require 'telescope.pickers'
      local finders = require 'telescope.finders'
      local conf = require('telescope.config').values
      local actions = require 'telescope.actions'
      local action_state = require 'telescope.actions.state'

      ---@param dt number
      ---@return obsidian.Path
      local function weekly_note_path(dt)
        return Obsidian.dir / os.date('04-projects/0-weekly/weekly-review-%Y-%m-%d.md', dt)
      end

      ---@param dt number
      ---@return string
      local function weekly_alias(dt)
        return os.date('weekly-review %A %B %d, %Y', dt)
      end

      -- compute day of "weekly note" (Friday)
      local day_of_week = os.date '%A'
      local offset = ({
        Friday = 0,
        Saturday = -1,
        Sunday = -2,
        Monday = 4,
        Tuesday = 3,
        Wednesday = 2,
        Thursday = 1,
      })[day_of_week] or 0
      local current_week_dt = os.time() + (offset * 86400)

      local weeklies = {}
      -- Loop from 1 to -1 (next, current, last)
      for week_offset = 1, -1, -1 do
        local week_dt = current_week_dt + (week_offset * 604800)
        local path = weekly_note_path(week_dt)
        local alias = weekly_alias(week_dt)
        local display = alias

        if week_offset == 0 then
          display = display .. ' @current'
        elseif week_offset == 1 then
          display = display .. ' @next'
        elseif week_offset == -1 then
          display = display .. ' @last'
        end

        if not path:is_file() then
          display = display .. ' ➡️ create'
        end

        table.insert(weeklies, { dt = week_dt, display = display, path = path })
      end

      pickers
        .new({}, {
          prompt_title = 'Weekly Review',
          finder = finders.new_table {
            results = weeklies,
            entry_maker = function(entry)
              return {
                value = entry.dt,
                display = entry.display,
                ordinal = entry.display,
                path = entry.path,
              }
            end,
          },
          sorter = conf.generic_sorter {},
          attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
              local selection = action_state.get_selected_entry()
              actions.close(prompt_bufnr)

              local obs_dir = Obsidian.dir
              local dt = selection.value
              local path = weekly_note_path(dt)

              -- This logic is still correct and valuable:
              -- It creates the note file with the right alias and tags if it doesn't exist.
              if not path:is_file() then
                local note = Note.new(Obsidian, weekly_alias(dt), { 'weekly-notes' }, path)
                note:save(nil, obs_dir)
              end

              -- *** THE FIX ***
              -- Instead of the failing `Obsidian:open_note(note)`...
              -- We replicate your '<leader>ot' keymap and just use vim.cmd('e ...')
              --
              -- 1. Convert the 'obsidian.Path' object to a plain string.
              local path_str = tostring(path)
              -- 2. Use vim.fn.fnameescape to handle spaces or special characters in the path.
              -- 3. Execute the ':e' command.
              vim.cmd('e ' .. vim.fn.fnameescape(path_str))
            end)
            return true
          end,
        })
        :find()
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
        vim.cmd('Obsidian ExtractNote ' .. title)
      end,
      desc = 'Extract text into new note',
    },
  },
  -- pandoc
  { '<leader>pa', group = '[P]andoc' },
  { '<leader>paw', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx'<CR>", desc = '[w]ord' },
  { '<leader>pam', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.md'<CR>", desc = '[m]arkdown' },
  { '<leader>pah', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.html'<CR>", desc = '[h]tml' },
  { '<leader>pal', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.tex'<CR>", desc = '[l]atex' },
  { '<leader>pap', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.pdf' open=0<CR>", desc = '[p]df' },
  { '<leader>pav', "<cmd>TermExec cmd='zathura %:p:r.pdf &' open=0<CR>", desc = '[v]iew' },
  { '<leader>pas', "<cmd>TermExec cmd='python3 /Users/user/repos/scripts/splitter.py %:p:r.md %:p:r.md'<CR>", desc = '[s]plit sentences' },
  { '<leader>pau', "<cmd>TermExec cmd='python3 /Users/user/repos/scripts/unwrapper.py %:p:r.md %:p:r.md'<CR>", desc = '[u]nwrap sentences' },
  { '<leader>pai', "<cmd>TermExec cmd='pandoc %:p -o %:p:r.docx --resource-path=%:p:h'<CR>", desc = 'convert to docx with [i]mages' },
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
}

-- Git integration
-- map('n', '<leader>gg', '<cmd>Neogit<cr>', vim.tbl_extend('force', opts, { desc = 'Open Neogit' }))

vim.api.nvim_set_keymap('n', 'zz', ':Alpha<CR>', { noremap = true, silent = true })

local function pandoc_convert(include_images)
  local file = vim.fn.expand '%:p'
  local output = vim.fn.expand '%:p:r' .. '.docx'
  local bibfile = vim.fn.fnamemodify(file, ':h') .. '/references.bib'

  local cmd =
    string.format('pandoc "%s" -s -o "%s" --citeproc --bibliography="%s" --reference-doc="/Users/user/Documents/reference.docx"', file, output, bibfile)

  if include_images then
    local resource_path = vim.fn.expand '%:p:h'
    cmd = cmd .. string.format(' --resource-path="%s"', resource_path)
  end

  vim.cmd(string.format("TermExec cmd='%s'", cmd))
end

wk.add {
  {
    '<leader>pab',
    function()
      pandoc_convert(false)
    end,
    desc = 'convert with .[b]ib file',
  },
  {
    '<leader>paa',
    function()
      pandoc_convert(true)
    end,
    desc = 'convert with .[b]ib file and images',
  },
}

-- Add undo break-points
map('i', ',', ',<c-g>u')
map('i', '.', '.<c-g>u')
map('i', ';', ';<c-g>u')

vim.keymap.set('n', '>', '>>', { desc = 'Indent current line' })
vim.keymap.set('n', '<', '<<', { desc = 'Indent current line' })
