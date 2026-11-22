# Ready, Set, Boole (RSB)

This is my own 42's RSB project implementation in elisp (Emacs-Lisp).

## Exercises
- [Exercise 00 - Adder](ex00)
- [Exercise 01 - Multiplier](ex01)
- [Exercise 02 - Gray code](ex02)
- [Exercise 03 - Boolean evaluation](ex03)
- [Exercise 04 - Truth table](ex04)
- [Exercise 05 - Negation Normal Form](ex05)
- [Exercise 06 - Conjunctive Normal Form](ex06)
- [Exercise 07 - SAT](ex07)
- [Exercise 08 - Powerset](ex08)
- [Exercise 09 - Set evaluation](ex09)
- [Exercise 10 - Curve / Exercise 11 - Inverse function](ex10-ex11)

## Bonus
- [ ] Ex04: `rsb-print-truth-table` for several boolexps or formulas at once.
- [x] Ex04: `rsb-print-truth-table` handles boolean values (equivalent to $TRUE$ and $FALSE$, without boolean variables).
- [x] Ex06: Disjunctive normal form.
- [ ] Ex06: boolexp simplifications
  - [ ] "Simple" simplification
  - [ ] Quine-McClusckey method implementation.

## GNU Emacs and Emacs-Lisp
Elisp (Emacs-Lisp) is a Lisp dialect specific to GNU-Emacs, typically interpreted by Emacs itself.

[![xkcd - Lisp Cycles](https://imgs.xkcd.com/comics/lisp_cycles.png)](https://xkcd.com/297/)

### Initial shebangs:
The shebangs can include emacs options which can be among:
- `-f func`: Execute function `func`.
- `-l file`/`--load file`: Load file `file`.
- `--script`: run as an interpreter mode.

Initially, the shebangs used to run the scripts were either:

- For the library files (Executable to run the implemented unit tests):
```
#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit --script
```
  Here, we load the Emacs-integrated ERT (Emacs-Lisp Regression Testing) tests framework, and execute the function `ert-run-tests-batch-and-exit`.

- For the `main.el` intended for demo during the defense:

  ```
  #!/usr/bin/env -S emacs -f main --script
  ```

  Here, we just run the function `main`.
