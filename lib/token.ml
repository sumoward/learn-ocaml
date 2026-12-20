type t =
  | Int of int | Bool of bool | String of string | Ident of string
  | Let | Rec | In | Fun | If | Then | Else | Match | With
  | TInt | TBool | TString | TUnit | TList | Not | Mod
  | Plus | Minus | Star | Slash | Eq | Ne | Lt | Le | Gt | Ge
  | And | Or | Caret | Cons | Arrow | Pipe | Colon | Semi | Comma
  | LParen | RParen | LBracket | RBracket | Wild | Eof

type located = { token : t; offset : int }

let to_string = function
  | Int n -> string_of_int n | Bool b -> string_of_bool b
  | String s -> Printf.sprintf "%S" s | Ident name -> name
  | Let -> "let" | Rec -> "rec" | In -> "in" | Fun -> "fun"
  | If -> "if" | Then -> "then" | Else -> "else" | Match -> "match" | With -> "with"
  | TInt -> "int" | TBool -> "bool" | TString -> "string" | TUnit -> "unit"
  | TList -> "list" | Not -> "not" | Mod -> "mod"
  | Plus -> "+" | Minus -> "-" | Star -> "*" | Slash -> "/"
  | Eq -> "=" | Ne -> "<>" | Lt -> "<" | Le -> "<=" | Gt -> ">" | Ge -> ">="
  | And -> "&&" | Or -> "||" | Caret -> "^" | Cons -> "::" | Arrow -> "->"
  | Pipe -> "|" | Colon -> ":" | Semi -> ";" | Comma -> ","
  | LParen -> "(" | RParen -> ")" | LBracket -> "[" | RBracket -> "]"
  | Wild -> "_" | Eof -> "end of input"
