#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; multiplier.el --- Multiplication function based on bitwise operations.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to ../ex00 content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "ex00"))

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "utils"))

;;; Commentary:
;; We just reuse previously made adder for our multiplier.
;; But we need the operands to have a fixed width for constant complexity.

;; Requirements:
(require 'ert)							; Emacs Lisp Recursion Testing.
(require 'adder)						; Our homemade adder.
(require 'tools)

;;; Code:
;; Multiplier function:
(defun multiplier (fixnum1 fixnum2)
  "Return product of FIXNUM1 and FIXNUM2."
  ;; Checking arguments types.
  (unless (and (and (fixnump fixnum1) (fixnump fixnum2))
			   (and (natnump fixnum1) (natnump fixnum2)))
	(signal 'wrong-type-argument
			(format "Received %s and %s but expecting only fixed-width natural numbers"
					fixnum1 fixnum2)))
  ;; We only check FIXNUM1 once because if it's not 0 at the start,
  ;; it never will be after during recursion (it will be left-shifted).
  ;; We will "loop" over FIXNUM2's successive right-shifted values.
  ;; On each step we will (on the relevant cases) add the value of FIXNUM1.
  (if (nonzerop fixnum1)
	  (named-let multiplier-rec ((fixnum1 fixnum1) (fixnum2 fixnum2))
		;; We however check FIXNUM2 at each step because it's
		;; right-shifted.
		;; This is basically the recursion's end condition.
		(if (nonzerop fixnum2)
			(let* ((curbit (nonzerop (logand fixnum2 1)))
				   (rest (multiplier-rec (lsh fixnum1 1) (lsh fixnum2 -1))))
			  (if curbit (adder fixnum1 rest) rest))
		  0))
	0))

;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l multiplier.el -f ert-run-tests-batch-and-exit`
(ert-deftest multiplier-test ()
  (should (= (multiplier 0 0) 0))
  (should (= (multiplier 1 0) 0))
  (should (= (multiplier 0 1) 0))
  (should (= (multiplier 1 1) 1))
  (should (= (multiplier 42 0) 0))
  (should (= (multiplier 0 42) 0))
  (should (= (multiplier 42 1) 42))
  (should (= (multiplier 1 42) 42))
  (should (= (multiplier 42 21) 882))
  (should (= (multiplier most-positive-fixnum 0) 0))
  (should (= (multiplier 0 most-positive-fixnum) 0))
  (should (= (multiplier most-positive-fixnum 1) most-positive-fixnum))
  (should (= (multiplier 1 most-positive-fixnum) most-positive-fixnum))
  (should (= (multiplier most-positive-fixnum 2) (* 2 most-positive-fixnum)))
  (should (= (multiplier 2 most-positive-fixnum) (* 2 most-positive-fixnum)))
  (should (= (multiplier most-positive-fixnum most-positive-fixnum)
			 (expt most-positive-fixnum 2)))
  (should-error (multiplier 0 -1) :type 'wrong-type-argument)
  (should-error (multiplier -1 0) :type 'wrong-type-argument)
  (should-error (multiplier t nil) :type 'wrong-type-argument)
  (should-error (multiplier "foo" "bar") :type 'wrong-type-argument))

(provide 'multiplier)

;;; multiplier.el ends here
