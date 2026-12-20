open Learn_ocaml

let usage =
  "Usage: learn_ocaml [demo | run <file> | check <file> | repl | --help]"

let report render = function
  | Ok result -> print_endline (render result); 0
  | Error error -> prerr_endline (Error.to_string error); 1

let render (ty, value) = Pretty.value value ^ " : " ^ Pretty.ty ty

let demo_cases =
  [ "Arithmetic and strings",
    {|(2 + 3 * 4, "Mini" ^ "ML")|};
    "Recursive factorial",
    {|let rec fact (n : int) : int =
  if n = 0 then 1 else n * fact (n - 1)
in fact 6|};
    "Higher-order map, filter, and fold",
    {|let rec map (f : int -> int) : int list -> int list =
  fun (xs : int list) ->
    match xs with | [] -> [] | h :: t -> f h :: map f t
in
let rec filter (keep : int -> bool) : int list -> int list =
  fun (xs : int list) ->
    match xs with | [] -> [] | h :: t ->
      if keep h then h :: filter keep t else filter keep t
in
let rec fold (step : int -> int -> int) : int -> int list -> int =
  fun (acc : int) -> fun (xs : int list) ->
    match xs with | [] -> acc | h :: t -> fold step (step acc h) t
in
let doubled = map (fun (x : int) -> x * 2) [1; 2; 3; 4] in
let kept = filter (fun (x : int) -> x > 4) doubled in
(kept, fold (fun (acc : int) -> fun (x : int) -> acc + x) 0 kept)|};
    "Patterns on tuples and lists",
    {|match ("first", [3; 5]) with
| (label, head :: _) -> (label ^ ": non-empty", head)
| (_, []) -> ("empty", 0)|};
  ]

let demo () =
  print_endline "MiniML — a tiny typed functional language";
  let failed = ref false in
  List.iter (fun (title, source) ->
      Printf.printf "\n-- %s --\n%s\n" title source;
      if report render (Interpreter.run_string source) <> 0 then failed := true)
    demo_cases;
  let source = "let doomed = 1 / 0 in doomed + true" in
  Printf.printf "\n-- Static error before evaluation --\n%s\n" source;
  match Interpreter.run_string source with
  | Error (Error.Type_error _ as error) ->
      Printf.printf "Rejected before evaluation: %s\n" (Error.to_string error);
      if !failed then 1 else 0
  | unexpected ->
      ignore (report render unexpected);
      prerr_endline "Expected the type checker to reject the example";
      1

let repl_help () =
  print_endline "Enter one MiniML expression per line.";
  print_endline ":type <expr>   Type-check without evaluating";
  print_endline ":ast <expr>    Show the parsed expression";
  print_endline ":help          Show this help";
  print_endline ":quit          Exit"

let repl () =
  let check source =
    Result.bind (Interpreter.parse source) Interpreter.typecheck
  in
  let rec loop () =
    print_string "miniml> ";
    flush stdout;
    match read_line () with
    | exception End_of_file -> print_newline (); 0
    | input ->
        let line = String.trim input in
        let boundary = String.index_opt line ' ' in
        let command, argument =
          match boundary with
          | None -> line, ""
          | Some i -> String.sub line 0 i, String.trim (String.sub line (i + 1) (String.length line - i - 1))
        in
        match command, argument with
        | ":quit", "" -> 0
        | ":help", "" -> repl_help (); loop ()
        | ":type", _ -> ignore (report Pretty.ty (check argument)); loop ()
        | ":ast", _ -> ignore (report Pretty.expr (Interpreter.parse argument)); loop ()
        | "", _ -> loop ()
        | command, _ when command.[0] = ':' ->
            prerr_endline "Unknown command; use :help";
            loop ()
        | _ -> ignore (report render (Interpreter.run_string line)); loop ()
  in
  print_endline "MiniML REPL — :help for commands";
  loop ()

let () =
  exit (match Array.to_list Sys.argv with
    | [_] | [_; "demo"] -> demo ()
    | [_; "run"; file] -> report render (Interpreter.run_file file)
    | [_; "check"; file] -> report Pretty.ty (Interpreter.check_file file)
    | [_; "repl"] -> repl ()
    | [_; "--help"] -> print_endline usage; 0
    | _ -> prerr_endline usage; 2)
