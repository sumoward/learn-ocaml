open Token

exception Invalid_token of int * string

let keyword = function
  | "true" -> Bool true | "false" -> Bool false
  | "let" -> Let | "rec" -> Rec | "in" -> In | "fun" -> Fun
  | "if" -> If | "then" -> Then | "else" -> Else | "match" -> Match | "with" -> With
  | "int" -> TInt | "bool" -> TBool | "string" -> TString | "unit" -> TUnit
  | "list" -> TList | "not" -> Not | "mod" -> Mod | "_" -> Wild
  | name -> Ident name

let digit = function '0' .. '9' -> true | _ -> false
let ident_start = function 'a' .. 'z' | 'A' .. 'Z' | '_' -> true | _ -> false
let ident_char c = ident_start c || digit c || c = '\''

let lex source =
  let length = String.length source in
  let fail i message = raise (Invalid_token (i, message)) in
  let next_is i c = i + 1 < length && source.[i + 1] = c in
  let rec span accepts i =
    if i < length && accepts source.[i] then span accepts (i + 1) else i
  in
  let rec comment start depth i =
    if i = length then fail start "unterminated comment";
    match source.[i] with
    | '(' when next_is i '*' -> comment start (depth + 1) (i + 2)
    | '*' when next_is i ')' ->
        if depth = 1 then i + 2 else comment start (depth - 1) (i + 2)
    | _ -> comment start depth (i + 1)
  in
  let read_string start =
    let buffer = Buffer.create 16 in
    let rec loop i =
      if i = length then fail start "unterminated string";
      match source.[i] with
      | '"' -> String (Buffer.contents buffer), i + 1
      | '\\' ->
          if i + 1 = length then fail start "unterminated string";
          let escaped, next =
            match source.[i + 1] with
            | '"' -> '"', i + 2 | '\\' -> '\\', i + 2
            | 'n' -> '\n', i + 2 | 'r' -> '\r', i + 2
            | 't' -> '\t', i + 2 | 'b' -> '\b', i + 2
            | c when digit c ->
                if i + 3 >= length || not (digit source.[i + 2] && digit source.[i + 3])
                then fail i "expected three decimal digits in escape";
                let byte = int_of_string (String.sub source (i + 1) 3) in
                if byte > 255 then fail i "decimal escape exceeds 255";
                Char.chr byte, i + 4
            | c -> fail i (Printf.sprintf "unknown string escape %C" c)
          in
          Buffer.add_char buffer escaped;
          loop next
      | c ->
          Buffer.add_char buffer c;
          loop (i + 1)
    in
    loop (start + 1)
  in
  let rec scan i acc =
    let emit token next = scan next ({ token; offset = i } :: acc) in
    if i = length then List.rev ({ token = Eof; offset = i } :: acc)
    else
      match source.[i] with
      | ' ' | '\t' | '\r' | '\n' -> scan (i + 1) acc
      | '(' when next_is i '*' -> scan (comment i 1 (i + 2)) acc
      | c when digit c ->
          let next = span digit (i + 1) in
          (match int_of_string_opt (String.sub source i (next - i)) with
           | Some n -> emit (Int n) next
           | None -> fail i "integer literal out of range")
      | c when ident_start c ->
          let next = span ident_char (i + 1) in
          emit (keyword (String.sub source i (next - i))) next
      | '"' ->
          let token, next = read_string i in
          emit token next
      | '-' when next_is i '>' -> emit Arrow (i + 2)
      | '<' when next_is i '=' -> emit Le (i + 2)
      | '<' when next_is i '>' -> emit Ne (i + 2)
      | '>' when next_is i '=' -> emit Ge (i + 2)
      | '&' when next_is i '&' -> emit And (i + 2)
      | '|' when next_is i '|' -> emit Or (i + 2)
      | ':' when next_is i ':' -> emit Cons (i + 2)
      | '+' -> emit Plus (i + 1) | '-' -> emit Minus (i + 1)
      | '*' -> emit Star (i + 1) | '/' -> emit Slash (i + 1)
      | '=' -> emit Eq (i + 1) | '<' -> emit Lt (i + 1) | '>' -> emit Gt (i + 1)
      | '^' -> emit Caret (i + 1) | '|' -> emit Pipe (i + 1)
      | ':' -> emit Colon (i + 1) | ';' -> emit Semi (i + 1) | ',' -> emit Comma (i + 1)
      | '(' -> emit LParen (i + 1) | ')' -> emit RParen (i + 1)
      | '[' -> emit LBracket (i + 1) | ']' -> emit RBracket (i + 1)
      | c -> fail i (Printf.sprintf "unexpected character %C" c)
  in
  try Ok (scan 0 []) with Invalid_token (i, message) -> Error (Error.Lex_error (i, message))
