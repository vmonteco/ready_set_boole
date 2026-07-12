#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; tools.el --- A library of tool functions.
;; Requirements:
(require 'ert)

;;; Commentary:
;; This is just a tool function that can be used time to time for the project.

;;; Code:
(defun bool-to-char (bool)
  "Return char representation of BOOL."
  (if bool ?1 ?0))

(defun bool-to-str (bool)
  "Return str representation of BOOL."
  (format "%c" (bool-to-char bool)))

(defun nonzerop (number)
  "Negation of function zerop on NUMBER."
  (not (zerop number)))

(defun natnum-to-binstr (natnum)
  "Return the binary representation of NATNUM as a string."
  (unless (natnump natnum)
	(signal 'wrong-type-argument
			(format "Received %s but expecting a natural number" natnum)))
  (concat "#b"
		  (named-let natnum-to-binstr-rec ((natnum natnum))
			(let ((right-shifted-natnum (lsh natnum -1)))
			  (if (zerop right-shifted-natnum)
				  (if (zerop (logand natnum 1)) "0" "1")
				(concat (natnum-to-binstr-rec right-shifted-natnum)
						(if (zerop (logand 1 natnum)) "0" "1")))))))

;;; Tests:
(ert-deftest bool-to-char-test ()
  (should (= (bool-to-char t) ?1))
  (should (= (bool-to-char nil) ?0)))

(ert-deftest bool-to-str-test ()
  (should (equal (bool-to-str t) "1"))
  (should (equal (bool-to-str nil) "0")))

(ert-deftest nonzerop-test ()
  (should (nonzerop 1))
  (should-not (nonzerop 0)))

(ert-deftest natnum-to-binstr-test ()
  (should-error (natnum-to-binstr "foo") :type 'wrong-type-argument)
  (should (equal (natnum-to-binstr #b00000) "#b0"))
  (should (equal (natnum-to-binstr #b00001) "#b1"))
  (should (equal (natnum-to-binstr #b00010) "#b10"))
  (should (equal (natnum-to-binstr #b00011) "#b11"))
  (should (equal (natnum-to-binstr #b00100) "#b100"))
  (should (equal (natnum-to-binstr #b00101) "#b101"))
  (should (equal (natnum-to-binstr #b00110) "#b110"))
  (should (equal (natnum-to-binstr #b00111) "#b111"))
  (should (equal (natnum-to-binstr #b01000) "#b1000"))
  (should (equal (natnum-to-binstr #b01001) "#b1001"))
  (should (equal (natnum-to-binstr #b01010) "#b1010"))
  (should (equal (natnum-to-binstr #b01011) "#b1011"))
  (should (equal (natnum-to-binstr #b01100) "#b1100"))
  (should (equal (natnum-to-binstr #b01101) "#b1101"))
  (should (equal (natnum-to-binstr #b01110) "#b1110"))
  (should (equal (natnum-to-binstr #b01111) "#b1111"))
  (should (equal (natnum-to-binstr #b10000) "#b10000"))
  (should (equal (natnum-to-binstr #b10001) "#b10001"))
  (should (equal (natnum-to-binstr #b10010) "#b10010"))
  (should (equal (natnum-to-binstr #b10011) "#b10011"))
  (should (equal (natnum-to-binstr #b10100) "#b10100"))
  (should (equal (natnum-to-binstr #b10101) "#b10101"))
  (should (equal (natnum-to-binstr #b10110) "#b10110"))
  (should (equal (natnum-to-binstr #b10111) "#b10111"))
  (should (equal (natnum-to-binstr #b11000) "#b11000"))
  (should (equal (natnum-to-binstr #b11001) "#b11001"))
  (should (equal (natnum-to-binstr #b11010) "#b11010"))
  (should (equal (natnum-to-binstr #b11011) "#b11011"))
  (should (equal (natnum-to-binstr #b11100) "#b11100"))
  (should (equal (natnum-to-binstr #b11101) "#b11101"))
  (should (equal (natnum-to-binstr #b11110) "#b11110"))
  (should (equal (natnum-to-binstr #b11111) "#b11111")))

(provide 'tools)

;;; tools.el ends here
