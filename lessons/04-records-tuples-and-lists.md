# 4. Records, tuples, and lists

In [`lib/token.mli`](../lib/token.mli), `located` is an OCaml **record**:
the named fields are `token` and `offset`. Compare that with the
**tuple** `(subpattern, body)` for each arm in `Ast.EMatch`. Use field names
when labels communicate more than positions; use a pair when the two positions
are clear in context. Don't confuse either with a list, which has any length
and a single element type.

MiniML offers pairs and persistent lists, not records.
[lists.mlm](../examples/lists.mlm) matches on a pair whose second component
is a list. `h :: t` separates the head from the tail; `[]` identifies the
empty case. The [REPL](../bin/main.ml) command `:ast [1; 2]` shows the cons
tree `(1 :: (2 :: []))`. The [tests](../test/test_learn_ocaml.ml) check both the
`located` token offsets and the parser's list desugaring.

- **JavaScript:** Objects give fields names and arrays can hold mixed
  values. OCaml records have declared fields; an OCaml list is homogeneous.
- **Java:** A Java record is a similar named product; OCaml also has
  built-in tuples and persistent singly linked lists.
- **Python:** Python also has tuples; its usual mutable list supports
  indexing, whereas OCaml `::` prepends one node and shares the old tail.
- **Ruby:** Arrays and hashes can cover these same roles; OCaml chooses
  different static types for positional products, lists, and named records.

**Try it:** Match on a pair with an empty list, then change it to a populated
list. Which arm runs, and what can you infer about the head's type?

```miniml
match ("items", []) with | (name, []) -> name | (_, h :: _) -> h ^ "!"
```
