#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-tools.el --- A library of tool functions.
;; Requirements:
(require 'ert)

;;; Commentary:
;; This is just a tool function that can be used time to time for the project.

;;; Code:
(defun rsb-bool-to-char (bool)
  "Return char representation of BOOL."
  (if bool ?1 ?0))

(defun rsb-bool-to-str (bool)
  "Return str representation of BOOL."
  (format "%c" (rsb-bool-to-char bool)))

(defun rsb-nonzerop (number)
  "Negation of function zerop on NUMBER."
  (not (zerop number)))

(defun rsb-natnum-to-binstr (natnum)
  "Return the binary representation of NATNUM as a string."
  (unless (natnump natnum)
	(signal 'wrong-type-argument
			(format "Received %s but expecting a natural number" natnum)))
  (concat "#b"
		  (named-let rsb-natnum-to-binstr-rec ((natnum natnum))
			(let ((right-shifted-natnum (lsh natnum -1)))
			  (if (zerop right-shifted-natnum)
				  (if (zerop (logand natnum 1)) "0" "1")
				(concat (rsb-natnum-to-binstr-rec right-shifted-natnum)
						(if (zerop (logand 1 natnum)) "0" "1")))))))

(defun rsb-logical= (a b)
  "Return non-nil if A and B are logically equivalent, nil otherwise."
  (eq (not a) (not b)))

(defun rsb-string-match-natnum-p (string)
  "Return non-nil if STRING matches the depiction of a natnum, nil otherwise."
  (string-match-p "^\\(0\\|[1-9][0-9]*\\)$" string))

(defun rsb-string-match-float-p (string)
  "Return non-nil if STRING matches the depiction of a float, nil otherwise."
  (string-match-p "^\\(0\\|[1-9][0-9]*\\)\\.[0-9]+$" string))

;;; Tests:
(ert-deftest rsb-bool-to-char ()
  (should (= (rsb-bool-to-char t) ?1))
  (should (= (rsb-bool-to-char nil) ?0)))

(ert-deftest rsb-bool-to-str ()
  (should (equal (rsb-bool-to-str t) "1"))
  (should (equal (rsb-bool-to-str nil) "0")))

(ert-deftest rsb-nonzerop ()
  (should (rsb-nonzerop 1))
  (should-not (rsb-nonzerop 0)))

(ert-deftest rsb-natnum-to-binstr ()
  (should-error (rsb-natnum-to-binstr "foo") :type 'wrong-type-argument)
  (let ((cases '((#b00000 "#b0")
				 (#b00001 "#b1")
				 (#b00010 "#b10")
				 (#b00011 "#b11")
				 (#b00100 "#b100")
				 (#b00101 "#b101")
				 (#b00110 "#b110")
				 (#b00111 "#b111")
				 (#b01000 "#b1000")
				 (#b01001 "#b1001")
				 (#b01010 "#b1010")
				 (#b01011 "#b1011")
				 (#b01100 "#b1100")
				 (#b01101 "#b1101")
				 (#b01110 "#b1110")
				 (#b01111 "#b1111")
				 (#b10000 "#b10000")
				 (#b10001 "#b10001")
				 (#b10010 "#b10010")
				 (#b10011 "#b10011")
				 (#b10100 "#b10100")
				 (#b10101 "#b10101")
				 (#b10110 "#b10110")
				 (#b10111 "#b10111")
				 (#b11000 "#b11000")
				 (#b11001 "#b11001")
				 (#b11010 "#b11010")
				 (#b11011 "#b11011")
				 (#b11100 "#b11100")
				 (#b11101 "#b11101")
				 (#b11110 "#b11110")
				 (#b11111 "#b11111"))))
	(dolist (case cases)
	  (let ((natnum (car case))
			(expected (cadr case)))
		(should (equal (rsb-natnum-to-binstr natnum) expected))))))

(ert-deftest rsb-logical= ()
  (should (rsb-logical= nil nil))
  (should-not (rsb-logical= nil t))
  (should-not (rsb-logical= t nil))
  (should (rsb-logical= t t))
  (should (rsb-logical= '(A) t))
  (should (rsb-logical= t '(A)))
  (should (rsb-logical= '(A) '(B))))


(ert-deftest rsb-string-match-natnum-p ()
  (let ((cases '(("" nil)
				 ("foo" nil)
				 ("0" t)
				 ("01" nil)
				 ("10" t)
				 ("9123123" t)
				 ("0." nil)
				 ("0.0" nil)
				 ("0.1" nil)
				 ("8.0" nil)
				 ("9123.3123123" nil))))
	(dolist (case cases)
	  (let ((s (car case))
			(exp (cadr case)))
		(should (rsb-logical= (rsb-string-match-natnum-p s)
							  exp))))))

(ert-deftest rsb-string-match-float-p ()
  (let ((cases '(("" nil)
				 ("foo" nil)
				 ("0" nil)
				 ("01" nil)
				 ("10" nil)
				 ("9123123" nil)
				 ("0." nil)
				 ("0.0" t)
				 ("0.0asd" nil)
				 ("asd0.0" nil)
				 ("asd0.0asd" nil)
				 ("01.0" nil)
				 ("0.1" t)
				 ("asd0.1" nil)
				 ("0.1asd" nil)
				 ("asd0.1asd" nil)
				 ("8.0" t)
				 ("asd8.0" nil)
				 ("8.0asd" nil)
				 ("asd8.0asd" nil)
				 ("9123.3123123" t))))
	(dolist (case cases)
	  (let ((s (car case))
			(exp (cadr case)))
		(should (rsb-logical= (rsb-string-match-float-p s)
							  exp))))))

(provide 'rsb-tools)
;;; rsb-tools.el ends here
