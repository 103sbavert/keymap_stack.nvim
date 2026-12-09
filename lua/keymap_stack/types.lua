---@meta

---@alias keymap_stack.Mode string|string[]
---@alias keymap_stack.Buffer integer|true|nil
---@alias keymap_stack.Rhs string|function
---@alias keymap_stack.Stack keymap_stack.Entry[]
---@alias keymap_stack.Stacks table<string, keymap_stack.Stack>

---@class keymap_stack.KeymapOptions
---@field buffer? keymap_stack.Buffer Buffer number, 0, or true for the current buffer.
---@field silent? boolean
---@field noremap? boolean
---@field remap? boolean
---@field nowait? boolean
---@field expr? boolean
---@field script? boolean
---@field unique? boolean
---@field desc? string
---@field replace_keycodes? boolean
---@field _stack_tag? string Replace a previous stack entry with the same tag.

---@class keymap_stack.SetupOptions
---@field max_depth? integer Maximum retained entries per stack; defaults to 16.
---@field install? boolean Install the `vim.keymap` wrappers; defaults to true.

---@alias keymap_stack.SetFunction fun(mode: keymap_stack.Mode, lhs: string, rhs: keymap_stack.Rhs, opts?: keymap_stack.KeymapOptions)
---@alias keymap_stack.DeleteFunction fun(mode: keymap_stack.Mode, lhs: string, opts?: keymap_stack.KeymapOptions)

---@class keymap_stack.Entry
---@field rhs keymap_stack.Rhs
---@field opts keymap_stack.KeymapOptions
---@field tag? string
---@field from_existing boolean

---@class keymap_stack.CapturedMapping
---@field buffer? integer|boolean
---@field callback? function
---@field rhs? string
---@field silent? integer
---@field noremap? integer
---@field nowait? integer
---@field expr? integer
---@field desc? string

---@class keymap_stack.State
---@field stacks keymap_stack.Stacks
---@field max_depth integer
---@field raw keymap_stack.RawAPI

---@class keymap_stack.RawAPI
---@field set keymap_stack.SetFunction Original `vim.keymap.set`.
---@field del keymap_stack.DeleteFunction Original `vim.keymap.del`.

---@class keymap_stack.BufWipeoutEvent
---@field buf integer

---@class keymap_stack.TypeDefinitions
local M = {}

return M
