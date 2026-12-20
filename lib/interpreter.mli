val parse : string -> (Ast.expr, Error.t) result
val typecheck : Ast.expr -> (Ast.ty, Error.t) result
val eval : Ast.expr -> (Eval.value, Error.t) result
val run_string : string -> (Ast.ty * Eval.value, Error.t) result
val run_file : string -> (Ast.ty * Eval.value, Error.t) result
val check_file : string -> (Ast.ty, Error.t) result
