local M = {}
local ns = vim.api.nvim_create_namespace("LightFooter")
local group

local function is_markdown(buf)
  return vim.bo[buf].filetype == "markdown"
end

local function count_props(lines)
  local in_frontmatter = lines[1] == "---"
  if not in_frontmatter then
    return 0
  end
  local props = 0
  for i = 2, #lines do
    local line = lines[i]
    if line == "---" or line == "" then
      break
    end
    if line:match("^%s*[%w_%-]+%s*:") then
      props = props + 1
    end
  end
  return props
end

local function get_backlinks(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local content = table.concat(lines, "\n")
  
  local backlink_count = 0
  for _ in content:gmatch("%[%[[^%]]+%]%]") do
    backlink_count = backlink_count + 1
  end
  
  return backlink_count
end

local function compute_stats(buf)
  local wc = vim.fn.wordcount()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, true)
  local chars = 0
  for _, line in ipairs(lines) do
    chars = chars + #line
  end
  return {
    words = wc.words or 0,
    chars = chars,
    lines = #lines,
    props = count_props(lines),
    backlinks = get_backlinks(buf),
  }
end

local function render(buf)
  if not vim.api.nvim_buf_is_valid(buf) or not is_markdown(buf) then
    return
  end
  
  local stats = compute_stats(buf)
  local text = ("backlinks %d words %d  chars %d"):format(
    stats.backlinks,
    stats.words,
    stats.chars
  )
  
  local separator = string.rep("─", vim.fn.strwidth(text))
  local hl_group = "Comment"
  
  local footer_separator = { { separator, hl_group } }
  local footer_contents = { { text, hl_group } }
  local footer_chunks = { footer_separator, footer_contents }
  
  -- Find the last non-empty line instead of just using line count
  local total_lines = vim.api.nvim_buf_line_count(buf)
  local last_non_empty = total_lines
  
  for i = total_lines, 1, -1 do
    local line = vim.api.nvim_buf_get_lines(buf, i - 1, i, false)[1]
    if line ~= "" then
      last_non_empty = i
      break
    end
  end
  
  local row = math.max(last_non_empty - 1, 0)
  
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
    virt_lines = footer_chunks,
    virt_lines_above = false,
  })
end
function M.setup()
  -- group = vim.api.nvim_create_augroup("LightFooter", { clear = true })
  -- vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "CursorHoldI", "BufWritePost" }, {
  --   group = group,
  --   pattern = "*.md",
  --   callback = function(ev)
  --     render(ev.buf)
  --   end,
  -- })
  -- vim.api.nvim_create_autocmd("BufUnload", {
  --   group = group,
  --   pattern = "*.md",
  --   callback = function(ev)
  --     vim.api.nvim_buf_clear_namespace(ev.buf, ns, 0, -1)
  --   end,
  -- })
end

return M
