# R4
neovim setup

## Dependencies
`make check` to check external programs used:
- **required**: Neovim >= 0.13, git, ripgrep (telescope), a C compiler + unzip (treesitter parsers)
- **LSPs** (optional, per language): lua-language-server, basedpyright, ruff, vtsls, clangd, rust-analyzer
- **optional**: node+npm, python3 (for installing LSPs)

Treesitter parser builds add a lot of dependencies.
- watch for wasm parser integration https://github.com/neovim/neovim/pull/28415

## Install
```
make apply   # symlink this repo to nvim's config dir (replaces what's there)
make wipe    # delete nvim config/state/cache/data dirs
make size    # disk usage of those dirs
make check   # list external dependencies
```

## Features
Tracking to remember.

### With Plugins
- TS parser installation for highlighting
- autocompletion
- Telescope pickers: files (colored by git status; untracked: `GitFileUntracked`), grep, buffers, references,
  pydoc/man, LSP document symbols (`<leader>sa` all, `<leader>ss` common kinds,
  `<leader>sf`/`sc`/`sv`/`sm` functions/classes/variables/methods)

### My stuff
in `lua/custom` and `lua/core`

**UI**
- global statusline: mode, git branch, active LSP
- per-window winbar: file name/flags, E/W counts, treesitter scope, % position (hidden in terminals)

**Directory browser**
- builtin `dir` replaces netrw (netrw disabled): dirs first, dotfiles hidden (`gh` toggles), `-` opens parent
- netrw-style `:Explore` `:Sexplore` `:Hexplore` `:Vexplore` `:Texplore` `:Lexplore` (+ bang variants) open `dir` listings

**LM completions**
- basic endpoint manager for prefix-suffix completions
- fitm-style completion via `vim.fn.complete`

**Integrated Terminal**
- QOL improvements (auto enter insert mode in term)
- Removes line number tray
- User commands for opening in a split, tabs (`Verm`, `Herm`, `Harm` (half height), `Tarm`)
