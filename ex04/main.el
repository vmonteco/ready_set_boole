#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-print-truth-table.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-print-truth-table)

;;; Code:
(defun rsb-print-truth-table-example (formula)
  "Demonstrate rsb-print-truth-table on FORMULA."
  (message "For the formula %s, rsb-print-truth-table output is:"
		   formula)
  (condition-case c
	  (rsb-print-truth-table formula)
	(rsb-invalid-formula-error (message "%s: %s" (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-print-truth-table."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
		(rsb-print-truth-table-example arg))
	(let ((formulas '("0"
					  "1"
					  "A"
					  "B"
					  "A!"
					  "AB|"
					  "AB&"
					  "AB^"
					  "AB>"
					  "AB="
					  "AB=C|"
					  ""
					  "AB"
					  "!"
					  "^"
					  "A^"
					  "a"
					  ".")))
	  (dolist (formula formulas)
		(rsb-print-truth-table-example formula)))))

;;; main.el ends here
