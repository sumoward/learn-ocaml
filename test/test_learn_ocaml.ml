open Learn_ocaml
open Ast

type stage = Lex | Parse | Type | Runtime

let stage = function
  | Error.Lex_error _ -> Lex | Error.Parse_error _ -> Parse
  | Error.Type_error _ -> Type | Error.Runtime_error _ -> Runtime

let equal ?(show = fun _ -> "<different value>") expected actual =
  if actual <> expected then
    failwith (Printf.sprintf "expected %s, got %s" (show expected) (show actual))

let successful = function
  | Ok value -> value
  | Error error -> failwith (Error.to_string error)

let rejected expected = function
  | Error error when stage error = expected -> ()
  | Error error -> failwith ("wrong failure stage: " ^ Error.to_string error)
  | Ok _ -> failwith "expected an error, got success"

let tokens source =
  List.map (fun (t : Token.located) -> t.token) (successful (Lexer.lex source))

let lex_tests =
  let open Token in
  [ "lex: keywords, literal values, and identifiers", (fun () ->
      equal [Let; Rec; Ident "f_2'"; In; Fun; If; Bool true; Then; Bool false;
             Else; Match; With; TInt; TBool; TString; TUnit; TList; Not; Mod;
             Wild; Ident "letter"; Int 12; Eof]
        (tokens "let rec f_2' in fun if true then false else match with int bool string unit list not mod _ letter 12"));
    "lex: operators and delimiters", (fun () ->
      equal [Plus; Minus; Star; Slash; Eq; Ne; Lt; Le; Gt; Ge; And; Or; Caret; Cons;
             Arrow; Pipe; Colon; Semi; Comma; LParen; RParen; LBracket; RBracket; Eof]
        (tokens "+ - * / = <> < <= > >= && || ^ :: -> | : ; , ( ) [ ]"));
    "lex: nested comments and byte offsets", (fun () ->
      equal [{token = Int 1; offset = 14}; {token = Eof; offset = 15}]
        (successful (Lexer.lex "(* (* a *) *) 1")));
    "lex: escaped string", (fun () ->
      equal [Token.String "a\n\t\r\b\"\\A"; Eof] (tokens {| "a\n\t\r\b\"\\\065" |}));
    "lex: whitespace only", (fun () -> equal [Eof] (tokens " \t\r\n"));
    "lex: unexpected character", (fun () -> rejected Lex (Lexer.lex "1 @ 2"));
    "lex: unterminated nested comment", (fun () -> rejected Lex (Lexer.lex "(* (* *)"));
    "lex: unterminated string", (fun () -> rejected Lex (Lexer.lex {|"hello|}));
    "lex: unknown string escape", (fun () -> rejected Lex (Lexer.lex {|"\q"|}));
    "lex: integer overflow", (fun () -> rejected Lex (Lexer.lex (String.make 100 '9')));
  ]

let parsed source expected () = equal ~show:Pretty.expr expected (successful (Interpreter.parse source))
let parse_error source () = rejected Parse (Interpreter.parse source)

let parse_tests =
  [ "parse: multiplication before addition and left associativity",
      parsed "8 - 2 + 3 * 4" (EBinop (Add, EBinop (Sub, EInt 8, EInt 2), EBinop (Mul, EInt 3, EInt 4)));
    "parse: application before arithmetic and left associativity",
      parsed "f 1 2 + 3" (EBinop (Add, EApp (EApp (EVar "f", EInt 1), EInt 2), EInt 3));
    "parse: right-associative cons",
      parsed "1 :: 2 :: []" (ECons (EInt 1, ECons (EInt 2, ENil)));
    "parse: list sugar and tuples",
      parsed "([1; 2; 3], ())"
        (ETuple (ECons (EInt 1, ECons (EInt 2, ECons (EInt 3, ENil))), EUnit));
    "parse: function and annotation precedence",
      parsed "fun (x : int list * string -> bool -> unit) -> x"
        (EFun ("x", TFun (TTuple (TList TInt, TString), TFun (TBool, TUnit)), EVar "x"));
    "parse: recursive binding",
      parsed "let rec f (x : int) : int = x in f 1"
        (ELetRec ("f", "x", TInt, TInt, EVar "x", EApp (EVar "f", EInt 1)));
    "parse: tuple, cons and wildcard patterns",
      parsed "match x with | (h :: _, true) -> h | ([], y) -> 0"
        (EMatch (EVar "x",
                 [PTuple (PCons (PVar "h", PWild), PBool true), EVar "h";
                  PTuple (PNil, PVar "y"), EInt 0]));
    "parse: empty input", parse_error "";
    "parse: trailing input", parse_error "1 ; 2";
    "parse: missing parameter annotation", parse_error "fun (x) -> x";
    "parse: missing match arm", parse_error "match 0 with";
    "parse: trailing list separator", parse_error "[1;]";
  ]

let typed source expected () =
  let expression = successful (Interpreter.parse source) in
  equal ~show:Pretty.ty expected (successful (Interpreter.typecheck expression))

let type_error source () =
  rejected Type (Interpreter.typecheck (successful (Interpreter.parse source)))

let type_tests =
  [ "type: literals, comparisons, booleans, and unit",
      typed "(not (3 mod 2 = 0) && true || false, ())" (TTuple (TBool, TUnit));
    "type: string concatenation", typed {| "a" ^ "b" |} TString;
    "type: unary negation and arithmetic", typed "-2 + 4 / 2" TInt;
    "type: binding, shadowing, and conditionals",
      typed "let x = true in if x then let x = 1 in x else 0" TInt;
    "type: function and application",
      typed "(fun (x : int) -> fun (y : bool) -> (x, y)) 1" (TFun (TBool, TTuple (TInt, TBool)));
    "type: recursive signature", typed "let rec f (x : int) : bool = x = 0 in f" (TFun (TInt, TBool));
    "type: empty list from application context", typed "(fun (xs : int list) -> xs) []" (TList TInt);
    "type: empty branch from list context", typed "if true then [] else 1 :: []" (TList TInt);
    "type: patterns bind variables at the right type",
      typed {|match (["x"], true) with | (h :: _, true) -> h | (_, _) -> "empty"|} TString;
    "type: string and integer patterns",
      typed {|match ("ok", -1) with ("ok", -1) -> 1 | _ -> 0|} TInt;
    "type: unbound variable", type_error "absent";
    "type: arithmetic rejects booleans", type_error "true + 1";
    "type: condition must be boolean", type_error "if () then 1 else 2";
    "type: if branch mismatch", type_error {|if false then 1 else "x"|};
    "type: recursive return mismatch", type_error "let rec f (x : int) : bool = x in f";
    "type: function argument mismatch", type_error "(fun (x : int) -> x) false";
    "type: calling a non-function", type_error "1 2";
    "type: heterogeneous list", type_error "[1; true]";
    "type: non-list cons tail", type_error "1 :: 2";
    "type: ambiguous empty list", type_error "[]";
    "type: match subject mismatch", type_error "match true with 1 -> 0 | _ -> 1";
    "type: match arm mismatch", type_error "match true with true -> 0 | false -> false";
    "type: duplicate pattern binder", type_error "match (1, 2) with (x, x) -> x";
    "type: equality rejects nested functions", type_error
      "(1, [fun (x : int) -> x]) = (1, [fun (x : int) -> x])";
    "type: equality rechecks a list constrained later", type_error
      "let xs = [] in let same = xs = [] in (fun (fs : (int -> int) list) -> same) xs";
    "type: unification rejects an infinite type", type_error "let xs = [] in xs :: xs";
  ]

let value source expected () =
  let _, result = successful (Interpreter.run_string source) in
  equal ~show:Fun.id expected (Pretty.value result)

let run_error expected source () = rejected expected (Interpreter.run_string source)

let eval_tests =
  [ "eval: lexical closure captures the definition scope",
      value "let x = 5 in let f = fun (y : int) -> x + y in let x = 99 in f 3" "8";
    "eval: curried recursion captures the definition scope",
      value "let base = 2 in let rec f (n : int) : int -> int = fun (x : int) -> if n = 0 then x else f (n - 1) (x + base) in let base = 50 in f 3 4" "10";
    "eval: unbounded non-tail recursion returns a runtime error",
      run_error Runtime "let rec loop (n : int) : int = 1 + loop n in loop 0";
    "eval: tail recursion does not exhaust the evaluation depth budget",
      value "let rec down (n : int) : int = if n = 0 then n else down (n - 1) in down 10000" "0";
    "eval: list cases, first arm wins",
      value "match [1; 2] with | h :: _ -> h | _ -> 0" "1";
    "eval: unsuccessful pattern bindings do not escape",
      value "let x = 9 in match (2, false) with | (x, true) -> x | _ -> x" "9";
    "eval: empty list case", value "match [] with | [] -> 7 | _ -> 0" "7";
    "eval: typed empty list returns []", value "(fun (xs : int list) -> xs) []" "[]";
    "eval: short circuit && and ||",
      value "(false && 1 / 0 = 0, true || 1 / 0 = 0)" "(false, true)";
    "eval: right-hand && tail call retains the depth budget",
      value "let rec down (n : int) : bool = n > 0 && down (n - 1) in down 10000" "false";
    "eval: right-hand || tail call retains the depth budget",
      value "let rec down (n : int) : bool = n = 0 || down (n - 1) in down 10000" "true";
    "eval: unchecked AST still requires a boolean right-hand operand", (fun () ->
      rejected Runtime (Eval.eval (EBinop (And, EBool true, EIf (EBool true, EInt 1, EInt 2)))));
    "eval: only the selected if branch runs", value "if true then 8 else 1 / 0" "8";
    "eval: structural equality and inequality",
      value {| (("a", [1; 2]) = ("a", [1; 2]), [1] <> [2]) |} "(true, true)";
    "eval: remainder and unary minus", value "(-7) mod 3" "-1";
    "eval: division by zero", run_error Runtime "10 / 0";
    "eval: modulo by zero", run_error Runtime "10 mod 0";
    "eval: non-exhaustive match", run_error Runtime "match 2 with | 1 -> true";
    "pipeline: type error is reported before a runtime error",
      run_error Type "let x = 1 / 0 in x + false";
    "pipeline: missing file", (fun () -> rejected Runtime (Interpreter.run_file ""));
  ]

let example_tests =
  let example name expected =
    ("example: " ^ name), (fun () ->
        let _, result = successful (Interpreter.run_file ("../examples/" ^ name ^ ".mlm")) in
        equal ~show:Fun.id expected (Pretty.value result))
  in
  [example "factorial" "720"; example "lists" {|("numbers", (2, 3))|};
   example "higher_order" "30"]

let () =
  let tests = lex_tests @ parse_tests @ type_tests @ eval_tests @ example_tests in
  let failures = List.fold_left (fun failures (name, check) ->
      try
        check ();
        Printf.printf "PASS %s\n%!" name;
        failures
      with error ->
        Printf.printf "FAIL %s: %s\n%!" name (Printexc.to_string error);
        failures + 1) 0 tests
  in
  Printf.printf "%d passed, %d failed\n" (List.length tests - failures) failures;
  if failures <> 0 then exit 1
