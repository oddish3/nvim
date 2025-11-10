local M = {}

-- Lazy-load the plugin on first use instead of at module load time
local latex_snippets = nil
local latex_snippets_loaded = false

local function ensure_latex_snippets()
  if not latex_snippets_loaded then
    local ok, result = pcall(require, 'luasnip-latex-snippets')
    if ok then
      latex_snippets = result
    end
    latex_snippets_loaded = true
  end
  return latex_snippets
end

-- Define utility functions
function M.in_mathzone()
  local ls = ensure_latex_snippets()
  if ls and type(ls) == 'table' and ls.is_in_math then
    return ls.is_in_math()
  end
  return false -- Default if plugin not available
end

function M.not_in_mathzone()
  return not M.in_mathzone()
end

function M.in_code_block()
  local ls = ensure_latex_snippets()
  if ls and type(ls) == 'table' and ls.is_in_code_block then
    return ls.is_in_code_block()
  end
  return false
end

function M.not_in_code_block()
  return not M.in_code_block()
end

-- More helper functions can be added here
return M
