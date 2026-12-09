---@type integer|nil
local augroup = nil

---@class keymap_stack.Autocmds
local M = {}

---Remove all stack entries whose key belongs to a wiped buffer.
---@param stacks keymap_stack.Stacks
---@param buf integer
---@return nil
local function cleanup_buf(stacks, buf)
    local suffix = "\0" .. tostring(buf) .. "\0"
    for key in pairs(stacks) do
        if key:find(suffix, 1, true) then
            stacks[key] = nil
        end
    end
end

---Attach buffer-wipe cleanup to the provided stack table.
---@param stacks keymap_stack.Stacks
---@return nil
function M.attach(stacks)
    M.detach()
    augroup =
        vim.api.nvim_create_augroup("KeymapStackCleanup", { clear = true })
    vim.api.nvim_create_autocmd("BufWipeout", {
        group = augroup,
        ---@param ev keymap_stack.BufWipeoutEvent
        callback = function(ev) cleanup_buf(stacks, ev.buf) end,
    })
end

---Remove the cleanup augroup if it is currently attached.
---@return nil
function M.detach()
    if augroup then
        pcall(vim.api.nvim_del_augroup_by_id, augroup)
        augroup = nil
    end
end

return M
