#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit --script

(require 'ert)

(defun addition (a b)
  (+ a b))

(defmacro make-adder-tests (adder)
  `(ert-deftest ,(intern (format "%s-tests" (symbol-name adder))) ()
	 (should (= (,adder 0 0) 0))))

(make-adder-tests addition)
;; Expecting `(ert-deftest addition-tests nil (should (= (addition 0 0) 0)))`.

(ert-deftest addition-tests-bis nil (should (= (addition 0 0) 0)))
