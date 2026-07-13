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
(require 'make-table)
(require 'map-over-binary-lexical)
(require 'string-to-exps)
(require 'ert)

;;; Code:
;; Defining error type to use:
(define-error 'invalid-formula-error "Invalid formula")

;; Extract vars (facts) from ELisp expression.
(defun vars-from-exp (exp)
  "Extract binary variables from EXP as an ordered list of unique symbols."
  ;; If EXP is a list, apply vars-from-exp to each element.
  (if (listp exp)
	  ;; Loop on each on exp, successively retrieve and
	  ;; merge recursive application of vars-from-exp on
	  ;; each successive element.
	  (if exp
		  (named-let merge-res ((res-to-add (vars-from-exp (car exp)))
								(tail-res (vars-from-exp (cdr exp))))
			(if res-to-add
				(merge-res
 				 (cdr res-to-add)
				 (named-let add-sorted-unique ((elem (car res-to-add))
											   (list tail-res))
				   (if list
					   (let* ((name (symbol-name elem))
							  (head (car list))
							  (head-name (symbol-name head))
							  (tail (cdr list)))
						 (if (string-greaterp head-name name)
							 (append (list elem)
									 list)
						   (if (equal head-name name)
							   list
							 (append (list head)
									 (add-sorted-unique
									  elem
									  tail)))))
					 (list elem))))
			  tail-res)))
	;; If EXP is a fact symbol, return (list EXP).
	(if (symbolp exp)
		(let ((name (symbol-name exp)))
		  (if (and (length= name 1)
				   (let ((char (aref name 0)))
					 (and (>= char ?A)
						  (<= char ?Z))))
			  (list exp))))))

;; Table data generation:
(defun make-header-data (vars)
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

(defun make-lines-data (exp vars)
  "Increment on VARS combinations to create truth table data for EXP."
  (if vars
	  (map-over-binary-lexical (make-line-data-generator exp) vars)
	(list (list (bool-to-str (eval exp t))))))

(defun make-truth-table-data (exp vars)
  "Build truth table data from EXP and VARS."
  (cons (make-header-data vars)
		(make-lines-data exp vars)))

;; Truth table building:
(defun make-truth-table (string)
  "Make truth table string for formula STRING."
  (let* ((exps (string-to-exps string))
		 (length (length exps)))
	(unless (length= exps 1)
	  (signal 'invalid-formula-error
			  (format "Formula %s evaluated to %d logical expressions (expected 1)"
					  string length)))
	(let* ((exp (car exps))
		   (vars (vars-from-exp exp)))
	  (make-table (make-truth-table-data exp vars)))))

(defun print-truth-table (string)
  "Display truth table for formula STRING."
  (message (make-truth-table string)))

;; Tests:
(ert-deftest vars-from-exp-test ()
  (should (equal (vars-from-exp 'nil) ()))
  (should (equal (vars-from-exp 't) ()))
  (should (equal (vars-from-exp 'A) (list 'A)))
  (should (equal (vars-from-exp '(not A)) (list 'A)))
  (should (equal (vars-from-exp '(and A A)) (list 'A)))
  (should (equal (vars-from-exp '(and A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(and B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(or A A)) (list 'A)))
  (should (equal (vars-from-exp '(or A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(or B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(xor A A)) (list 'A)))
  (should (equal (vars-from-exp '(xor A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(xor B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and A (not A)))) (list 'A)))
  (should (equal (vars-from-exp '(not (and A (not B)))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and B (not A)))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (xor A A))) (list 'A)))
  (should (equal (vars-from-exp '(not (xor A B))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (xor B A))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and (and (not A) B) (not (or C D)))))
				 (list 'A 'B 'C 'D))))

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
