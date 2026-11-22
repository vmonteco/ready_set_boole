#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-gray-code.el --- Converts integer to its Gray code equivalent.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "utils"))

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

(require 'rsb-tools)

;;; Code:
(defun rsb-gray-code (natnum)
  "Return Gray code of NATNUM."
  (unless (natnump natnum)
	(signal 'wrong-type-argument (list natnum)))
  (logxor (lsh natnum -1) natnum))

;;; Tests:
(ert-deftest rsb-gray-code ()
  (let ((cases '((00 #b00000)
				 (01 #b00001)
				 (02 #b00011)
				 (03 #b00010)
				 (04 #b00110)
				 (05 #b00111)
				 (06 #b00101)
				 (07 #b00100)
				 (08 #b01100)
				 (09 #b01101)
				 (10 #b01111)
				 (11 #b01110)
				 (12 #b01010)
				 (13 #b01011)
				 (14 #b01001)
				 (15 #b01000)
				 (16 #b11000)
				 (17 #b11001)
				 (18 #b11011)
				 (19 #b11010)
				 (20 #b11110)
				 (21 #b11111)
				 (22 #b11101)
				 (23 #b11100)
				 (24 #b10100)
				 (25 #b10101)
				 (26 #b10111)
				 (27 #b10110)
				 (28 #b10010)
				 (29 #b10011)
				 (30 #b10001)
				 (31 #b10000))))
	(dolist (case cases)
	  (let ((natnum (nth 0 case))
			(expected (nth 1 case)))
		(should (= (rsb-gray-code natnum) expected)))))
  (should-error (rsb-gray-code "foo") :type 'wrong-type-argument))

(provide 'rsb-gray-code)
;;; rsb-gray-code.el ends here
