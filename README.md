# point.nvim

A lightweight Neovim plugin that copies the cursor position as
`<path>:L<line>` to the system clipboard. Intended for handing file locations
to an AI.

## Spec

- **Normal mode** — copy the current line as `<path>:L<line>`
  (e.g. `lua/point/init.lua:L42`).
- **Visual mode** — copy the selected range as `<path>:L<start>-L<end>`
  (e.g. `lua/point/init.lua:L42-L58`).
- **Register** — always the system clipboard (`+`).
- **Path kinds** — three commands: absolute / cwd-relative / git-root-relative.
  A git-root-relative copy falls back to an absolute path outside a git repo.
- Format is designed to be easy for an AI to parse. Line numbers are prefixed
  with `L`; ranges use `-`.

Requires Neovim 0.10+ (`vim.fs.root`). No external `git` process is spawned.

## Installation (lazy.nvim)

```lua
{
  'pqppq/point.nvim',
  config = true,
  keys = {
    { '<Space>pa', ':PointAbsolute<CR>' },
    { '<Space>pr', ':PointRelative<CR>' },
    { '<Space>pg', ':PointGitRoot<CR>' },
  },
}
```

The commands support a range, so to also copy visual selections add
`mode = { 'n', 'x' }` to each key:

```lua
keys = {
  { '<Space>pa', ':PointAbsolute<CR>', mode = { 'n', 'x' } },
  { '<Space>pr', ':PointRelative<CR>', mode = { 'n', 'x' } },
  { '<Space>pg', ':PointGitRoot<CR>', mode = { 'n', 'x' } },
},
```

## Commands

| Command          | Path                | Outside a git repo |
| ---------------- | ------------------- | ------------------ |
| `:PointAbsolute` | absolute path       | absolute           |
| `:PointRelative` | relative to cwd     | relative to cwd    |
| `:PointGitRoot`  | relative to git root| absolute fallback  |

Every command supports a range. In visual mode the location is emitted as
`L<start>-L<end>` automatically.

The plugin sets no keymaps of its own — bind the commands yourself (see the
lazy.nvim `keys` example above).
