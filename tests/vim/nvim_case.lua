-- Run one Vim behaviour case in headless Neovim and print
-- "<cursor-offset>\t<mode>\t<buffer>".
--
-- Inputs (environment): ZT_BUFFER, ZT_CURSOR (0-based offset), ZT_KEYS.
local buffer = os.getenv("ZT_BUFFER") or ""
local cursor = tonumber(os.getenv("ZT_CURSOR") or "0")
local keys = os.getenv("ZT_KEYS") or ""

vim.o.showmode = false
-- Vim's default (Neovim turns it off): gg, G, dd... move to the first
-- non-blank character instead of keeping the column
vim.o.startofline = true
-- Drop Neovim's default mappings (e.g. Y is y$ in Neovim, yy in Vim) before
-- plugins add their own, unless the case file asks for them (@nvim-defaults)
if (os.getenv("ZT_NVIM_DEFAULTS") or "") == "" then
  vim.cmd("mapclear | mapclear! | tmapclear")
end
-- vim-surround: don't re-indent with C rules, a shell line has none
vim.g.surround_indent = 0

-- Optional Vim plugins (e.g. vim-surround), as paths separated by ":"
for dir in string.gmatch(os.getenv("ZT_VIM_PLUGINS") or "", "[^:]+") do
  vim.opt.runtimepath:append(dir)
  for _, f in ipairs(vim.fn.glob(dir .. "/plugin/*.vim", false, true)) do
    vim.cmd.source(f)
  end
end
vim.o.shortmess = vim.o.shortmess .. "F"

-- Ex commands of the case file (@nvim-cmd), one per line
for cmd in string.gmatch(os.getenv("ZT_NVIM_CMDS") or "", "[^\n]+") do
  vim.cmd(cmd)
end

-- Set the text without an undo entry, so `u` can't undo past it
local lines = vim.split(buffer, "\n", { plain = true })
vim.o.undolevels = -1
vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
vim.o.undolevels = 1000

-- Offset -> (row, col)
local row, col = 1, cursor
for i, l in ipairs(lines) do
  if col <= #l or i == #lines then
    row = i
    break
  end
  col = col - #l - 1
end
vim.api.nvim_win_set_cursor(0, { row, col })

-- Record the state with a mapped key appended to the input, so the
-- mode the keys end in (Insert, Visual...) is captured before Neovim
-- leaves it.
local mode, out, pos
vim.keymap.set({ "n", "i", "v", "x", "s", "o" }, "<F13>", function()
  mode = vim.api.nvim_get_mode().mode
  out = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  pos = vim.api.nvim_win_get_cursor(0)
end)
vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys .. "<F13>", true, false, true), "xt", false)
-- A failing command (e.g. `fz` with no "z") makes Vim discard the rest
-- of the typed keys, including <F13>; the state as left is the answer.
if not mode then
  mode = vim.api.nvim_get_mode().mode
  out = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  pos = vim.api.nvim_win_get_cursor(0)
end
local offset = pos[2]
for i = 1, pos[1] - 1 do
  offset = offset + #out[i] + 1
end
-- End with a marker: the shell strips trailing newlines from $(...)
io.stdout:write(offset .. "\t" .. mode .. "\t" .. table.concat(out, "\n") .. "|")
vim.cmd("qa!")
