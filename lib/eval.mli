type value =
  | VInt of int | VBool of bool | VString of string | VUnit
  | VNil | VCons of value * value | VTuple of value * value
  | VClosure of string * Ast.expr * value Env.String_env.t
  | VRecClosure of string * string * Ast.expr * value Env.String_env.t

val eval : Ast.expr -> (value, Error.t) result
