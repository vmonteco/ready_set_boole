#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; mre.el --- Demonstrate embedded macros issue.

;; Requirements:
(require 'ert)

;;; Code
;; Here would be the code for several adders.

;;; Tests
;; Here's the macro to simply define tests for a specific adder.
(defmacro make-adder-tests (adder)
  "Generate tests for ADDER."
  `(cl-macrolet ((should-equal (op1 op2)
                   `(should (= (,',adder ,op1 ,op2)
                               ,(+ op1 op2)))))
     (ert-deftest ,(intern (format "%s-tests" (symbol-name adder))) ()
       ,(format "Tests for the adder %s." (symbol-name adder))
       (should-equal 0 0)
       (should-equal 1 1)
       (should-equal 20 22))))

;; Here's the use of the macro to define tests for the adder function +.
(make-adder-tests +)

;;; mre.el ends here
