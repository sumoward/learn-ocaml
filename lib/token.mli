type t =
  | Int of int | Bool of bool | String of string | Ident of string
  | Let | Rec | In | Fun | If | Then | Else | Match | With
  | TInt | TBool | TString | TUnit | TList | Not | Mod
  | Plus | Minus | Star | Slash | Eq | Ne | Lt | Le | Gt | Ge
  | And | Or | Caret | Cons | Arrow | Pipe | Colon | Semi | Comma
  | LParen | RParen | LBracket | RBracket | Wild | Eof

type located = { token : t; offset : int }

val to_string : t -> string
