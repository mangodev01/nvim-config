[
 "функ"
 "змінна"
 "верни"
] @keyword

[
 "і64"
 "ю64"
 "ф64"
 "стр"
 "бул"
 "ніщо"
] @type

[
 "="
 "+"
 "-"
 "*"
 "/"
 "=="
 "->"
] @operator

[
 "("
 ")"
 "{"
 "}"
 ","
 ":"
 ";"
] @punctuation.bracket

(string) @string
(number) @number
(boolean) @boolean
(comment) @comment

(func_statement
  name: (identifier) @function)

(call_expression
  function: (identifier) @function.call)

(param
  (identifier) @variable.parameter)

(let_statement
  (identifier) @variable)

(identifier) @variable
