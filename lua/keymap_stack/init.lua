local core = require("keymap_stack.core")
local capture = require("keymap_stack.capture")
local autocmds = require("keymap_stack.autocmds")

---@class keymap_stack
---@field raw keymap_stack.RawAPI
local M = {}

---@type keymap_stack.SetFunction
local orig_set = vim.keymap.set
---@type keymap_stack.DeleteFunction
local orig_del = vim.keymap.del

---@type keymap_stack.State
local state = {
    stacks = {},
    max_depth = 16,
    raw = {
        set = orig_set,
        del = orig_del,
    },
}

---Add a mapping as the top layer for each requested mode.
---@param mode keymap_stack.Mode
---@param lhs string
---@param rhs keymap_stack.Rhs
---@param opts? keymap_stack.KeymapOptions
---@return nil
function M.set(mode, lhs, rhs, opts)
    opts = opts or {}
    local buf = core.norm_buf(opts)
    local canon_lhs = core.norm_lhs(lhs)

    for _, m in ipairs(core.norm_modes(mode)) do
        local key = core.stack_key(m, buf, canon_lhs)
        ---@type keymap_stack.Stack|nil
        local stack = state.stacks[key]

        if not stack then
            ---@type keymap_stack.Stack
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

---Remove the top layer and restore the previous mapping, if any.
---@param mode keymap_stack.Mode
---@param lhs string
---@param opts? keymap_stack.KeymapOptions
---@return nil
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
                core.apply_entry(
                    orig_set,
                    orig_del,
                    m,
                    canon_lhs,
                    buf,
                    stack[#stack]
                )
            else
                state.stacks[key] = nil
                capture.safe_del(orig_del, m, canon_lhs, buf)
            end
        else
            capture.safe_del(orig_del, m, canon_lhs, buf)
        end
    end
end

---Discard the stack and delete the mapping for each requested mode.
---@param mode keymap_stack.Mode
---@param lhs string
---@param opts? keymap_stack.KeymapOptions
---@return nil
function M.clear(mode, lhs, opts)
    opts = opts or {}
    local buf = core.norm_buf(opts)
    local canon_lhs = core.norm_lhs(lhs)

    for _, m in ipairs(core.norm_modes(mode)) do
        state.stacks[core.stack_key(m, buf, canon_lhs)] = nil
        capture.safe_del(orig_del, m, canon_lhs, buf)
    end
end

---Return the internal stack for the first requested mode.
---@param mode keymap_stack.Mode
---@param lhs string
---@param opts? keymap_stack.KeymapOptions
---@return keymap_stack.Stack|nil
function M.peek(mode, lhs, opts)
    opts = opts or {}
    local buf = core.norm_buf(opts)
    local canon_lhs = core.norm_lhs(lhs)
    local m = core.norm_modes(mode)[1]
    return state.stacks[core.stack_key(m, buf, canon_lhs)]
end

M.raw = state.raw

---Configure the stack depth and optionally install the wrappers.
---@param opts? keymap_stack.SetupOptions
---@return nil
function M.setup(opts)
    opts = opts or {}
    if
        type(opts.max_depth) == "number"
        and opts.max_depth > 0
        and opts.max_depth % 1 == 0
    then
        state.max_depth = opts.max_depth
    end
    if opts.install ~= false then
        M.install()
    end
end

---Install stack-aware `vim.keymap.set` and `vim.keymap.del` wrappers.
---@return nil
function M.install()
    vim.keymap.set = M.set
    vim.keymap.del = M.del
    autocmds.attach(state.stacks)
end

---Restore the original `vim.keymap` functions and detach cleanup.
---@return nil
function M.uninstall()
    vim.keymap.set = orig_set
    vim.keymap.del = orig_del
    autocmds.detach()
end

return M
