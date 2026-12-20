open Ast

module Scope = Env.String_env
module Names = Set.Make (String)

exception Mismatch of string

type inferred =
  | Int | Bool | String | Unit
  | List of inferred | Tuple of inferred * inferred | Fun of inferred * inferred
  | Variable of inferred option ref

let fail message = raise (Mismatch message)
let fresh () = Variable (ref None)

let rec resolve = function
  | Variable { contents = Some ty } -> resolve ty
  | ty -> ty

let rec show ty =
  match resolve ty with
  | Int -> "int" | Bool -> "bool" | String -> "string" | Unit -> "unit"
  | List element -> show element ^ " list"
  | Tuple (left, right) -> "(" ^ show left ^ " * " ^ show right ^ ")"
  | Fun (arg, result) -> "(" ^ show arg ^ " -> " ^ show result ^ ")"
  | Variable _ -> "?"

let rec occurs variable ty =
  match resolve ty with
  | Variable other -> variable == other
  | List element -> occurs variable element
  | Tuple (a, b) | Fun (a, b) -> occurs variable a || occurs variable b
  | Int | Bool | String | Unit -> false

let rec unify context expected actual =
  match resolve expected, resolve actual with
  | Int, Int | Bool, Bool | String, String | Unit, Unit -> ()
  | List a, List b -> unify context a b
  | Tuple (a, b), Tuple (c, d) | Fun (a, b), Fun (c, d) ->
      unify context a c;
      unify context b d
  | Variable a, Variable b when a == b -> ()
  | Variable variable, ty | ty, Variable variable ->
      if occurs variable ty then fail (context ^ ": would require an infinite type");
      variable := Some ty
  | expected, actual ->
      fail (Printf.sprintf "%s: expected %s, got %s" context (show expected) (show actual))

let rec of_annotation = function
  | TInt -> Int | TBool -> Bool | TString -> String | TUnit -> Unit
  | TList ty -> List (of_annotation ty)
  | TTuple (a, b) -> Tuple (of_annotation a, of_annotation b)
  | TFun (a, b) -> Fun (of_annotation a, of_annotation b)

let rec to_type inferred =
  match resolve inferred with
  | Int -> TInt | Bool -> TBool | String -> TString | Unit -> TUnit
  | List ty -> TList (to_type ty)
  | Tuple (a, b) -> TTuple (to_type a, to_type b)
  | Fun (a, b) -> TFun (to_type a, to_type b)
  | Variable _ -> fail "cannot determine the element type of an empty list; give it a typed context"

let rec check_equality ty =
  match resolve ty with
  | Fun _ -> fail "equality is not defined for functions"
  | Tuple (a, b) -> check_equality a; check_equality b
  | List ty -> check_equality ty
  | Int | Bool | String | Unit | Variable _ -> ()

let bind_pattern scope expected pattern =
  let rec bind scope names expected = function
    | PWild -> scope, names
    | PVar name ->
        if Names.mem name names then fail ("duplicate pattern variable " ^ name);
        Scope.add name expected scope, Names.add name names
    | PInt _ -> unify "integer pattern" Int expected; scope, names
    | PBool _ -> unify "boolean pattern" Bool expected; scope, names
    | PString _ -> unify "string pattern" String expected; scope, names
    | PNil -> unify "empty list pattern" (List (fresh ())) expected; scope, names
    | PCons (head, tail) ->
        let element = fresh () in
        unify "cons pattern" (List element) expected;
        let scope, names = bind scope names element head in
        bind scope names expected tail
    | PTuple (left, right) ->
        let a, b = fresh (), fresh () in
        unify "tuple pattern" (Tuple (a, b)) expected;
        let scope, names = bind scope names a left in
        bind scope names b right
  in
  fst (bind scope Names.empty expected pattern)

let typecheck expression =
  let equality_operands = ref [] in
  let rec infer scope = function
    | EInt _ -> Int | EBool _ -> Bool | EString _ -> String | EUnit -> Unit
    | EVar name ->
        (match Scope.find_opt name scope with
         | Some ty -> ty
         | None -> fail ("unbound variable " ^ name))
    | EUnop (op, operand) ->
        let expected, context = match op with
          | Neg -> Int, "unary -" | Not -> Bool, "not"
        in
        unify context expected (infer scope operand);
        expected
    | EBinop (op, left, right) ->
        let inferred_left = infer scope left in
        let inferred_right = infer scope right in
        let context = "operator " ^ binop_symbol op in
        let both expected result =
          unify context expected inferred_left;
          unify context expected inferred_right;
          result
        in
        (match op with
         | Add | Sub | Mul | Div | Mod -> both Int Int
         | Lt | Le | Gt | Ge -> both Int Bool
         | And | Or -> both Bool Bool
         | Concat -> both String String
         | Eq | Ne ->
             unify context inferred_left inferred_right;
             equality_operands := inferred_left :: !equality_operands;
             Bool)
    | EIf (condition, yes, no) ->
        unify "if condition" Bool (infer scope condition);
        let result = infer scope yes in
        unify "if branches" result (infer scope no);
        result
    | ELet (name, bound, body) ->
        infer (Scope.add name (infer scope bound) scope) body
    | ELetRec (name, param, param_ty, return_ty, body, rest) ->
        let arg = of_annotation param_ty in
        let result = of_annotation return_ty in
        let recursive = Scope.add name (Fun (arg, result)) scope in
        unify ("return type of " ^ name) result (infer (Scope.add param arg recursive) body);
        infer recursive rest
    | EFun (name, annotation, body) ->
        let arg = of_annotation annotation in
        Fun (arg, infer (Scope.add name arg scope) body)
    | EApp (fn, arg) ->
        let callable = infer scope fn in
        let actual = infer scope arg in
        let parameter, result = fresh (), fresh () in
        unify "function application" (Fun (parameter, result)) callable;
        unify "function argument" parameter actual;
        result
    | ENil -> List (fresh ())
    | ECons (head, tail) ->
        let result = List (infer scope head) in
        unify "list element or tail" result (infer scope tail);
        result
    | ETuple (a, b) ->
        let left = infer scope a in
        Tuple (left, infer scope b)
    | EMatch (_, []) -> fail "match must have at least one arm"
    | EMatch (subject, arms) ->
        let subject_ty = infer scope subject in
        let result = fresh () in
        List.iter (fun (pat, body) ->
            let arm_scope = bind_pattern scope subject_ty pat in
            unify "match arms" result (infer arm_scope body)) arms;
        result
  in
  try
    let inferred = infer Scope.empty expression in
    List.iter check_equality !equality_operands;
    Ok (to_type inferred)
  with Mismatch message -> Error (Error.Type_error message)
