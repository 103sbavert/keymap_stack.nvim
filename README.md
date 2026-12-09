# keymap_stack.nvim

A modular Neovim plugin that stores mappings as stack and restores older ones
on deletion. Keymaps are keyed by mode, normalized left-hand side, and
optionally, buffer id for buffer local mappings.

## Installation

Install this repository with your Neovim plugin manager, then initialize it
explicitly:

```lua
local keymap_stack = require("keymap_stack")
keymap_stack.setup({ max_depth = 16, install = true })
```

> _**A note on plugin managers**_
>
> Keymaps are not recorded until the `setup` function is called with
> `opts.install` set to `true` or left unset. If you are expecting your plugin
> and plguin configuration mappings to be recorded by keymaps_stack, you should
> probably avoid using lazy.nvim and other lazy-loading plugin managers to
> install this plugin or configure your plugin manager to load this plugin
> eagerly before other plugins. One potential solution is to install this
> plugin using the new `vim.pack` API (added in Neovim 0.12.) at the very
> beginning before loading your plugin manager. You can continue using your
> plugin manager of choice for all other plugins as usual.

Calling `setup()` without options uses a maximum stack depth of 16 and installs
the `vim.keymap.set` and `vim.keymap.del` wrappers. Set `install = false` to
configure the plugin without installing the wrappers, or call
`keymap_stack.install()` later.

## Usage

```lua
vim.keymap.set("n", "<leader>x", function()
  print("layer 1")
end, { desc = "Layer 1" })

vim.keymap.set("n", "<leader>x", function()
  print("layer 2")
end, { desc = "Layer 2" })

vim.keymap.del("n", "<leader>x") -- restores layer 1
vim.keymap.del("n", "<leader>x") -- removes the mapping
```

Mappings that already exist when a stack is first created are captured and
restored when the stack is popped. The stack is independent for each mode,
buffer, and left-hand side. Buffer targets (`nil`, `0`, `true`, and buffer
numbers) are normalized, as are key aliases such as `<leader>` and `<Plug>`.

Stacks are bounded by `max_depth` (default `16`) and identical consecutive
mappings are only recorded once.

You can use the `_stack_tag` option to replace a prior
layer with the same tag in subsequent calls:

```lua
vim.keymap.set("n", "<leader>x", callback, {
  desc = "Temporary layer",
  _stack_tag = "temporary",
})
```

## API

- `setup(opts)` configures `max_depth` and installs wrappers unless
  `opts.install` is `false`.
- `install()` replaces `vim.keymap.set` and `vim.keymap.del` with stack-aware
  versions and attaches buffer cleanup.
- `uninstall()` restores the original functions and detaches cleanup.
- `set(mode, lhs, rhs, opts)` and `del(mode, lhs, opts)` expose the wrapped
  mapping operations directly.
- `clear(mode, lhs, opts)` drops the stack and deletes the mapping.
- `peek(mode, lhs, opts)` returns the internal stack for that key.
- `raw.set` and `raw.del` expose the original Neovim functions to bypass stack
  behavior.

Buffer-specific stacks are removed when their buffer is wiped. `clear()` also
removes the visible mapping, while `del()` pops one layer and restores the
previous one when present.

> _**Info**_
>
> Description LuaCATS annotations and shared type definitions are included in
> `lua/keymap_stack/types.lua`.
