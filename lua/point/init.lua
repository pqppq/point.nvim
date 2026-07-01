local M = {}

-- Resolve the current buffer's file path for the given kind.
-- kind: 'absolute' | 'relative' (cwd-relative) | 'gitroot' (git-root-relative).
-- Returns '' when the buffer has no file name (unsaved).
local function get_buffer_path(kind)
  local abs = vim.api.nvim_buf_get_name(0)
  if abs == '' then return '' end
  if kind == 'absolute' then return abs end
  if kind == 'relative' then return vim.fn.fnamemodify(abs, ':.') end
  -- gitroot
  local root = vim.fs.root(0, '.git')
  if not root then return abs end
  return abs:sub(#root + 2)
end

-- Build a `path:Lstart[-Lend]` location string and copy it to the system
-- clipboard ('+'). line1 == line2 produces the single-line form.
local function copy_to_clipboard(kind, line1, line2)
  local path = get_buffer_path(kind)
  if path == '' then
    vim.notify('point: buffer is not saved', vim.log.levels.ERROR)
    return
  end
  local loc = (line1 == line2)
    and string.format('%s:L%d', path, line1)
    or string.format('%s:L%d-L%d', path, line1, line2)
  vim.fn.setreg('+', loc)
  vim.notify('point: ' .. loc)
end

-- Initialise the plugin: register the user commands. Keymaps are left to the
-- user (e.g. lazy.nvim `keys`).
function M.setup()
  local cmds = {
    PointAbsolute = 'absolute',
    PointRelative = 'relative',
    PointGitRoot = 'gitroot',
  }
  for name, kind in pairs(cmds) do
    vim.api.nvim_create_user_command(name, function(a)
      copy_to_clipboard(kind, a.line1, a.line2)
    end, { range = true })
  end
end

return M
