-- From the repo root: nvim --clean --headless -l tests/nvim-themes.lua
local temp = vim.fn.tempname()
vim.env.XDG_STATE_HOME = temp
assert(vim.startswith(vim.fn.stdpath 'state', temp .. '/'))
vim.opt.rtp:prepend(vim.fn.getcwd() .. '/nvim/.config/nvim')
vim.opt.rtp:prepend(temp)

-- Stand in for the two plugins so this also runs before the first lazy sync.
vim.fn.mkdir(temp .. '/colors', 'p')
vim.fn.writefile({ "vim.o.background = 'dark'", "vim.g.colors_name = 'aura'" }, temp .. '/colors/aura.lua')
local picker
package.loaded['fzf-lua'] = {
  fzf_exec = function(choices, opts)
    assert(choices[1] == vim.g.colors_name)
    picker = opts
  end,
}

local theme = require 'custom.theme'
local state = vim.fn.stdpath 'state' .. '/colorscheme'
theme.restore()
assert(vim.g.colors_name == 'aura')

for _, name in ipairs { 'kingfisher', 'nightbloom', 'sandalwood' } do
  theme.pick()
  picker.preview { name }
  assert(vim.g.colors_name == name)
  picker.winopts.on_close()
  picker.actions.enter { name }
  vim.cmd.colorscheme 'default'
  theme.restore()
  assert(vim.g.colors_name == name)
  local dark = vim.api.nvim_get_hl(0, { name = 'Normal' }).bg
  vim.o.background = 'light'
  assert(vim.api.nvim_get_hl(0, { name = 'Normal' }).bg ~= dark)

  theme.pick()
  picker.preview { 'aura' }
  assert(vim.o.background == 'dark')
  picker.winopts.on_close()
  picker.preview { 'aura' } -- A delayed callback must not reapply the preview.
  assert(vim.g.colors_name == name and vim.o.background == 'light')
  assert(vim.fn.readfile(state)[1] == name)
  vim.o.background = 'dark'
end

vim.fn.writefile({ 'unknown' }, state)
theme.restore()
assert(vim.g.colors_name == 'aura')
print 'Neovim theme checks passed'
