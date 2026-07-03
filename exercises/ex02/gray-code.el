#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; gray_code.el --- Converts integer to its Gray code equivalent.

;;; Commentary:
;; Gray code can be computed recursively:
;; For any natural integer n:
;; - Right-shifting its Gray code equivalent is the Gray code of
;;   right-shifted n.
;; - Its Gray code LSB is 1 if n's binary representation ends with
;;   01 or 10, 0 otherwise.
;; - Gray code of 0 is 0 and Gray code of 1 is 1 (which are equivalent to
;;   00 and 01).  So the state of the lsb is basically the result of a XOR on
;;   the two least significant bits.

;; Requirements:
(require 'ert)

;;; Code:
;; Tool functions:
(defun nonzerop (number)
  "Negation of function zerop on NUMBER."
  (not (zerop number)))

;; gray_code function.
(defun gray-code (natnum)
  "Return Gray code of NATNUM."
  ;; Type checking (both numbers must be natural fixnums).
  (unless (and (natnump natnum))
	(signal 'wrong-type-argument
			(format "Received %s but expecting an natural number" natnum)))
  (named-let gray-code-rec ((natnum natnum))
	;; End condition.
	(if (nonzerop natnum)
		(let* ((right-shifted-natnum (lsh natnum -1))
			   ;; Initially, the states of the bits was retrieved with a
			   ;; nonzerop, buf since it will only be used in a XOR,
			   ;; we can just use zerop for both.
			   (natnum-lsb (zerop (logand natnum 1)))
			   (right-shifted-natnum-lsb
				(zerop (logand right-shifted-natnum 1)))
			   (rest (lsh (gray-code-rec right-shifted-natnum) 1)))
		  (if (xor natnum-lsb right-shifted-natnum-lsb)
			  (logior rest 1)
			rest))
	  0)))

;;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`
(ert-deftest nonzerop-test ()
  (should (nonzerop 1))
  (should-not (nonzerop 0)))

(ert-deftest gray-code-test ()
  (should (= (gray-code 00) #b00000))
  (should (= (gray-code 01) #b00001))
  (should (= (gray-code 02) #b00011))
  (should (= (gray-code 03) #b00010))
  (should (= (gray-code 04) #b00110))
  (should (= (gray-code 05) #b00111))
  (should (= (gray-code 06) #b00101))
  (should (= (gray-code 07) #b00100))
  (should (= (gray-code 08) #b01100))
  (should (= (gray-code 09) #b01101))
  (should (= (gray-code 10) #b01111))
  (should (= (gray-code 11) #b01110))
  (should (= (gray-code 12) #b01010))
  (should (= (gray-code 13) #b01011))
  (should (= (gray-code 14) #b01001))
  (should (= (gray-code 15) #b01000))
  (should (= (gray-code 16) #b11000))
  (should (= (gray-code 17) #b11001))
  (should (= (gray-code 18) #b11011))
  (should (= (gray-code 19) #b11010))
  (should (= (gray-code 20) #b11110))
  (should (= (gray-code 21) #b11111))
  (should (= (gray-code 22) #b11101))
  (should (= (gray-code 23) #b11100))
  (should (= (gray-code 24) #b10100))
  (should (= (gray-code 25) #b10101))
  (should (= (gray-code 26) #b10111))
  (should (= (gray-code 27) #b10110))
  (should (= (gray-code 28) #b10010))
  (should (= (gray-code 29) #b10011))
  (should (= (gray-code 30) #b10001))
  (should (= (gray-code 31) #b10000))
  (should-error (gray-code "foo") :type 'wrong-type-argument))

(provide 'gray-code)

;;; gray-code.el ends here
