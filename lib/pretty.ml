open Ast

let rec type_at context = function
  | TInt -> "int" | TBool -> "bool" | TString -> "string" | TUnit -> "unit"
  | TList ty -> parenthesize (context > 3) (type_at 3 ty ^ " list")
  | TTuple (a, b) -> parenthesize (context > 2) (type_at 3 a ^ " * " ^ type_at 2 b)
  | TFun (a, b) -> parenthesize (context > 1) (type_at 2 a ^ " -> " ^ type_at 1 b)
and parenthesize required text = if required then "(" ^ text ^ ")" else text

let ty = type_at 0

let rec pattern = function
  | PWild -> "_" | PVar name -> name | PInt n -> string_of_int n
  | PBool b -> string_of_bool b | PString s -> Printf.sprintf "%S" s
  | PNil -> "[]"
  | PCons (a, b) -> Printf.sprintf "(%s :: %s)" (pattern a) (pattern b)
  | PTuple (a, b) -> Printf.sprintf "(%s, %s)" (pattern a) (pattern b)

let rec expr = function
  | EInt n -> string_of_int n | EBool b -> string_of_bool b
  | EString s -> Printf.sprintf "%S" s | EUnit -> "()" | EVar name -> name
  | EUnop (op, operand) -> "(" ^ unop_symbol op ^ expr operand ^ ")"
  | EBinop (op, a, b) -> Printf.sprintf "(%s %s %s)" (expr a) (binop_symbol op) (expr b)
  | EIf (condition, yes, no) ->
      Printf.sprintf "(if %s then %s else %s)" (expr condition) (expr yes) (expr no)
  | ELet (name, binding, body) ->
      Printf.sprintf "(let %s = %s in %s)" name (expr binding) (expr body)
  | ELetRec (name, parameter, arg_ty, result_ty, binding, body) ->
      Printf.sprintf "(let rec %s (%s : %s) : %s = %s in %s)"
        name parameter (ty arg_ty) (ty result_ty) (expr binding) (expr body)
  | EFun (name, annotation, body) ->
      Printf.sprintf "(fun (%s : %s) -> %s)" name (ty annotation) (expr body)
  | EApp (fn, arg) -> Printf.sprintf "(%s %s)" (expr fn) (expr arg)
  | ENil -> "[]"
  | ECons (head, tail) -> Printf.sprintf "(%s :: %s)" (expr head) (expr tail)
  | ETuple (a, b) -> Printf.sprintf "(%s, %s)" (expr a) (expr b)
  | EMatch (subject, arms) ->
      let arm (pat, body) = Printf.sprintf " | %s -> %s" (pattern pat) (expr body) in
      "(match " ^ expr subject ^ " with" ^ String.concat "" (List.map arm arms) ^ ")"

let rec value = function
  | Eval.VInt n -> string_of_int n | Eval.VBool b -> string_of_bool b
  | Eval.VString s -> Printf.sprintf "%S" s | Eval.VUnit -> "()"
  | Eval.VClosure _ | Eval.VRecClosure _ -> "<function>"
  | Eval.VTuple (a, b) -> Printf.sprintf "(%s, %s)" (value a) (value b)
  | Eval.VNil -> "[]"
  | Eval.VCons _ as list ->
      let rec elements acc = function
        | Eval.VNil -> "[" ^ String.concat "; " (List.rev acc) ^ "]"
        | Eval.VCons (head, tail) -> elements (value head :: acc) tail
        | tail -> "(" ^ String.concat " :: " (List.rev (value tail :: acc)) ^ ")"
      in
      elements [] list
