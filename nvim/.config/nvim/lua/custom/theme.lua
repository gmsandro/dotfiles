local M = {}
local themes = { 'aura', 'kingfisher', 'nightbloom', 'sandalwood' }
local state = vim.fn.stdpath 'state' .. '/colorscheme'

function M.restore()
  local ok, lines = pcall(vim.fn.readfile, state, '', 1)
  local saved = ok and lines[1]
  if saved and vim.tbl_contains(themes, saved) and pcall(vim.cmd.colorscheme, saved) then
    return
  end
  vim.cmd.colorscheme 'aura'
end

local function save(name)
  vim.fn.mkdir(vim.fn.stdpath 'state', 'p')
  return vim.fn.writefile({ name }, state)
end

function M.pick()
  local original, background = vim.g.colors_name or 'default', vim.o.background
  local open = true
  local choices = vim.deepcopy(themes)
  for i, name in ipairs(choices) do
    if name == original then
      table.insert(choices, 1, table.remove(choices, i))
      break
    end
  end

  local function apply(name)
    if vim.g.colors_name ~= name then
      vim.cmd.colorscheme(name)
    end
    -- Aura forces dark mode. Keep the original background for every other preview.
    if name ~= 'aura' and vim.o.background ~= background then
      vim.o.background = background
    end
  end

  require('fzf-lua').fzf_exec(choices, {
    prompt = 'Theme> ',
    no_resume = true,
    -- Run fzf's preview callback with the editor itself as the preview.
    fzf_opts = { ['--no-multi'] = true, ['--preview-window'] = 'nohidden:right:0' },
    preview = function(items)
      if open and vim.tbl_contains(themes, items[1]) then
        apply(items[1])
      end
    end,
    winopts = {
      width = 32,
      height = 8,
      row = 0.9,
      col = 0.95,
      backdrop = false,
      on_close = function()
        -- fzf-lua closes the window before running the Enter action.
        open = false
        apply(original)
      end,
    },
    actions = {
      enter = function(items)
        local name = items[1]
        if not vim.tbl_contains(themes, name) then
          return
        end
        apply(name)
        local ok, result = pcall(save, name)
        if not ok or result ~= 0 then
          vim.notify('Could not save theme to ' .. state, vim.log.levels.WARN)
        end
      end,
    },
  })
end

return M
