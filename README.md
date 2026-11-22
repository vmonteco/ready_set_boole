# Ready, Set, Boole (RSB)

This is my own 42's RSB project implementation in elisp (Emacs-Lisp).

## Exercises
- [Exercise 00 - Adder](exercises/ex00)
- [Exercise 01 - Multiplier](exercises/ex01)
- [Exercise 02 - Gray code](exercises/ex02)
- [Exercise 03 - Boolean evaluation](exercises/ex03)
- [Exercise 04 - Truth table](exercises/ex04)
- [Exercise 05 - Negation Normal Form](exercises/ex05)
- [Exercise 06 - Conjunctive Normal Form](exercises/ex06)
- [Exercise 07 - SAT](exercises/ex07)
- [Exercise 08 - Powerset](exercises/ex08)
- [Exercise 09 - Set evaluation](exercises/ex09)
- [Exercise 10 - Curve](exercises/ex10)

## GNU Emacs and Emacs-Lisp
Elisp (Emacs-Lisp) is a dialect specific to GNU-Emacs, typically interpreted by Emacs itself.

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
