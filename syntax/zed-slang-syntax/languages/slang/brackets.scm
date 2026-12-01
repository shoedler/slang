(paren_group "(" @open ")" @close)
(bracket_group "[" @open "]" @close)
(brace_group "{" @open "}" @close)
((string "\"" @open "\"" @close) (#set! rainbow.exclude))
