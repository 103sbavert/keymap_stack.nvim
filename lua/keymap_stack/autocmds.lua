local M = {}

local augroup = nil

local function cleanup_buf(stacks, buf)
  local suffix = "\0" .. tostring(buf) .. "\0"
  for key in pairs(stacks) do
    if key:find(suffix, 1, true) then
      stacks[key] = nil
    end
  end
end

function M.attach(stacks)
  M.detach()
  augroup = vim.api.nvim_create_augroup("KeymapStackCleanup", { clear = true })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = augroup,
    callback = function(ev)
      cleanup_buf(stacks, ev.buf)
    end,
  })
end

function M.detach()
  if augroup then
    pcall(vim.api.nvim_del_augroup_by_id, augroup)
    augroup = nil
  end
end

return M
