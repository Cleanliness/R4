# R4
Tiny neovim setup

## Dependencies
- Neovim >= 0.11
- git
- ripgrep (telescope)

### Things needed by nvim-treesitter and LSP:
Adds a huge amount of dependencies.
Until this can be cut down, need to install things below
- watch for wasm parser integration https://github.com/neovim/neovim/pull/28415

**Building treesitter parsers**:
- A C compiler and libstdc++
- unzip

**Running LSPs**:
- node+npm
- python3

## Installation
Note: this is destructive

```
sh install.sh
```

## Post-install setup
Things that need to be done after running the install script.
- None for now

## Features
Tracking to remember.

### With Plugins (9)
- TS parser installation for highlighting
- autocompletion
- Telescope picker for pydoc/man

### My stuff

in `lua/custom` and `lua/core`
**netrw**
- tree style display

**LM completions**
- basic endpoint manager for prefix-suffix completions
- fitm-style completion via `vim.fn.complete`

**Integrated Terminal**
- QOL improvements (auto enter insert mode in term)
- Removes line number tray
- User commands for opening in a split, tabs (`Verm`, `Herm`, `Tarm`)

