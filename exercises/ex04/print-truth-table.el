#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; print-truth-table.el --- Print truth table for given logical expression.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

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
(require 'tools)
(require 'boolexp)
(require 'make-table)
(require 'map-over-binary-lexical)
(require 'vars-from-boolexps)
(require 'ert)

;;; Code:
;; Defining error type to use:
(define-error 'invalid-formula-error "Invalid formula")

;; Table data generation:
(defun make-truth-table-header-data (vars)
  "Build truth table header data from VARS."
  (append (mapcar #'symbol-name vars)
		  '("=")))

(defun make-line-data-generator (exp)
  "Return a function generating line data for the truth table of EXP.
The line data generated is for the lexical parameter it expects."
  (lambda (lexical)
	"Make data for a specific combination of LEXICAL applied to EXP."
	(append (mapcar (lambda (e) (bool-to-str (cdr e))) lexical)
			(list (bool-to-str (eval exp (if (length> lexical 0) lexical t)))))))

(defun make-truth-table-lines-data (exp vars)
  "Increment on VARS combinations to create truth table data for EXP.

VARS must include every boolvar from EXP."
  (if vars
	  (map-over-binary-lexical (make-line-data-generator exp) vars)
	(list (list (bool-to-str (eval exp t))))))

(defun make-truth-table-data (exp vars)
  "Build truth table data from EXP and VARS."
  (cons (make-truth-table-header-data vars)
		(make-truth-table-lines-data exp vars)))

;; Truth table building:
(defun make-truth-table (string)
  "Make truth table string for formula STRING."
  (let* ((exp (formula-to-boolexp string))
		 (vars (vars-from-boolexp exp)))
	(make-table (make-truth-table-data exp vars))))

(defun print-truth-table (string)
  "Display truth table for formula STRING."
  (message (make-truth-table string)))

;; Tests:
(ert-deftest make-truth-table-test ()
  ;; Applying on simple expression without variables:
  (should (equal (make-truth-table "0")
				 (concat "| = |\n"
						 "|---|\n"
						 "| 0 |\n")))
  (should (equal (make-truth-table "1")
				 (concat "| = |\n"
						 "|---|\n"
						 "| 1 |\n")))
  ;; Applying on simple expression only made of one variable:
  (should (equal (make-truth-table "A")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 0 |\n"
						 "| 1 | 1 |\n")))
  ;; Applying on negation:
  (should (equal (make-truth-table "A!")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 0 |\n")))
  ;; AND:
  (should (equal (make-truth-table "AB&")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 0 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; OR:
  (should (equal (make-truth-table "AB|")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; XOR:
  (should (equal (make-truth-table "AB^")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 0 |\n")))
  ;; Implication:
  (should (equal (make-truth-table "AA>")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 1 |\n")))
  (should (equal (make-truth-table "AB>")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 1 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; Equivalence
  (should (equal (make-truth-table "AA=")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 1 |\n")))
  (should (equal (make-truth-table "AB=")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 1 |\n"
						 "| 0 | 1 | 0 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; Error cases:
  (should-error (make-truth-table "") :type 'invalid-formula-error)
  (should-error (make-truth-table "AA") :type 'invalid-formula-error))

(provide 'print-truth-table)

;;; print-truth-table.el ends here
