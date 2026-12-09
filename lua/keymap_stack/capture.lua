---@class keymap_stack.Capture
local M = {}

---Delete a mapping while tolerating Neovim's missing-mapping error (E31).
---@param orig_del keymap_stack.DeleteFunction
---@param mode string
---@param lhs string
---@param buf integer
---@return nil
function M.safe_del(orig_del, mode, lhs, buf)
    ---@type keymap_stack.KeymapOptions
    local del_opts = buf ~= 0 and { buffer = buf } or {}
    local ok, err = pcall(orig_del, mode, lhs, del_opts)
    if not ok and err and not tostring(err):find("E31", 1, true) then
        error(err, 0)
    end
end

---Capture the mapping currently visible for a mode, lhs, and buffer.
---@param mode string
---@param canon_lhs string
---@param buf integer
---@return keymap_stack.Entry|nil
function M.capture_current(mode, canon_lhs, buf)
    ---@type keymap_stack.CapturedMapping|nil
    local map
    if buf ~= 0 then
        if not vim.api.nvim_buf_is_valid(buf) then
            return nil
        end
        map = vim.api.nvim_buf_call(
            buf,
            function() return vim.fn.maparg(canon_lhs, mode, false, true) end
        )
    else
        map = vim.fn.maparg(canon_lhs, mode, false, true)
    end

    if not map or vim.tbl_isempty(map) then
        return nil
    end
    if buf == 0 and (map.buffer == 1 or map.buffer == true) then
        return nil
    end

    ---@type keymap_stack.KeymapOptions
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
