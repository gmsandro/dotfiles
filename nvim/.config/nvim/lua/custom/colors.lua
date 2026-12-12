-- Shared highlight groups for the local colorschemes. Each entry point builds
-- a fresh palette so reloading after :set background never reuses old colors.
local M = {}

function M.apply(name, p, ansi)
  local opt = vim.g[name] or {}
  if opt.contrast == 'high' then
    p.bg, p.fg = p.high, p.bright
    p.comment, p.gutter = p.punct, p.comment
  end

  if opt.terminal ~= false then
    for i, color in ipairs(ansi) do
      vim.g['terminal_color_' .. (i - 1)] = color
    end
  end

  -- Each swatch pairs true color with an xterm-256 fallback.
  local function hi(names, fg, bg, style, special, fallback_fg)
    local spec = {}
    if fg then
      spec.fg, spec.ctermfg = unpack(p[fg])
    end
    if bg then
      spec.bg, spec.ctermbg = unpack(p[bg])
    end
    if fallback_fg then
      spec.ctermfg = p[fallback_fg][2]
    end
    if special then
      spec.sp = p[special][1]
    end
    for attr in (style or ''):gmatch '%S+' do
      if attr ~= 'italic' or opt.italics ~= false then
        spec[attr] = true
      end
    end
    if spec.undercurl then
      spec.cterm = { underline = true }
    end
    for name in names:gmatch '%S+' do
      vim.api.nvim_set_hl(0, name, spec)
    end
  end

  -- Keep related groups linked so a user's ColorScheme overrides propagate.
  local function link(target, names)
    for name in names:gmatch '%S+' do
      vim.api.nvim_set_hl(0, name, { link = target })
    end
  end

  vim.cmd 'highlight clear'
  vim.g.colors_name = name

  -- Editor surfaces
  local canvas = not opt.transparent and 'bg' or nil
  hi('Normal', 'fg', canvas)
  link('Normal', 'NormalNC')
  hi('Cursor', 'bg', 'func')
  link('Cursor', 'lCursor CursorIM TermCursor')
  hi('TermCursorNC', 'bg', 'comment')
  hi('CursorLine', nil, 'line')
  link('CursorLine', 'CursorColumn')
  hi('ColorColumn', nil, 'bar')
  hi('LineNr', 'gutter')
  link('LineNr', 'LineNrAbove LineNrBelow FoldColumn CursorLineFold')
  hi('CursorLineNr', 'keyword', nil, 'bold')
  hi('SignColumn', 'comment')
  link('SignColumn', 'CursorLineSign')
  hi('Folded', 'dim', 'line', 'italic')
  hi('NonText', 'faint')
  hi('Whitespace', 'edge')
  hi('EndOfBuffer', canvas or 'edge')
  hi('Conceal', 'comment')
  link('NonText', 'SpecialKey')
  hi('WinSeparator', 'edge')
  link('WinSeparator', 'VertSplit')
  hi('Directory', 'field', nil, 'bold')
  hi('Title', 'func', nil, 'bold')
  hi('StatusLine', 'fg', 'bar')
  hi('StatusLineNC', 'dim', 'inset')
  link('StatusLine', 'StatusLineTerm')
  link('StatusLineNC', 'StatusLineTermNC TabLineFill')
  hi('TabLine', 'dim', 'panel')
  hi('TabLineSel', 'bg', 'func', 'bold')
  hi('WinBar', 'fg', canvas, 'bold')
  hi('WinBarNC', 'comment', canvas)
  hi('MsgArea', 'fg')
  link('WinSeparator', 'MsgSeparator')
  hi('ModeMsg', 'func', nil, 'bold')
  link('ModeMsg', 'MoreMsg Question')
  hi('ErrorMsg', 'red', nil, 'bold')
  hi('WarningMsg', 'warn', nil, 'bold')
  hi('OkMsg', 'added', nil, 'bold')
  link('ErrorMsg', 'StderrMsg')

  -- Visual keeps syntax in true color. Limited terminals get a fixed
  -- foreground to keep every token legible on the selection.
  hi('Visual', nil, 'select', nil, nil, 'bright')
  link('Visual', 'VisualNOS MCursorVisual')
  hi('Search', 'warn', 'match', 'bold')
  hi('CurSearch', 'bg', 'warn', 'bold')
  link('CurSearch', 'IncSearch')
  hi('Substitute', 'bg', 'red', 'bold')
  hi('MatchParen', 'bright', 'focus', 'bold underline', 'func')
  hi('QuickFixLine', 'bright', 'focus', 'bold')
  hi('SnippetTabstop', nil, 'focus')
  link('MatchParen', 'SnippetTabstopActive')
  link('Cursor', 'MCursor')
  hi('SpellBad', nil, nil, 'undercurl', 'red')
  hi('SpellCap', nil, nil, 'undercurl', 'warn')
  hi('SpellRare', nil, nil, 'undercurl', 'constant')
  hi('SpellLocal', nil, nil, 'undercurl', 'func')

  -- Floats and completion stay opaque even with a transparent editor.
  hi('NormalFloat', 'fg', 'panel')
  hi('FloatBorder', 'gutter', 'panel')
  hi('FloatTitle', 'func', 'panel', 'bold')
  hi('FloatFooter', 'dim', 'panel')
  link('NormalFloat', 'Pmenu')
  link('FloatBorder', 'PmenuBorder')
  hi('PmenuSel', 'bright', 'focus', 'bold')
  hi('PmenuKind', 'constant', 'panel')
  hi('PmenuExtra', 'dim', 'panel')
  hi('PmenuMatch', 'keyword', nil, 'bold')
  hi('PmenuMatchSel', 'keyword', 'focus', 'bold underline')
  hi('PmenuSbar', nil, 'bar')
  hi('PmenuThumb', nil, 'gutter')
  link('PmenuSel', 'WildMenu PmenuExtraSel PmenuKindSel')
  hi('PreInsert', 'comment', nil, 'italic')
  link('PreInsert', 'ComplHint ComplHintMore')
  link('PmenuMatch', 'ComplMatchIns')

  -- Vim syntax and common Tree-sitter captures
  hi('Comment', 'comment', nil, 'italic')
  hi('Identifier', 'fg')
  hi('Function', 'func')
  hi('Statement', 'keyword')
  hi('Type', 'type')
  hi('Constant', 'constant')
  hi('String', 'string')
  hi('Special', 'field')
  hi('Delimiter', 'punct')
  hi('Operator', 'punct')
  hi('PreProc', 'keyword')
  hi('Underlined', 'field', nil, 'underline')
  hi('Todo', 'bg', 'warn', 'bold')
  hi('Error', 'red', nil, 'bold underline', 'red')
  hi('Ignore', 'comment')
  link('Statement', 'Conditional Repeat Label Keyword Exception StorageClass')
  link('Type', 'Structure Typedef')
  link('Constant', 'Boolean Float Number')
  link('String', 'Character')
  link('PreProc', 'Include Define PreCondit')
  link('Special', 'SpecialChar SpecialComment Debug Macro')
  link('Function', 'Tag')
  link('Comment', '@comment @comment.documentation @string.documentation')
  link('Identifier', '@variable @variable.parameter')
  link('Special', '@variable.member @property @module @module.builtin @field')
  link('Constant', '@variable.builtin @variable.parameter.builtin @constant @constant.builtin')
  link('Macro', '@constant.macro @function.macro')
  link('Label', '@label')
  link('String', '@string')
  link('Character', '@character')
  link('SpecialChar', '@character.special @string.special @string.escape @punctuation.special')
  link('Underlined', '@string.special.url')
  link('Constant', '@string.regexp')
  link('Boolean', '@boolean')
  link('Number', '@number')
  link('Float', '@number.float @float')
  link('Type', '@type @type.definition @type.builtin @constructor')
  link('Special', '@attribute @attribute.builtin')
  hi('@function', 'func', nil, 'bold')
  link('@function', '@function.method')
  link('Function', '@function.call @function.builtin @function.method.call')
  link('Operator', '@operator')
  link('Keyword', '@keyword @keyword.function @keyword.operator @keyword.import @keyword.type')
  link('Keyword', '@keyword.modifier @keyword.conditional @keyword.repeat @keyword.coroutine')
  link('Exception', '@keyword.exception')
  hi('@keyword.return', 'keyword', nil, 'bold')
  link('PreProc', '@keyword.directive @keyword.directive.define')
  link('Delimiter', '@punctuation @punctuation.delimiter @punctuation.bracket @tag.delimiter')
  link('Tag', '@tag @tag.builtin')
  link('Special', '@tag.attribute')
  link('Todo', '@comment.todo')
  hi('@comment.error', 'bg', 'red', 'bold')
  hi('@comment.warning', 'bg', 'keyword', 'bold')
  hi('@comment.note', 'bg', 'field', 'bold')

  -- Markdown, help and legacy syntax
  hi('@markup.strong', nil, nil, 'bold')
  hi('@markup.italic', nil, nil, 'italic')
  hi('@markup.strikethrough', nil, nil, 'strikethrough')
  hi('@markup.underline', nil, nil, 'underline')
  link('Title', '@markup.heading')
  for i, accent in ipairs { 'func', 'keyword', 'field', 'warn', 'constant', 'string' } do
    hi('@markup.heading.' .. i, accent, nil, 'bold')
    link('@markup.heading.' .. i, 'markdownH' .. i .. ' markdownH' .. i .. 'Delimiter')
  end
  link('Comment', '@markup.quote markdownBlockquote')
  link('Constant', '@markup.math')
  link('Special', '@markup.link @markup.link.label markdownLinkText helpHyperTextEntry')
  link('Underlined', '@markup.link.url markdownUrl helpHyperTextJump')
  link('String', '@markup.raw markdownCode markdownCodeDelimiter helpExample')
  hi('@markup.raw.block', 'fg')
  link('Statement', '@markup.list markdownListMarker')
  link('String', '@markup.list.checked')
  link('Delimiter', '@markup.list.unchecked')
  link('@markup.strong', 'markdownBold')
  link('@markup.italic', 'markdownItalic')
  link('Keyword', 'luaFunction')
  link('Function', 'luaFunc pythonBuiltin')
  link('Special', 'jsonKeyword yamlBlockMappingKey htmlArg')
  link('Tag', 'htmlTagName xmlTagName')
  link('Delimiter', 'htmlTag htmlEndTag xmlTag xmlEndTag')

  -- LSP semantic tokens. A generic variable token should leave a more
  -- specific Tree-sitter capture alone (such as a Lua table key).
  hi '@lsp.type.variable'
  link('@variable.parameter', '@lsp.type.parameter')
  link('@variable.member', '@lsp.type.property @lsp.type.field')
  link('@module', '@lsp.type.namespace')
  link('@type', '@lsp.type.type @lsp.type.class @lsp.type.enum @lsp.type.struct')
  link('@type', '@lsp.type.interface @lsp.type.typeParameter')
  link('@constant', '@lsp.type.enumMember @lsp.typemod.variable.readonly')
  link('@function.call', '@lsp.type.function @lsp.type.method')
  link('@function', '@lsp.typemod.function.declaration @lsp.typemod.method.declaration')
  link('@function', '@lsp.typemod.function.definition @lsp.typemod.method.definition')
  link('@function.macro', '@lsp.type.macro')
  link('@attribute', '@lsp.type.decorator')
  link('@keyword', '@lsp.type.keyword')
  link('@operator', '@lsp.type.operator')
  hi('@lsp.mod.deprecated', nil, nil, 'strikethrough')
  hi('LspReferenceText', nil, 'line')
  link('LspReferenceText', 'LspReferenceRead LspReferenceTarget')
  hi('LspReferenceWrite', nil, 'focus', 'underline', 'func')
  hi('LspInlayHint', 'comment', 'line', 'italic')
  hi('LspCodeLens', 'comment', nil, 'italic')
  link('NonText', 'LspCodeLensSeparator')
  link('MatchParen', 'LspSignatureActiveParameter')

  local diagnostics = {
    Error = { 'red', 'remove' },
    Warn = { 'warn', 'warning' },
    Info = { 'changed', 'change' },
    Hint = { 'hint_fg', 'hint' },
    Ok = { 'added', 'add' },
  }
  for severity, colors in pairs(diagnostics) do
    local base = 'Diagnostic' .. severity
    hi(base, colors[1])
    link(base, 'DiagnosticSign' .. severity .. ' DiagnosticFloating' .. severity)
    hi('DiagnosticUnderline' .. severity, nil, nil, 'undercurl', colors[1])
    hi('DiagnosticVirtualText' .. severity, colors[1], colors[2])
    link(base, 'DiagnosticVirtualLines' .. severity)
  end
  hi('DiagnosticUnnecessary', 'comment', nil, 'italic')
  hi('DiagnosticDeprecated', nil, nil, 'strikethrough')

  -- Diffs and Git
  hi('Added', 'added')
  hi('Changed', 'changed')
  hi('Removed', 'red')
  hi('DiffAdd', nil, 'add', nil, nil, 'bright')
  hi('DiffDelete', 'red', 'remove')
  hi('DiffChange', nil, 'change')
  hi('DiffText', 'bright', 'word', 'bold')
  hi('DiffTextAdd', 'bright', 'focus', 'bold')
  link('Added', 'diffAdded @diff.plus GitSignsAdd GitSignsUntracked MiniDiffSignAdd')
  link('Changed', 'diffChanged @diff.delta GitSignsChange MiniDiffSignChange')
  link('Removed', 'diffRemoved @diff.minus GitSignsDelete GitSignsTopdelete MiniDiffSignDelete')
  link('Type', 'diffFile diffNewFile diffOldFile')
  link('Changed', 'GitSignsChangedelete')
  link('Special', 'diffLine diffIndexLine')
  link('DiffAdd', 'GitSignsAddLn GitSignsAddPreview')
  link('DiffChange', 'GitSignsChangeLn')
  link('DiffDelete', 'GitSignsDeleteLn GitSignsDeletePreview')
  link('DiffText', 'GitSignsChangeInline GitSignsAddInline GitSignsDeleteInline')

  -- Pickers, file trees, guides, completion and navigation
  link('NormalFloat', 'TelescopeNormal SnacksPickerNormal BlinkCmpMenu BlinkCmpDoc')
  link('FloatBorder', 'TelescopeBorder SnacksPickerBorder BlinkCmpMenuBorder BlinkCmpDocBorder LspInfoBorder')
  link('FloatTitle', 'TelescopeTitle SnacksPickerTitle')
  link('PmenuSel', 'TelescopeSelection SnacksPickerListCursorLine BlinkCmpMenuSelection MiniPickMatchCurrent')
  link('PmenuMatch', 'TelescopeMatching SnacksPickerMatch BlinkCmpLabelMatch CmpItemAbbrMatch')
  link('PmenuMatch', 'CmpItemAbbrMatchFuzzy MiniPickMatchRanges')
  link('Title', 'TelescopeSelectionCaret TelescopePromptPrefix SnacksPickerPrompt')
  link('Comment', 'CmpItemMenu BlinkCmpLabelDescription')
  hi('CmpItemAbbrDeprecated BlinkCmpLabelDeprecated', 'comment', nil, 'strikethrough')
  link('PreInsert', 'BlinkCmpGhostText CopilotSuggestion CodeiumSuggestion')
  link('Identifier', 'CmpItemAbbr BlinkCmpLabel')
  for kind, group in pairs {
    Function = 'Function',
    Method = 'Function',
    Constructor = 'Type',
    Field = 'Special',
    Property = 'Special',
    Variable = 'Identifier',
    Constant = 'Constant',
    Value = 'Constant',
    Class = 'Type',
    Struct = 'Type',
    Interface = 'Type',
    Enum = 'Type',
    Module = 'Special',
    Keyword = 'Keyword',
    Text = 'String',
    Snippet = 'Special',
    File = 'Identifier',
    Folder = 'Directory',
  } do
    link(group, 'CmpItemKind' .. kind .. ' BlinkCmpKind' .. kind)
  end
  local sidebar = name:sub(1, 1):upper() .. name:sub(2) .. 'Sidebar'
  hi(sidebar, 'fg', not opt.transparent and 'inset' or nil)
  link(sidebar, 'NeoTreeNormal NeoTreeNormalNC NvimTreeNormal NvimTreeNormalNC')
  link('Directory', 'NeoTreeDirectoryName NvimTreeFolderName MiniFilesDirectory OilDir')
  link('Title', 'NeoTreeRootName NvimTreeRootFolder NvimTreeOpenedFolderName')
  link('Added', 'NeoTreeGitAdded NvimTreeGitNew')
  link('Changed', 'NeoTreeGitModified NvimTreeGitDirty')
  link('Removed', 'NeoTreeGitDeleted NvimTreeGitDeleted')
  link('Comment', 'NeoTreeGitIgnored NvimTreeGitIgnored WhichKeySeparator')
  link('Whitespace', 'IblIndent IblWhitespace SnacksIndent NeoTreeIndentMarker NvimTreeIndentMarker')
  link('LineNr', 'IblScope SnacksIndentScope MiniIndentscopeSymbol')
  link('Special', 'WhichKeyGroup LazySpecial')
  link('Function', 'WhichKey WhichKeyIcon')
  link('Identifier', 'WhichKeyDesc')
  link('CurSearch', 'FlashCurrent MiniJump')
  link('Search', 'FlashMatch')
  link('@comment.error', 'FlashLabel')
  link('Comment', 'FlashBackdrop')
  link('TabLineSel', 'LazyButtonActive')
  link('TabLine', 'LazyButton')
  hi('MiniStatuslineModeNormal', 'bg', 'func', 'bold')
  hi('MiniStatuslineModeInsert', 'bg', 'added', 'bold')
  hi('MiniStatuslineModeVisual', 'bg', 'constant', 'bold')
  hi('MiniStatuslineModeReplace', 'bg', 'red', 'bold')
  hi('MiniStatuslineModeCommand', 'bg', 'warn', 'bold')
  link('StatusLine', 'MiniStatuslineFilename MiniStatuslineFileinfo')
  link('StatusLineNC', 'MiniStatuslineInactive')

  return hi, link
end

return M
