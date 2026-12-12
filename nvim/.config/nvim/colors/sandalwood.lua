local light = vim.o.background == 'light'
local p = light
    and {
      high = { '#ffffff', 231 },
      bg = { '#fff6e6', 255 },
      inset = { '#f4e8d4', 254 },
      panel = { '#f8eddb', 254 },
      line = { '#f6ebd6', 254 },
      bar = { '#efe3cf', 253 },
      edge = { '#dac7af', 251 },
      faint = { '#c5b297', 250 },
      gutter = { '#917b68', 244 },
      comment = { '#715e4b', 240 },
      dim = { '#634f40', 239 },
      punct = { '#594533', 239 },
      fg = { '#402f25', 237 },
      bright = { '#271b11', 235 },
      keyword = { '#435f21', 22 },
      func = { '#864907', 94 },
      string = { '#99421f', 124 },
      constant = { '#206368', 23 },
      field = { '#5d5043', 239 },
      type = { '#88415a', 125 },
      warn = { '#78520b', 58 },
      red = { '#a72a31', 88 },
      select = { '#ffdcaa', 223 },
      focus = { '#e5e5bb', 187 },
      match = { '#ffe3aa', 229 },
      add = { '#e8efd1', 194 },
      remove = { '#fde2d2', 224 },
      change = { '#e4ebea', 189 },
      hint = { '#e1eee0', 195 },
      warning = { '#fae8b9', 230 },
      word = { '#e9cea3', 222 },
    }
  or {
    high = { '#150f0b', 233 },
    bg = { '#241e1b', 234 },
    inset = { '#1c1715', 233 },
    panel = { '#302823', 236 },
    line = { '#332b24', 235 },
    bar = { '#3c3028', 237 },
    edge = { '#534439', 239 },
    faint = { '#685747', 240 },
    gutter = { '#907c68', 244 },
    comment = { '#b6a48e', 248 },
    dim = { '#c8b69e', 249 },
    punct = { '#d2bea8', 250 },
    fg = { '#eae0cd', 253 },
    bright = { '#fff2dc', 255 },
    keyword = { '#c2d995', 150 },
    func = { '#f9cd79', 222 },
    string = { '#f2a27a', 216 },
    constant = { '#96d3c9', 116 },
    field = { '#dbc4a2', 181 },
    type = { '#e8aebb', 217 },
    warn = { '#edbe61', 221 },
    red = { '#ff9088', 210 },
    select = { '#503820', 94 },
    focus = { '#393e27', 238 },
    match = { '#533823', 58 },
    add = { '#2f3929', 22 },
    remove = { '#442726', 52 },
    change = { '#263639', 17 },
    hint = { '#253932', 23 },
    warning = { '#40331e', 58 },
    word = { '#674728', 130 },
  }

local ansi = light
    and {
      '#402f25',
      '#a72a31',
      '#435f21',
      '#78520b',
      '#2f5374',
      '#88415a',
      '#206368',
      '#efe3cf',
      '#715e4b',
      '#b23239',
      '#526c28',
      '#8b5704',
      '#3b6586',
      '#964c67',
      '#267471',
      '#fff6e6',
    }
  or {
    '#1c1715',
    '#e67c74',
    '#aec880',
    '#e5b060',
    '#87afc8',
    '#d497a6',
    '#7fc1b2',
    '#ded1bc',
    '#b6a48e',
    '#ff9088',
    '#c2d995',
    '#f9cd79',
    '#a6cfe2',
    '#e8aebb',
    '#96d3c9',
    '#fff2dc',
  }

p.added, p.changed, p.hint_fg = p.keyword, p.constant, p.type

local hi, link = require('custom.colors').apply('sandalwood', p, ansi)
hi('CursorLineNr PmenuMatch', 'func', nil, 'bold')
hi('PmenuMatchSel', 'func', 'focus', 'bold underline')
hi('Directory', 'constant', nil, 'bold')
hi('Underlined', 'constant', nil, 'underline')
hi('SpellLocal', nil, nil, 'undercurl', 'keyword')
hi('Conditional Repeat Exception', 'keyword', nil, 'bold')
link('Repeat', '@keyword.repeat')
link('Conditional', '@keyword.conditional')
link('Identifier', '@module @module.builtin')
link('Constant', 'SpecialChar Macro')
link('Added', '@markup.list.checked')
link('Delimiter', '@constructor.lua')
hi('@comment.warning MiniStatuslineModeCommand', 'bg', 'string', 'bold')
hi('@comment.note', 'bg', 'constant', 'bold')
hi('MiniStatuslineModeVisual', 'bg', 'type', 'bold')
