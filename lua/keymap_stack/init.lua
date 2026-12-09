local core = require("keymap_stack.core")
local capture = require("keymap_stack.capture")
local autocmds = require("keymap_stack.autocmds")

local M = {}

local orig_set = vim.keymap.set
local orig_del = vim.keymap.del

local state = {
  stacks = {},
  max_depth = 16,
  raw = {
    set = orig_set,
    del = orig_del,
  },
}

function M.set(mode, lhs, rhs, opts)
  opts = opts or {}
  local buf = core.norm_buf(opts)
  local canon_lhs = core.norm_lhs(lhs)

  for _, m in ipairs(core.norm_modes(mode)) do
    local key = core.stack_key(m, buf, canon_lhs)
    local stack = state.stacks[key]

    if not stack then
      stack = {}
      local existing = capture.capture_current(m, canon_lhs, buf)
      if existing then
        table.insert(stack, existing)
      end
      state.stacks[key] = stack
    end

    local entry = core.make_entry(rhs, opts, buf)
    core.push_bounded(stack, entry, state.max_depth)
    core.apply_entry(orig_set, orig_del, m, canon_lhs, buf, stack[#stack])
  end
end

function M.del(mode, lhs, opts)
  opts = opts or {}
  local buf = core.norm_buf(opts)
  local canon_lhs = core.norm_lhs(lhs)

  for _, m in ipairs(core.norm_modes(mode)) do
    local key = core.stack_key(m, buf, canon_lhs)
    local stack = state.stacks[key]

    if stack and #stack > 0 then
      table.remove(stack)
      if #stack > 0 then
        core.apply_entry(orig_set, orig_del, m, canon_lhs, buf, stack[#stack])
      else
        state.stacks[key] = nil
        capture.safe_del(orig_del, m, canon_lhs, buf)
      end
    else
      capture.safe_del(orig_del, m, canon_lhs, buf)
    end
  end
end

function M.clear(mode, lhs, opts)
  opts = opts or {}
  local buf = core.norm_buf(opts)
  local canon_lhs = core.norm_lhs(lhs)

  for _, m in ipairs(core.norm_modes(mode)) do
    state.stacks[core.stack_key(m, buf, canon_lhs)] = nil
    capture.safe_del(orig_del, m, canon_lhs, buf)
  end
end

function M.peek(mode, lhs, opts)
  opts = opts or {}
  local buf = core.norm_buf(opts)
  local canon_lhs = core.norm_lhs(lhs)
  local m = core.norm_modes(mode)[1]
  return state.stacks[core.stack_key(m, buf, canon_lhs)]
end

M.raw = state.raw

function M.setup(opts)
  opts = opts or {}
  if type(opts.max_depth) == "number" and opts.max_depth > 0 then
    state.max_depth = opts.max_depth
  end
  if opts.install ~= false then
    M.install()
  end
end

function M.install()
  vim.keymap.set = M.set
  vim.keymap.del = M.del
  autocmds.attach(state.stacks)
end

function M.uninstall()
  vim.keymap.set = orig_set
  vim.keymap.del = orig_del
  autocmds.detach()
end

return M
