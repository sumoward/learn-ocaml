open Ast

module Scope = Env.String_env

type value =
  | VInt of int | VBool of bool | VString of string | VUnit
  | VNil | VCons of value * value | VTuple of value * value
  | VClosure of string * Ast.expr * value Env.String_env.t
  | VRecClosure of string * string * Ast.expr * value Env.String_env.t

let ( let* ) = Error.( let* )
let fail message = Error (Error.Runtime_error message)

let rec matches scope pattern value =
  match pattern, value with
  | PWild, _ -> Some scope
  | PVar name, value -> Some (Scope.add name value scope)
  | PInt a, VInt b when a = b -> Some scope
  | PBool a, VBool b when a = b -> Some scope
  | PString a, VString b when a = b -> Some scope
  | PNil, VNil -> Some scope
  | PCons (a, b), VCons (x, y) | PTuple (a, b), VTuple (x, y) ->
      Option.bind (matches scope a x) (fun scope -> matches scope b y)
  | _ -> None

let rec equal lhs rhs =
  match lhs, rhs with
  | (VClosure _ | VRecClosure _), _ | _, (VClosure _ | VRecClosure _) ->
      fail "equality is not defined for functions"
  | VInt a, VInt b -> Ok (a = b)
  | VBool a, VBool b -> Ok (a = b)
  | VString a, VString b -> Ok (a = b)
  | VUnit, VUnit | VNil, VNil -> Ok true
  | VCons (a, b), VCons (x, y) | VTuple (a, b), VTuple (x, y) ->
      let* same = equal a x in
      if same then equal b y else Ok false
  | _ -> Ok false

let binary op lhs rhs =
  match op, lhs, rhs with
  | Add, VInt a, VInt b -> Ok (VInt (a + b))
  | Sub, VInt a, VInt b -> Ok (VInt (a - b))
  | Mul, VInt a, VInt b -> Ok (VInt (a * b))
  | (Div | Mod), VInt _, VInt 0 -> fail "division by zero"
  | Div, VInt a, VInt b -> Ok (VInt (a / b))
  | Mod, VInt a, VInt b -> Ok (VInt (a mod b))
  | Lt, VInt a, VInt b -> Ok (VBool (a < b))
  | Le, VInt a, VInt b -> Ok (VBool (a <= b))
  | Gt, VInt a, VInt b -> Ok (VBool (a > b))
  | Ge, VInt a, VInt b -> Ok (VBool (a >= b))
  | Concat, VString a, VString b -> Ok (VString (a ^ b))
  | (Eq | Ne), _, _ ->
      let* same = equal lhs rhs in
      Ok (VBool (if op = Eq then same else not same))
  | _ -> fail ("invalid operands for " ^ binop_symbol op)

let expect_boolean = function
  | VBool _ as value -> Ok value
  | _ -> fail "expected a boolean operand"

let rec evaluate budget boolean scope expression =
  if budget = 0 then fail "stack overflow"
  else evaluate_within_budget budget boolean scope expression
and evaluate_within_budget budget boolean scope expression =
  let sub expr = evaluate (budget - 1) false scope expr in
  let return value = if boolean then expect_boolean value else Ok value in
  match expression with
  | EInt n -> return (VInt n) | EBool b -> return (VBool b)
  | EString s -> return (VString s) | EUnit -> return VUnit
  | EVar name ->
      (match Scope.find_opt name scope with
       | Some value -> return value
       | None -> fail ("unbound variable " ^ name))
  | EUnop (op, operand) ->
      let* value = sub operand in
      (match op, value with
       | Neg, VInt n -> return (VInt (-n))
       | Not, VBool b -> return (VBool (not b))
       | _ -> fail "invalid unary operand")
  | EBinop ((And | Or as op), left, right) ->
      let* lhs = sub left in
      (match op, lhs with
       | And, VBool false -> Ok (VBool false)
       | Or, VBool true -> Ok (VBool true)
       | _, VBool _ -> evaluate budget true scope right
       | _ -> fail "expected a boolean operand")
  | EBinop (op, left, right) ->
      let* lhs = sub left in
      let* rhs = sub right in
      let* result = binary op lhs rhs in
      return result
  | EIf (condition, yes, no) ->
      let* value = sub condition in
      (match value with
       | VBool true -> evaluate budget boolean scope yes
       | VBool false -> evaluate budget boolean scope no
       | _ -> fail "expected a boolean condition")
  | ELet (name, bound, body) ->
      let* value = sub bound in
      evaluate budget boolean (Scope.add name value scope) body
  | ELetRec (name, param, _, _, body, rest) ->
      let closure = VRecClosure (name, param, body, scope) in
      evaluate budget boolean (Scope.add name closure scope) rest
  | EFun (param, _, body) -> return (VClosure (param, body, scope))
  | EApp (fn, arg) ->
      let* callable = sub fn in
      let* argument = sub arg in
      (match callable with
       | VClosure (param, body, captured) ->
           evaluate budget boolean (Scope.add param argument captured) body
       | VRecClosure (name, param, body, captured) ->
           let recursive = Scope.add name callable captured in
           evaluate budget boolean (Scope.add param argument recursive) body
       | _ -> fail "cannot call a non-function")
  | ENil -> return VNil
  | ECons (head, tail) ->
      let* first = sub head in
      let* rest = sub tail in
      (match rest with
       | VNil | VCons _ -> return (VCons (first, rest))
       | _ -> fail "tail of :: must be a list")
  | ETuple (left, right) ->
      let* a = sub left in
      let* b = sub right in
      return (VTuple (a, b))
  | EMatch (subject, arms) ->
      let* value = sub subject in
      let rec choose = function
        | [] -> fail "non-exhaustive match"
        | (pattern, body) :: rest ->
            (match matches scope pattern value with
             | Some arm_scope -> evaluate budget boolean arm_scope body
             | None -> choose rest)
      in
      choose arms

let max_pending_frames = 4096

let eval expression =
  try evaluate max_pending_frames false Scope.empty expression
  with Stack_overflow -> fail "stack overflow"
