#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; multiplier.el --- Multiplication function based on bitwise operations.

;; Edit load-path to make adder.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

;;; Commentary:
;; We just reuse previously made adder for our multiplier.

;; Requirements:
(require 'ert)							; Emacs Lisp Recursion Testing.
(require 'adder)						; Our homemade adder.

;;; Code:
;; Multiplier function:
(defun multiplier (natnum1 natnum2)
  "Return product of NATNUM1 and NATNUM2."
  ;; Checking arguments types.
  (unless (and (natnump natnum1) (natnump natnum2))
	(signal 'wrong-type-argument
			(format "Received %s and %s but expecting only natural numbers"
					natnum1 natnum2)))
  ;; We only check natnum1 once because if it's not 0 at the start,
  ;; it never will be after during recursion (it will be left-shifted).
  (if (nonzerop natnum1)
	  (named-let multiplier-rec ((natnum1 natnum1) (natnum2 natnum2))
		;; We however check natnum2 at each step because it's
		;; right-shifted.
		(if (nonzerop natnum2)
			(let* ((curbit (nonzerop (logand natnum2 1)))
				   (rest (multiplier-rec (lsh natnum1 1) (lsh natnum2 -1))))
			  (if curbit (adder natnum1 rest) rest))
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
