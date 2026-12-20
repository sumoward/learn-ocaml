# 8. Building a lexer and parser

[`lib/lexer.ml`](../lib/lexer.ml) reads a string into located tokens. It
handles nested comments by tracking depth and recognizes two-character
operators such as `<=` before their shorter prefixes.
[`lib/parser.ml`](../lib/parser.ml) turns tokens into an AST: `atom`
handles literals and delimiters, `application` collects arguments, and
`infix` uses the precedence and associativity in `operators`.

For `2 + 3 * 4`, multiplication is nested inside the addition. For
`1 :: 2 :: []`, cons associates to the right. The bracketed list used in
[higher_order.mlm](../examples/higher_order.mlm) is sugar for the same
`ECons` and `ENil` nodes. The [REPL's `:ast` command](../bin/main.ml) shows
that shape without type checking. The parser [tests](../test/test_learn_ocaml.ml)
compare AST constructors and assert that trailing tokens are not ignored.

- **JavaScript:** A hand-written parser often passes objects with a
  `type` tag; OCaml uses a constructor that declares its payload.
- **Java:** Recursive descent has the same control flow, but closed
  token and AST variants are less verbose than a class per node.
- **Python:** Regexes can recognize simple tokens, but nested comments
  require state in either language; OCaml represents the final tokens
  with typed variants.
- **Ruby:** `StringScanner` can supply a cursor; the OCaml parser here
  consumes a token list and separates that state from the AST it produces.

**Try it:** In the REPL, run `:ast 8 - 2 + 3 * 4` and `:ast [1; 2]`.
Check where the parentheses appear, then try `:ast [1;]` to see a parse error.
