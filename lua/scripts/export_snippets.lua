local M = {}
-- run with :lua require('snippet_export').run()

local function expand(path)
  return vim.fs.normalize(vim.fn.expand(path))
end

local function default_targets()
  local base = expand '~/Library/Application Support/Positron/User/snippets'
  return {
    markdown = base .. '/markdown.json',
    quarto = base .. '/quarto.json',
    r = base .. '/r.json',
  }
end

local function ensure_parent(path)
  local parent = vim.fs.dirname(path)
  if parent and parent ~= '' then
    vim.fn.mkdir(parent, 'p')
  end
end

local function read_json(path)
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return {}
  end
  local ok, content = pcall(vim.fn.readfile, path)
  if not ok or not content or vim.tbl_isempty(content) then
    return {}
  end
  local data = table.concat(content, '\n')
  local ok_decode, decoded = pcall(vim.json.decode, data)
  if ok_decode and type(decoded) == 'table' then
    return decoded
  end
  return {}
end

local function encode_json(data)
  local ok, encoded = pcall(vim.json.encode, data, { indent = true })
  if ok then
    return encoded
  end
  return vim.json.encode(data)
end

local function backup_file(path)
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return
  end
  local backup_path = string.format('%s.%s.bak', path, os.date '!%Y%m%d%H%M%S')
  pcall(vim.fn.writefile, vim.fn.readfile(path), backup_path)
end

local function write_json(path, data)
  ensure_parent(path)
  backup_file(path)
  local encoded = encode_json(data)
  vim.fn.writefile(vim.split(encoded, '\n', { plain = true }), path)
end

local function ensure_luasnip_loaded(snippet_root)
  local ok = pcall(require, 'luasnip')
  if not ok then
    error 'LuaSnip is required to export snippets'
  end
  snippet_root = snippet_root or (vim.fn.stdpath 'config' .. '/LuaSnip')
  require('luasnip.loaders.from_lua').load { paths = snippet_root }
end

local function stringify(value)
  if type(value) == 'string' then
    return value
  end
  if type(value) == 'table' then
    return table.concat(value, ' ')
  end
  return nil
end

local function snippet_body(snippet)
  local ok, docstring = pcall(snippet.get_docstring, snippet)
  if not ok or not docstring then
    return nil
  end
  if type(docstring) == 'string' then
    return vim.split(docstring, '\n', { plain = true })
  end
  return docstring
end

local function snippet_prefix(snippet)
  return snippet.trigger or snippet.trig or snippet.name
end

local function snippet_key(ft, snippet, idx)
  return stringify(snippet.name)
    or stringify(snippet.description)
    or snippet_prefix(snippet)
    or string.format('%s_snippet_%d', ft, idx)
end

local function collect_snippets(ft)
  local ls = require 'luasnip'
  local result = {}

  local function extend(kind)
    local list = ls.get_snippets(ft, kind) or {}
    for _, snip in ipairs(list) do
      table.insert(result, snip)
    end
  end

  extend(nil)
  extend { type = 'autosnippets' }

  return result
end

local function export_for_filetype(ft, path, opts)
  opts = opts or {}
  local snippets = collect_snippets(ft)
  local existing = read_json(path)
  local added, skipped = 0, 0

  for idx, snippet in ipairs(snippets) do
    if snippet.regTrig then
      skipped = skipped + 1
    else
      local body = snippet_body(snippet)
      local prefix = snippet_prefix(snippet)
      if body and prefix then
        local key = snippet_key(ft, snippet, idx)
        existing[key] = {
          prefix = prefix,
          body = body,
          description = stringify(snippet.description) or stringify(snippet.name) or prefix,
        }
        added = added + 1
      else
        skipped = skipped + 1
      end
    end
  end

  write_json(path, existing)
  return added, skipped
end

function M.run(opts)
  opts = opts or {}
  ensure_luasnip_loaded(opts.snippet_root)

  local targets = opts.targets or default_targets()
  local summary = {}

  for ft, path in pairs(targets) do
    local ok, added, skipped = pcall(export_for_filetype, ft, path, opts)
    if ok then
      table.insert(summary, string.format('%s → %s (added %d, skipped %d)', ft, path, added, skipped))
    else
      table.insert(summary, string.format('%s → %s (error: %s)', ft, path, added))
    end
  end

  local message = table.concat(summary, '\n')
  if opts.silent then
    print(message)
  else
    vim.notify(message, vim.log.levels.INFO)
  end
end

return M
