" browser-UI-test GOML scripts: https://github.com/GuillaumeGomez/browser-UI-test/blob/main/goml-script.md
" Lexical rules follow browser-UI-test's src/parser.js.
if exists("b:current_syntax")
  finish
endif

" before gomlComment: at the same column the later match wins, so `//` beats `/`
syn match   gomlOperator "==\|!=\|<=\|>=\|&&\|||\|[-+*/%<>]"
syn match   gomlComment  "//.*$" contains=@Spell
" single or double quotes, backslash escapes, may span lines
syn region  gomlString   start=+\z(["']\)+ skip=+\\.+ end=+\z1+
" `if`/`else` take no colon; the parser allows spaces before it (`go-to :`)
syn match   gomlCommand  "^\s*\zs[a-z][a-z0-9-]*\ze\s*:"
" parser trims spaces before the closing `|`, but the name must follow `|` directly
syn match   gomlVariable "|[A-Za-z_][A-Za-z0-9_]*\s*|"
" a leading `-` is left to gomlOperator, it's ambiguous with `1-2`
syn match   gomlNumber   "\<\d\+\(\.\d*\)\?"
syn keyword gomlBoolean  true false
syn keyword gomlNull     null
syn keyword gomlKeyword  if else
syn keyword gomlBlock    block
" match, not keyword: CONTAINS clashes with the contains= option
syn match   gomlConstant "\<\(ALL\|CONTAINS\|STARTS_WITH\|ENDS_WITH\|NEAR\)\>"

hi def link gomlComment  Comment
hi def link gomlString   String
hi def link gomlCommand  Function
hi def link gomlVariable Identifier
hi def link gomlNumber   Number
hi def link gomlBoolean  Boolean
hi def link gomlNull     Constant
hi def link gomlKeyword  Conditional
hi def link gomlBlock    Keyword
hi def link gomlConstant Constant
hi def link gomlOperator Operator

let b:current_syntax = "goml"
