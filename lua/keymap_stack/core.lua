local capture = require("keymap_stack.capture")

local M = {}

function M.norm_modes(mode)
  if type(mode) == "table" then
    return mode
  end
  return { mode }
end

function M.norm_buf(opts)
  opts = opts or {}
  local b = opts.buffer
  if b == nil or b == 0 then
    return 0
  end
  if b == true then
    return vim.api.nvim_get_current_buf()
  end
  return b
end

function M.norm_lhs(lhs)
  if type(lhs) ~= "string" then
    return lhs
  end
  return vim.api.nvim_replace_termcodes(lhs, true, false, true)
end

function M.stack_key(mode, buf, canon_lhs)
  return string.format("%s\0%d\0%s", mode, buf, canon_lhs)
end

function M.make_entry(rhs, opts, buf)
  local entry_opts = vim.tbl_extend("force", {}, opts or {})
  local tag = entry_opts._stack_tag
  entry_opts._stack_tag = nil

  if buf ~= 0 then
    entry_opts.buffer = buf
  else
    entry_opts.buffer = nil
  end

  return {
    rhs = rhs,
    opts = entry_opts,
    tag = tag,
    from_existing = false,
  }
end

function M.is_same_entry(a, b)
  if not a or not b then
    return false
  end
  if a.rhs ~= b.rhs then
    return false
  end
  local ao = a.opts or {}
  local bo = b.opts or {}
  return ao.silent == bo.silent
    and ao.noremap == bo.noremap
    and ao.nowait == bo.nowait
    and ao.expr == bo.expr
    and ao.desc == bo.desc
    and (ao.buffer or 0) == (bo.buffer or 0)
end

function M.push_bounded(stack, entry, max_depth)
  max_depth = max_depth or 16
  local top = stack[#stack]

  if M.is_same_entry(top, entry) then
    stack[#stack] = entry
    return
  end

  if entry.tag then
    for i = #stack, 1, -1 do
      if stack[i].tag == entry.tag then
        table.remove(stack, i)
        break
      end
    end
  end

  table.insert(stack, entry)
  while #stack > max_depth do
    table.remove(stack, 1)
  end
end

function M.apply_entry(orig_set, orig_del, mode, canon_lhs, buf, entry)
  if buf ~= 0 and not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  if not entry then
    capture.safe_del(orig_del, mode, canon_lhs, buf)
    return
  end

  local opts = vim.tbl_extend("force", {}, entry.opts or {})
  if buf ~= 0 then
    opts.buffer = buf
  else
    opts.buffer = nil
  end
  orig_set(mode, canon_lhs, entry.rhs, opts)
end

return M
