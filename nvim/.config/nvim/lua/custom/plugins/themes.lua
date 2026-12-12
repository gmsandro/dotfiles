return {
  {
    'gmsandro/aura.nvim',
    priority = 1000, -- Make sure to load this before all the other start plugins.
    init = function()
      require('custom.theme').restore()
    end,
  },
}
