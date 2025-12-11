local M = {}

local cmp_enabled = {
  state = nil, -- nil means default enabled, true = enabled, false = disabled
  default = nil,
}

local function is_cmp_enabled()
  if cmp_enabled.state == false then
    return false
  end
  if cmp_enabled.default then
    return cmp_enabled.default()
  end
  return true
end

function M.set_default_enabled(fn)
  cmp_enabled.default = fn
end

local function set_cmp_enabled(state)
  if state == nil then
    cmp_enabled.state = nil
  else
    cmp_enabled.state = state and true or false
  end
  if not is_cmp_enabled() then
    local ok_cmp, cmp = pcall(require, 'cmp')
    if ok_cmp and cmp.abort then
      cmp.abort()
    end
    local ok_blink, blink = pcall(require, 'blink.cmp')
    if ok_blink and blink.hide then
      blink.hide()
    end
  end
end

function M.is_cmp_enabled()
  return is_cmp_enabled()
end

function M.set_cmp_enabled(state)
  set_cmp_enabled(state)
end

return M
