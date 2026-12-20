type ty =
  | TInt | TBool | TString | TUnit
  | TList of ty
  | TTuple of ty * ty
  | TFun of ty * ty

type pattern =
  | PWild | PVar of string | PInt of int | PBool of bool | PString of string
  | PNil | PCons of pattern * pattern | PTuple of pattern * pattern

type binop =
  | Add | Sub | Mul | Div | Mod | Eq | Ne | Lt | Le | Gt | Ge | And | Or | Concat

type unop = Neg | Not

type expr =
  | EInt of int | EBool of bool | EString of string | EUnit | EVar of string
  | EUnop of unop * expr | EBinop of binop * expr * expr
  | EIf of expr * expr * expr
  | ELet of string * expr * expr
  | ELetRec of string * string * ty * ty * expr * expr
  | EFun of string * ty * expr | EApp of expr * expr
  | ENil | ECons of expr * expr | ETuple of expr * expr
  | EMatch of expr * (pattern * expr) list

let binop_symbol = function
  | Add -> "+" | Sub -> "-" | Mul -> "*" | Div -> "/" | Mod -> "mod"
  | Eq -> "=" | Ne -> "<>" | Lt -> "<" | Le -> "<=" | Gt -> ">" | Ge -> ">="
  | And -> "&&" | Or -> "||" | Concat -> "^"

let unop_symbol = function Neg -> "-" | Not -> "not "
