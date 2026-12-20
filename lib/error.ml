type t =
  | Lex_error of int * string
  | Parse_error of int * string
  | Type_error of string
  | Runtime_error of string

let to_string = function
  | Lex_error (offset, message) -> Printf.sprintf "Lex error at byte %d: %s" offset message
  | Parse_error (offset, message) -> Printf.sprintf "Parse error at byte %d: %s" offset message
  | Type_error message -> "Type error: " ^ message
  | Runtime_error message -> "Runtime error: " ^ message

let ( let* ) = Result.bind
