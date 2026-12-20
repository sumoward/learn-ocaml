type t =
  | Lex_error of int * string
  | Parse_error of int * string
  | Type_error of string
  | Runtime_error of string

val to_string : t -> string
val ( let* ) : ('a, 'e) result -> ('a -> ('b, 'e) result) -> ('b, 'e) result
