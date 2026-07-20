#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; adder.el --- Addition function based on bitwise operations.

;;; Commentary:
;; - There's no need to make a distinction between fixnums and bignum
;;   as elisp internals make transition smooth when bit shifting between
;;   both.
;; - Emacs>=30 (named-let)

;; Requirements:
(require 'ert)

;;; Code:
;; Adder function.
(defun adder (natnum1 natnum2)
  "Return sum of NATNUM1 and NATNUM2"
  (unless (and (natnump natnum1)
	       (natnump natnum2))
    (signal 'wrong-type-argument
	    (format "Received %s and %s but expecting only natural numbers"
		    natnum1 natnum2)))
  (named-let adder-rec
      ((a (max natnum1 natnum2))
       (b (min natnum1 natnum2)))
    (if (zerop b)
	a
      (adder-rec (logxor a b)
		 (lsh (logand a b) 1)))))

;;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`
(ert-deftest adder-test ()
  (should (= (adder 0 0) 0))
  (should (= (adder 1 0) 1))
  (should (= (adder 0 1) 1))
  (should (= (adder 1 1) 2))
  (should (= (adder 42 0) 42))
  (should (= (adder 0 42) 42))
  (should (= (adder 42 21) 63))
  (should (= (adder most-positive-fixnum 0) most-positive-fixnum))
  (should (= (adder 0 most-positive-fixnum) most-positive-fixnum))
  (should (= (adder (- most-positive-fixnum 1) 1) most-positive-fixnum))
  (should (= (adder 1 (- most-positive-fixnum 1)) most-positive-fixnum))
  (should (= (adder 1 most-positive-fixnum) (+ most-positive-fixnum 1)))
  (should (= (adder most-positive-fixnum 1) (+ most-positive-fixnum 1)))
  (should (= (adder most-positive-fixnum 123456789)
	     (+ most-positive-fixnum 123456789)))
  (should-error (adder 0 -1) :type 'wrong-type-argument)
  (should-error (adder -1 0) :type 'wrong-type-argument))

(provide 'adder)

;;; adder.el ends here
