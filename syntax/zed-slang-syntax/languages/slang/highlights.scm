; Slang highlights for the token-only grammar in ../../grammar.
; Word based, like the TextMate / vim syntaxes. For the same node, later patterns win in Zed.

; Words ----------------------------------------------------------------------

(identifier) @variable

; PascalCase -> class / type
((identifier) @type
  (#match? @type "^[A-Z]"))

; ALL_CAPS -> constant
((identifier) @constant
  (#match? @constant "^[A-Z][A-Z0-9_]+$"))

; Built-in types (value.h TYPENAME_*) and native modules (native_module_*.c)
((identifier) @type.builtin
  (#any-of? @type.builtin "Obj" "Nil" "Bool" "Num" "Int" "Float" "Str" "Seq" "Tuple" "Fn" "Class" "File" "Math" "Debug" "Gc" "Perf"))

; Implicit variables: `error` (in catch / try-else) and module globals
((identifier) @variable.special
  (#any-of? @variable.special "error" "__name" "__file_path" "__module_name"))

; `x.name` -> property, `x.name(...)` -> method call
("." . (identifier) @property)
("." . (identifier) @function . (paren_group))

; `name(...)` -> call (PascalCase calls stay types: constructor calls)
((identifier) @function . (paren_group)
  (#match? @function "^[a-z_]"))

; Native functions (vm.natives)
((identifier) @function.builtin . (paren_group)
  (#any-of? @function.builtin "clock" "log" "typeof" "cwd"))

; Declarations
(function_name name: (identifier) @function)
(class_name name: (identifier) @type)
("ctor" @constructor)

; Literals -------------------------------------------------------------------

(comment) @comment
(string) @string
(escape_sequence) @string.escape
(number) @number
["true" "false"] @boolean
"nil" @constant.builtin
["this" "base"] @variable.special

; Keywords -------------------------------------------------------------------

[
  "if" "else" "while" "for" "break" "skip" "ret" "try" "catch" "throw"
  "let" "const" "fn" "cls" "static" "import" "from" "print"
  "and" "or" "not" "is" "in"
] @keyword

; Operators & punctuation ----------------------------------------------------

[
  "..." ".." "->" "++" "--" "+=" "-=" "*=" "/=" "%=" "==" "!=" "<=" ">="
  "=" "<" ">" "+" "-" "*" "/" "%" "!" "?" ":"
] @operator

["(" ")" "[" "]" "{" "}"] @punctuation.bracket

["," "." ";"] @punctuation.delimiter
