#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-print-truth-table.el --- Make truth table for given logical expression.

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
;; In order to print a truth table, we will organize computation around
;; a structure that will be:
;; (vars . exp)

;; Requirements:
(require 'ert)

(require 'rsb-boolexp)
(require 'rsb-make-table)
(require 'rsb-map-over-binary-lexical)
(require 'rsb-tools)
(require 'rsb-vars-from-boolexps)

;;; Code:
;; Defining error type to use:
(define-error 'rsb-invalid-formula-error "Invalid formula")

;; Table data generation:
(defun rsb-make-truth-table-header-data (vars)
  "Build truth table header data from VARS."
  (append (mapcar #'symbol-name vars)
		  '("=")))

(defun rsb-make-line-data-generator (exp)
  "Return a function generating line data for the truth table of EXP.
The line data generated is for the lexical parameter it expects."
  (lambda (lexical)
	"Make data for a specific combination of LEXICAL applied to EXP."
	(append (mapcar (lambda (e) (rsb-bool-to-str (cdr e))) lexical)
			(list (rsb-bool-to-str
				   (eval exp (if (length> lexical 0) lexical t)))))))

(defun rsb-make-truth-table-lines-data (exp vars)
  "Increment on VARS combinations to create truth table data for EXP.

VARS must include every boolvar from EXP."
  (if vars
	  (rsb-map-over-binary-lexical (rsb-make-line-data-generator exp) vars)
	(list (list (rsb-bool-to-str (eval exp t))))))

(defun rsb-make-truth-table-data (exp vars)
  "Build truth table data from EXP and VARS."
  (cons (rsb-make-truth-table-header-data vars)
		(rsb-make-truth-table-lines-data exp vars)))

;; Truth table building:
(defun rsb-make-truth-table (string)
  "Make truth table string for formula STRING."
  (let* ((exp (rsb-formula-to-boolexp string))
		 (vars (rsb-vars-from-boolexp exp)))
	(rsb-make-table (rsb-make-truth-table-data exp vars))))

(defun rsb-print-truth-table (string)
  "Display truth table for formula STRING."
  (message (rsb-make-truth-table string)))

;; Tests:
(ert-deftest rsb-make-truth-table-test ()
  (let ((cases `(("0" ,(concat "| = |\n"
							   "|---|\n"
							   "| 0 |\n"))
				 ("1" ,(concat "| = |\n"
							   "|---|\n"
							   "| 1 |\n"))
				 ("A" ,(concat "| A | = |\n"
							   "|---|---|\n"
							   "| 0 | 0 |\n"
							   "| 1 | 1 |\n"))
				 ("A!" ,(concat "| A | = |\n"
								"|---|---|\n"
								"| 0 | 1 |\n"
								"| 1 | 0 |\n"))
				 ("AB&" ,(concat "| A | B | = |\n"
								 "|---|---|---|\n"
								 "| 0 | 0 | 0 |\n"
								 "| 0 | 1 | 0 |\n"
								 "| 1 | 0 | 0 |\n"
								 "| 1 | 1 | 1 |\n"))
				 ("AB|" ,(concat "| A | B | = |\n"
								 "|---|---|---|\n"
								 "| 0 | 0 | 0 |\n"
								 "| 0 | 1 | 1 |\n"
								 "| 1 | 0 | 1 |\n"
								 "| 1 | 1 | 1 |\n"))
				 ("AB^" ,(concat "| A | B | = |\n"
								 "|---|---|---|\n"
								 "| 0 | 0 | 0 |\n"
								 "| 0 | 1 | 1 |\n"
								 "| 1 | 0 | 1 |\n"
								 "| 1 | 1 | 0 |\n"))
				 ("AA>" ,(concat "| A | = |\n"
								 "|---|---|\n"
								 "| 0 | 1 |\n"
								 "| 1 | 1 |\n"))
				 ("AB>" ,(concat "| A | B | = |\n"
								 "|---|---|---|\n"
								 "| 0 | 0 | 1 |\n"
								 "| 0 | 1 | 1 |\n"
								 "| 1 | 0 | 0 |\n"
								 "| 1 | 1 | 1 |\n"))
				 ("AA=" ,(concat "| A | = |\n"
								 "|---|---|\n"
								 "| 0 | 1 |\n"
								 "| 1 | 1 |\n"))
				 ("AB=" ,(concat "| A | B | = |\n"
								 "|---|---|---|\n"
								 "| 0 | 0 | 1 |\n"
								 "| 0 | 1 | 0 |\n"
								 "| 1 | 0 | 0 |\n"
								 "| 1 | 1 | 1 |\n")))))
	(dolist (case cases)
	  (let ((formula (car case))
			(expected (cadr case)))
		(should (equal (rsb-make-truth-table formula)
					   expected)))))
  ;; Error cases:
  (should-error (rsb-make-truth-table "") :type 'rsb-invalid-formula-error)
  (should-error (rsb-make-truth-table "AA") :type 'rsb-invalid-formula-error))

(provide 'rsb-print-truth-table)
;;; rsb-print-truth-table.el ends here
