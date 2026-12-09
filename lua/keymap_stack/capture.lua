local M = {}

function M.safe_del(orig_del, mode, lhs, buf)
  local del_opts = buf ~= 0 and { buffer = buf } or {}
  local ok, err = pcall(orig_del, mode, lhs, del_opts)
  if not ok and err and not tostring(err):find("E31", 1, true) then
    error(err, 0)
  end
end

function M.capture_current(mode, canon_lhs, buf)
  local map
  if buf ~= 0 then
    if not vim.api.nvim_buf_is_valid(buf) then
      return nil
    end
    map = vim.api.nvim_buf_call(buf, function()
      return vim.fn.maparg(canon_lhs, mode, false, true)
    end)
  else
    map = vim.fn.maparg(canon_lhs, mode, false, true)
  end

  if not map or vim.tbl_isempty(map) then
    return nil
  end
  if buf == 0 and (map.buffer == 1 or map.buffer == true) then
    return nil
  end

  local opts = {
    silent = map.silent == 1,
    noremap = map.noremap == 1,
    nowait = map.nowait == 1,
    expr = map.expr == 1,
    desc = map.desc,
  }
  if buf ~= 0 then
    opts.buffer = buf
  end

  local rhs = map.callback or map.rhs
  if rhs == nil then
    return nil
  end
  return { rhs = rhs, opts = opts, from_existing = true }
end

return M
