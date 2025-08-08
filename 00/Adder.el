#!/usr/bin/env -S emacs -f main --script

;; ERT is a elisp tests framwork.
(require 'ert)

;; Defining the Adder function.
(defun Adder (a b) (+ a b))

;; Defining tests:
(ert-deftest adder-test ()
  (should (= (Adder 0 0) 0))
  (should (= (Adder 1 2) 3))
  (should (= (Adder 42 21) 63))
  (should (= (Adder -1 -1) -2))
  )

;; Defining the actual main function (for entrypoint)
(defun main ()
  (prin1 "(Adder 0 0) :\n")
  (prin1 (Adder 0 0))
  (prin1 "\n")
  )
