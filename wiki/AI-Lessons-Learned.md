# AI Lessons Learned — learn-ocaml

## The compiler checked the wiring; tests checked the semantics

The agent gave each stage a small `.mli` before wiring the implementation.
For example, `Parser.parse` accepts located tokens, `Typecheck.typecheck`
returns a surface type, and `Eval.eval` returns a runtime value. The first
recorded integrated `dune build` succeeded on OCaml 4.13.1 and Dune 2.9.1.
That checked the signatures against the implementations and their callers.
It did not prove that the stages implement the intended language rules.

Using a closed `Ast.expr` variant made the passes reviewable: line up the
matches in the type checker, evaluator, and pretty-printer and see what each
does with every constructor. The OCaml compiler can flag missing constructors
in matches without a catch-all. That should not be confused with what MiniML
checks: its own incomplete matches produce a runtime error, and the test
suite checks that behavior. We did not record a compiler warning or an
interface error during the integrated build.

## Edge cases gave the agent a better specification

- **Empty lists are not necessarily ambiguous.** MiniML is monomorphic, but
  `[]` starts with an unknown element type. A parameter type or the other
  branch of an `if` can resolve it. In contrast, a top-level `[]` has no
  concrete result type. Tests cover both outcomes, plus an infinite type
  that the occurs check must reject.
- **Function equality can be hidden inside a data structure.** The checker
  rejects functions nested in lists and tuples as well as direct function
  values. A test binds an empty list, compares it, and later constrains it
  to be a list of functions. Checking comparability after inference is
  necessary to reject that program.
- **A successful result alone is a weak pipeline test.** The demo and a
  named test include a division by zero followed by a type error. The
  expected result is a type error, proving the run path checks the whole
  expression before trying to evaluate it. The scripted REPL check separately
  showed `:type 1 / 0` returning `int`, evaluation reporting division by zero,
  and the next input still working.

## The toolchain mattered

The VM did not have the OCaml toolchain at the start. Ubuntu 22.04 provided
OCaml 4.13.1 and Dune 2.9.1 through apt, so the project deliberately declared
Dune language 2.9, used the standard library, and required no opam packages
to run locally. The first full run printed `66 passed, 0 failed`; executing
the demo and all three example files also checked the CLI path that the
library tests don't exercise. The takeaway: pin a realistic minimum tool
version and verify with that version, not just with a newer tool locally.

## CI and Devin Review

The first CI run failed before compiling: `ubuntu-latest` used Ubuntu 26.04,
where apt reported `Package 'dune' has no installation candidate` and listed
`ocaml-dune` as its replacement. We switched to `ocaml-dune`, which also
provides the `dune` binary on the older Ubuntu VM.
The next GitHub Actions build passed using that package.

Devin Review found that non-tail recursion could exhaust the stack and
terminate the REPL. We reproduced this on native OCaml 4.13.1: the process
received a segmentation fault inside a map insertion's string comparison after
many nested evaluator frames, rather than raising a catchable exception.
The evaluator now bounds pending evaluation frames without charging tail
calls and converts any OCaml `Stack_overflow` at its public boundary to a
MiniML runtime error. Regression tests cover both an infinite non-tail call
and a long tail-recursive countdown. After reporting the error the REPL can
still read and evaluate the next line. Type checking and the original tests
could not establish that a well-typed program would stay within host resources.

A follow-up review noticed that the depth budget still charged the right
operand of `&&` and `||`. Once the left operand decides to evaluate the
right side, a well-typed Boolean result can be returned as-is. We now
carry the Boolean requirement into that tail call at the same depth. Deep
countdowns through both operators reproduce the old error and pass with
the fix; an unchecked AST test also verifies that the evaluator still
rejects a non-Boolean result.
