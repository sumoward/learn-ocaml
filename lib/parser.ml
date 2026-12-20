open Ast

exception Invalid_syntax of int * string

type input = { mutable remaining : Token.located list; mutable end_offset : int }

let peek input =
  match input.remaining with
  | next :: _ -> next
  | [] -> { Token.token = Eof; offset = input.end_offset }

let current input = (peek input).token

let advance input =
  match input.remaining with
  | next :: rest ->
      input.end_offset <- next.offset;
      input.remaining <- rest
  | [] -> ()

let accept input token =
  if current input = token then (advance input; true) else false

let fail input expected =
  let next = peek input in
  raise (Invalid_syntax
           (next.offset, "expected " ^ expected ^ ", found " ^ Token.to_string next.token))

let expect input token =
  if not (accept input token) then fail input (Token.to_string token)

let identifier input =
  match current input with
  | Token.Ident name -> advance input; name
  | _ -> fail input "an identifier"

let rec parse_type input =
  let lhs = parse_product_type input in
  if accept input Arrow then TFun (lhs, parse_type input) else lhs
and parse_product_type input =
  let lhs = parse_list_type input in
  if accept input Star then TTuple (lhs, parse_product_type input) else lhs
and parse_list_type input =
  let base =
    match current input with
    | Token.TInt -> advance input; TInt
    | Token.TBool -> advance input; TBool
    | Token.TString -> advance input; TString
    | Token.TUnit -> advance input; TUnit
    | Token.LParen ->
        advance input;
        let ty = parse_type input in
        expect input RParen;
        ty
    | _ -> fail input "a type"
  in
  let rec lists ty = if accept input TList then lists (TList ty) else ty in
  lists base

let parameter input =
  expect input LParen;
  let name = identifier input in
  expect input Colon;
  let ty = parse_type input in
  expect input RParen;
  name, ty

let rec pattern input =
  let head = pattern_atom input in
  if accept input Cons then PCons (head, pattern input) else head
and pattern_atom input =
  match current input with
  | Token.Wild -> advance input; PWild
  | Token.Ident name -> advance input; PVar name
  | Token.Int n -> advance input; PInt n
  | Token.Bool b -> advance input; PBool b
  | Token.String s -> advance input; PString s
  | Token.Minus ->
      advance input;
      (match current input with
       | Token.Int n -> advance input; PInt (-n)
       | _ -> fail input "an integer")
  | Token.LBracket ->
      advance input;
      expect input RBracket;
      PNil
  | Token.LParen ->
      advance input;
      let first = pattern input in
      let result = if accept input Comma then PTuple (first, pattern input) else first in
      expect input RParen;
      result
  | _ -> fail input "a pattern"

let operators = function
  | Token.Or -> Some (1, false, `Binary Or)
  | Token.And -> Some (2, false, `Binary And)
  | Token.Eq -> Some (3, false, `Binary Eq) | Token.Ne -> Some (3, false, `Binary Ne)
  | Token.Lt -> Some (3, false, `Binary Lt) | Token.Le -> Some (3, false, `Binary Le)
  | Token.Gt -> Some (3, false, `Binary Gt) | Token.Ge -> Some (3, false, `Binary Ge)
  | Token.Cons -> Some (4, true, `Cons)
  | Token.Caret -> Some (5, true, `Binary Concat)
  | Token.Plus -> Some (6, false, `Binary Add) | Token.Minus -> Some (6, false, `Binary Sub)
  | Token.Star -> Some (7, false, `Binary Mul) | Token.Slash -> Some (7, false, `Binary Div)
  | Token.Mod -> Some (7, false, `Binary Mod)
  | _ -> None

let starts_atom = function
  | Token.Int _ | Token.Bool _ | Token.String _ | Token.Ident _
  | Token.LParen | Token.LBracket -> true
  | _ -> false

let rec expr input =
  match current input with
  | Token.Let -> parse_let input
  | Token.Fun ->
      advance input;
      let name, ty = parameter input in
      expect input Arrow;
      EFun (name, ty, expr input)
  | Token.If ->
      advance input;
      let condition = expr input in
      expect input Then;
      let yes = expr input in
      expect input Else;
      EIf (condition, yes, expr input)
  | Token.Match ->
      advance input;
      let scrutinee = expr input in
      expect input With;
      ignore (accept input Pipe);
      let rec arms acc =
        let p = pattern input in
        expect input Arrow;
        let body = expr input in
        let acc = (p, body) :: acc in
        if accept input Pipe then arms acc else List.rev acc
      in
      EMatch (scrutinee, arms [])
  | _ -> infix input 1
and parse_let input =
  expect input Let;
  let recursive = accept input Rec in
  let name = identifier input in
  if recursive then (
    let param, param_ty = parameter input in
    expect input Colon;
    let return_ty = parse_type input in
    expect input Eq;
    let body = expr input in
    expect input In;
    ELetRec (name, param, param_ty, return_ty, body, expr input))
  else (
    expect input Eq;
    let bound = expr input in
    expect input In;
    ELet (name, bound, expr input))
and infix input minimum =
  let rec loop lhs =
    match operators (current input) with
    | Some (precedence, right_associative, operator) when precedence >= minimum ->
        advance input;
        let rhs = infix input (if right_associative then precedence else precedence + 1) in
        let result = match operator with
          | `Cons -> ECons (lhs, rhs)
          | `Binary op -> EBinop (op, lhs, rhs)
        in
        loop result
    | _ -> lhs
  in
  loop (unary input)
and unary input =
  match current input with
  | Token.Minus -> advance input; EUnop (Neg, unary input)
  | Token.Not -> advance input; EUnop (Not, unary input)
  | _ -> application input
and application input =
  let rec args fn =
    if starts_atom (current input) then args (EApp (fn, atom input)) else fn
  in
  args (atom input)
and atom input =
  match current input with
  | Token.Int n -> advance input; EInt n
  | Token.Bool b -> advance input; EBool b
  | Token.String s -> advance input; EString s
  | Token.Ident name -> advance input; EVar name
  | Token.LParen ->
      advance input;
      if accept input RParen then EUnit
      else
        let first = expr input in
        let result = if accept input Comma then ETuple (first, expr input) else first in
        expect input RParen;
        result
  | Token.LBracket ->
      advance input;
      if accept input RBracket then ENil
      else
        let rec elements acc =
          let item = expr input in
          let acc = item :: acc in
          if accept input Semi then elements acc
          else (
            expect input RBracket;
            List.fold_left (fun tail head -> ECons (head, tail)) ENil acc)
        in
        elements []
  | _ -> fail input "an expression"

let parse tokens =
  let input = { remaining = tokens; end_offset = 0 } in
  try
    let expression = expr input in
    expect input Eof;
    (match input.remaining with
     | [] -> Ok expression
     | _ -> fail input "no tokens after end of input")
  with Invalid_syntax (offset, message) -> Error (Error.Parse_error (offset, message))
