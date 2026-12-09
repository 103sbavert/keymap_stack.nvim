package = "keymap_stack"
version = "0.1.0-1"
source = {
  url = "git+https://github.com/103sbavert/keymap_stack.nvim",
  tag = "v0.1.0",
}
description = {
  summary = "Stack-based keymap management for Neovim",
  detailed = "Manage Neovim mappings over a per-mode, buffer, and lhs stack.",
  homepage = "https://github.com/103sbavert/keymap_stack.nvim",
  license = "GPL-2.0-or-later",
}
dependencies = {
  "lua >= 5.1",
}
build = {
  type = "builtin",
  modules = {
    ["keymap_stack"] = "lua/keymap_stack/init.lua",
    ["keymap_stack.core"] = "lua/keymap_stack/core.lua",
    ["keymap_stack.capture"] = "lua/keymap_stack/capture.lua",
    ["keymap_stack.autocmds"] = "lua/keymap_stack/autocmds.lua",
    ["keymap_stack.types"] = "lua/keymap_stack/types.lua",
  },
}
copy_directories = {
  "doc",
}
