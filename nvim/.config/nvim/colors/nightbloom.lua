local light = vim.o.background == 'light'
local p = light
    and {
      high = { '#ffffff', 231 },
      bg = { '#faf7ff', 255 },
      inset = { '#f0ebf9', 254 },
      panel = { '#f3effc', 254 },
      line = { '#f0ebf9', 254 },
      bar = { '#eae3f6', 253 },
      edge = { '#d1c7e4', 251 },
      faint = { '#b8aace', 250 },
      gutter = { '#867a98', 244 },
      comment = { '#6a5e7a', 240 },
      dim = { '#594d6e', 239 },
      punct = { '#514566', 239 },
      fg = { '#342d49', 237 },
      bright = { '#211933', 235 },
      keyword = { '#a42270', 125 },
      func = { '#3454b7', 25 },
      string = { '#00695a', 23 },
      constant = { '#9b4916', 124 },
      field = { '#6a41ad', 91 },
      type = { '#006375', 24 },
      warn = { '#795500', 58 },
      red = { '#b02546', 161 },
      select = { '#e5dcff', 189 },
      focus = { '#fbd7f1', 225 },
      match = { '#f9e5ae', 229 },
      add = { '#e0f2e7', 194 },
      remove = { '#fce4ef', 224 },
      change = { '#e3ecff', 189 },
      hint = { '#e1f4f3', 195 },
      warning = { '#fff0db', 230 },
      word = { '#d6d6fc', 153 },
    }
  or {
    high = { '#0c091a', 233 },
    bg = { '#171428', 234 },
    inset = { '#110e1f', 233 },
    panel = { '#231f38', 236 },
    line = { '#252039', 235 },
    bar = { '#2e2847', 237 },
    edge = { '#453b61', 239 },
    faint = { '#574d74', 240 },
    gutter = { '#81789e', 244 },
    comment = { '#a69ec1', 248 },
    dim = { '#b9afd4', 249 },
    punct = { '#c5bbde', 250 },
    fg = { '#e7e1fb', 253 },
    bright = { '#f9f6ff', 255 },
    keyword = { '#ff99d9', 212 },
    func = { '#94baff', 111 },
    string = { '#75e9c2', 121 },
    constant = { '#ffb484', 216 },
    field = { '#c9a8ff', 183 },
    type = { '#75dbff', 117 },
    warn = { '#f9d67d', 222 },
    red = { '#ff879e', 210 },
    select = { '#432f65', 54 },
    focus = { '#313363', 238 },
    match = { '#4d3527', 58 },
    add = { '#1c3439', 22 },
    remove = { '#402139', 52 },
    change = { '#222d4e', 17 },
    hint = { '#17343f', 23 },
    warning = { '#382f2a', 58 },
    word = { '#4f3975', 55 },
  }

local ansi = light
    and {
      '#342d49',
      '#b02546',
      '#00695a',
      '#795500',
      '#3454b7',
      '#6a41ad',
      '#006375',
      '#eae3f6',
      '#6a5e7a',
      '#c12a4d',
      '#007860',
      '#8a5c00',
      '#4d5cc9',
      '#a42270',
      '#007284',
      '#faf7ff',
    }
  or {
    '#110e1f',
    '#f07896',
    '#5cd4af',
    '#e5be69',
    '#82a5f8',
    '#ea88ca',
    '#66c4eb',
    '#d4cde8',
    '#a69ec1',
    '#ff879e',
    '#75e9c2',
    '#f9d67d',
    '#94baff',
    '#ff99d9',
    '#75dbff',
    '#f9f6ff',
  }

p.added, p.changed, p.hint_fg = p.string, p.func, p.type

local hi = require('custom.colors').apply('nightbloom', p, ansi)
hi('Cursor', 'bg', 'keyword')
hi('TabLineSel MiniStatuslineModeVisual', 'bg', 'keyword', 'bold')
hi('Statement', 'keyword', nil, 'italic')
hi('@keyword.function', 'keyword')
hi('Operator', 'field')
hi('@variable.builtin', 'field', nil, 'italic')
hi('@attribute @attribute.builtin', 'constant', nil, 'italic')
hi('Underlined', 'type', nil, 'underline')
hi('SpecialChar', 'warn', nil, 'bold')
