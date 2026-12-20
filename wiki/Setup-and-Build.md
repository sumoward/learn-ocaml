# Setup and Build

Use OCaml 4.13 or newer and Dune 2.9 or newer. The interpreter and test
runner use only the standard library.

```sh
# Ubuntu or Debian
sudo apt-get update
sudo apt-get install -y ocaml ocaml-dune

# Or macOS with Homebrew
brew install ocaml dune

# Or with opam installed (new installation)
opam init
opam switch create 4.14.2
eval "$(opam env)"
opam install dune
```

Check with `ocamlc -version` and `dune --version`, then:

```sh
git clone https://github.com/sumoward/learn-ocaml.git
cd learn-ocaml
dune build
dune runtest
dune exec learn_ocaml -- demo
dune exec learn_ocaml -- run examples/factorial.mlm
dune exec learn_ocaml -- check examples/factorial.mlm
dune exec learn_ocaml -- repl
```

`run` prints `720 : int` for factorial; `check` prints `int` without
executing it. Also try `examples/lists.mlm` and `examples/higher_order.mlm`.

In the MiniML REPL, enter one expression per line. Bindings don't persist
to the next line. Use `:type <expr>` for the type alone, `:ast <expr>` for the
parsed syntax, `:help` for the command list, and `:quit` to exit. This is
not the OCaml toplevel; enter MiniML source with no `;;` terminator.
