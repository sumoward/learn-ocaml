let ( let* ) = Error.( let* )

let parse source =
  let* tokens = Lexer.lex source in
  Parser.parse tokens

let typecheck = Typecheck.typecheck
let eval = Eval.eval

let run_string source =
  let* expression = parse source in
  let* ty = typecheck expression in
  let* value = eval expression in
  Ok (ty, value)

let read_file path =
  try
    let channel = open_in_bin path in
    Fun.protect ~finally:(fun () -> close_in_noerr channel) (fun () ->
        Ok (really_input_string channel (in_channel_length channel)))
  with
  | Sys_error message -> Error (Error.Runtime_error message)
  | End_of_file -> Error (Error.Runtime_error ("unexpected end of file: " ^ path))

let run_file path =
  let* source = read_file path in
  run_string source

let check_file path =
  let* source = read_file path in
  let* expression = parse source in
  typecheck expression
