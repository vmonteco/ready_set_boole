#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; workaround.el --- Demonstrate embedded macros issue workaround.

;; Requirements:
(require 'ert)

;;; Code
;; Here would be the code for several adders.

;;; Tests
;; Here's the macro to simply define tests for a specific adder.
(defmacro make-adder-tests (adder)
  "Generate tests for ADDER."
  (cl-macrolet ((should-equal (operation op1 op2)
		  `(should (= (,operation ,op1 ,op2) ,(+ op1 op2)))))
    `(ert-deftest +-tests ()
	   ;; ,(intern (format "%s-tests" (symbol-name adder))) ()
       ;; ,(format "Tests for the adder %s." (symbol-name adder))
       ;; ,(should-equal adder 0 0)
       ;; ,(should-equal adder 1 1)
       ,(should-equal adder 20 22)))) 

;; Here's the use of the macro to define tests for the adder function +.
(make-adder-tests +)

;;; mre.el ends here
