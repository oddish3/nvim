local M = {}

_G.augroup = function(name)
  return vim.api.nvim_create_augroup(('simple_%s'):format(name), { clear = true })
end
local g = vim.g

-- restore cursour to last location
vim.api.nvim_create_autocmd('BufReadPost', {
  group = augroup 'last_loc',
  callback = function(event)
    local exclude = { 'gitcommit' }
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
vim.api.nvim_create_autocmd({ 'FocusGained', 'TermClose', 'TermLeave' }, {
  group = augroup 'checktime',
  callback = function()
    if vim.o.buftype ~= 'nofile' then
      -- Schedule checktime to run safely after current event loop
      vim.schedule(function()
        vim.cmd 'checktime'
      end)
    end
  end,
})

-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup 'highlight_yank',
  pattern = '*',
  callback = function()
    vim.hl.on_yank { higroup = 'IncSearch' }
  end,
})

-- highlight URL
if g.enable_highlighturl then
  local highlighturl_group = augroup 'highlighturl'
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = highlighturl_group,
    callback = function()
      hi('HighlightURL', { default = true, underline = true })
    end,
  })
  vim.api.nvim_create_autocmd({ 'VimEnter', 'FileType', 'BufEnter', 'WinEnter' }, {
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

_G.VAULTS = {
  { root = vim.fn.expand '~' .. '/repos/quartz/content' },
}

vim.api.nvim_create_autocmd({ 'BufWritePre' }, {
  group = augroup 'markdown_frontmatter',
  pattern = '*.md',
  callback = function(ev)
    if not vim.g.markdown_frontmatter then
      return
    end
    local buf = ev.buf
    local filename = vim.fs.basename(ev.match)
    local id = filename:gsub('%.md$', '')
    local buf_dir = vim.fs.dirname(ev.match)
    -- Detect if file belongs to a vault
    local is_vault_note = false
    local matching_root = nil
    for _, vault in ipairs(VAULTS or {}) do
      if buf_dir:sub(1, #vault.root) == vault.root then
        is_vault_note = true
        matching_root = vault.root
        break
      end
    end
    if not matching_root then
      return
    end
    local is_tag_note = ev.match:find(matching_root .. '/tags/') ~= nil

    -- Extract folder as tag (second-level folder only)
    local folder_tag = nil
    if #buf_dir > #matching_root then
      local relative_path = buf_dir:sub(#matching_root + 2) -- +2 to skip the trailing slash
      -- Get the second folder in the path
      local first_folder, second_folder = relative_path:match '^([^/]+)/([^/]+)'
      if second_folder then
        folder_tag = second_folder
      end
    end

    -- Read file lines
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    -- Find existing YAML frontmatter
    local fm_start, fm_end
    if lines[1] and lines[1]:match '^---%s*$' then
      fm_start = 1
      for i = 2, #lines do
        if lines[i]:match '^---%s*$' then
          fm_end = i
          break
        end
      end
    end
    local existing = {}
    if fm_start and fm_end and fm_end > fm_start + 1 then
      local yaml_body = table.concat(vim.list_slice(lines, fm_start + 1, fm_end - 1), '\n')
      local json_str = vim.fn.system({ 'yq', 'eval', '-o=json', '-' }, yaml_body)
      local ok, parsed = pcall(vim.fn.json_decode, json_str)
      if ok and type(parsed) == 'table' then
        existing = parsed
      end
    end
    -- Get file modification time
    local file_info = vim.loop.fs_stat(ev.match)
    local current_time = (file_info and file_info.mtime and file_info.mtime.sec) or os.time()
    -- Normalised title: replace hyphens with spaces and capitalise words
    local normalized_title = id:gsub('-', ' '):gsub("(%a)([%w_']*)", function(first, rest)
      return first:upper() .. rest:lower()
    end)
    local is_new_note = not (existing and existing.date)
    -- Determine tags
    local tags
    if is_new_note then
      tags = (existing.tags and #existing.tags > 0) and existing.tags or { 'seed' }
    else
      tags = existing.tags or {}
    end

    -- Add folder tag if it exists and isn't already in tags
    if folder_tag then
      local has_folder_tag = false
      for _, tag in ipairs(tags) do
        if tag == folder_tag then
          has_folder_tag = true
          break
        end
      end
      if not has_folder_tag then
        table.insert(tags, folder_tag)
      end
    end

    -- Build default metadata
    local defaults = {
      id = id,
      title = normalized_title,
      tags = tags,
      publish = false,
      bibliography = '/Users/user/repos/quartz/content/bib.bib',
    }
    -- Merge in user metadata (without overwriting nested tables)
    for k, v in pairs(existing) do
      if k ~= 'date' and k ~= 'Last Date' then
        if type(v) == 'table' then
          defaults[k] = vim.deepcopy(v)
        else
          defaults[k] = v
        end
      end
    end
    -- Handle date fields
    if is_new_note then
      defaults.date = os.date('%Y-%m-%dT%H:%M:%S', current_time)
    else
      defaults.date = existing.date
    end
    defaults['Last Date'] = os.date('%Y-%m-%dT%H:%M:%S', current_time)
    -- Optional modified timestamp for vault notes
    if is_vault_note and not is_tag_note then
      local raw_offset = os.date '%z'
      local tz = string.format('%s%s:%s', raw_offset:sub(1, 1), raw_offset:sub(2, 3), raw_offset:sub(4, 5))
      defaults.modified = os.date '%Y-%m-%d %H:%M:%S' .. ' GMT' .. tz
    end
    -- YAML encoder
    local function encode_yaml(tbl)
      local json = vim.fn.json_encode(tbl)
      local yaml_str = vim.fn.system({ 'yq', 'eval', '-P', '-p=json', '-' }, json)
      local results = {}
      for line in yaml_str:gmatch '[^\r\n]+' do
        table.insert(results, line)
      end
      return results
    end
    local new_fm = { '---' }
    vim.list_extend(new_fm, encode_yaml(defaults))
    table.insert(new_fm, '---')
    -- Replace or insert frontmatter
    if fm_start and fm_end then
      vim.api.nvim_buf_set_lines(buf, fm_start - 1, fm_end, false, new_fm)
    else
      vim.api.nvim_buf_set_lines(buf, 0, 0, false, vim.list_extend(new_fm, { '' }))
    end
  end,
})

return M
