#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit --script
;;; -*- lexical-binding: t -*-
;;; print-truth-table.el --- Generate truth table for logical expressions.

;;; Commentary:
;; NB:
;; - The structure holding the informations is a cons.
;;   Its car holds the list of binary variables as an alist.
;;   Its cdr holds the expression we have to build the truth table of.

;; Requirements:
(require 'ert)

;;; Code:
(define-error 'invalid-formula-error "Provided formula wasn't correct")

(defun insert-sorted-binary-variable (char alist)
  "Insert (CHAR . nil) in sorted list ALIST if it's not already in it."
  (if (length> alist 0)
      (let* ((alist-head (car alist))
			 (alist-head-key (car alist-head))
			 (alist-tail (cdr alist)))
		(if (< char alist-head-key)
			(append (list (cons char nil)) alist)
		  (if (> char alist-head-key)
			  (append (list alist-head)
					  (insert-sorted-binary-variable char alist-tail))
			alist)))
    (list (cons char nil))))

(defun make-cell (char)
  "Make cell (a string which is part of a line) with CHAR in it."
  (format "| %c " char))

(defun make-line (chars)
  "Make line (a string) made of cells using chars contained in CHARS list."
  (if (length> chars 0)
      (concat (make-cell (car chars)) (make-line (cdr chars)))
    "|\n"))

(defun bool-to-char (bool)
  "Convert BOOL to a char representation."
  (if bool ?1 ?0))

(defun make-header (struct)
  "Make truth table header out of STRUCT."
  (let ((chars (mapcar #'car (car struct))))
    (concat (make-line (append chars (list ?=)))
			(named-let horizontal-line ((len (length (car struct))))
			  (if (> len 0)
				  (concat "|---" (horizontal-line (- len 1)))
				"|---|\n")))))

;; (defun increment-binary-variables (varlist)
;; 	 ""
;; 	 (named-let increment-binary-variables-rec ((varlist varlist)
;; 												(cf nil))
;; 	   (if (length> varlist 0)
;; 		   (let* ((varlist-head (car varlist))
;; 				  (varlist-tail (cdr varlist)))
;; 				  (

;; 	 (if (lenght> varlist 0)
;; 	 (named-let increment-binary-variables-rec ((varlist-head (car varlist))
;; 												(varlist-tail (cdr varlist)))
;; 	   (if (length> varlist-tail 0)
;; 		   ()
;; 		 (list (cons (car varlist-head))))


;; (defun make-lines (struct)
;;   (named-let ((bools alist))

(defun make-truth-table (string)
  (let ((struct make-struct))
	(concat (make-header string) (make-lines string))))

(defun print-truth-table (string)
  (message (make-truth-table string)))

;; Tests:
(ert-deftest insert-sorted-binary-variable-test ()
  (should (equal
		   (insert-sorted-binary-variable ?A ())
		   (list (cons ?A nil))))
  (should (equal
	       (insert-sorted-binary-variable
			?A
			(list (cons ?A nil)))
	       (list (cons ?A nil))))
  (should (equal
	       (insert-sorted-binary-variable
			?A
			(list (cons ?A nil)
				  (cons ?B nil)))
	       (list (cons ?A nil)
				 (cons ?B nil))))
  (should (equal
	       (insert-sorted-binary-variable
			?B
			(list (cons ?A nil) (cons ?C nil)))
	       (list (cons ?A nil)
				 (cons ?B nil)
				 (cons ?C nil))))
  (should (equal
	       (insert-sorted-binary-variable
			?C
			(list (cons ?A nil)
				  (cons ?B nil)))
	       (list (cons ?A nil)
				 (cons ?B nil)
				 (cons ?C nil))))
  (should (equal
	       (insert-sorted-binary-variable
			?C
			(list (cons ?A nil)
				  (cons ?B nil)
				  (cons ?C nil)))
	       (list (cons ?A nil)
				 (cons ?B nil)
				 (cons ?C nil)))))

(ert-deftest make-cell-test ()
  (should (equal (make-cell ?A) "| A "))
  (should (equal (make-cell ?B) "| B ")))

(ert-deftest make-line-test ()
  (should (equal (make-line nil)
				 "|\n"))
  (should (equal (make-line (list ?A ?B ?C ?=))
				 "| A | B | C | = |\n")))

(ert-deftest bool-to-char-test ()
  (should (= (bool-to-char nil) ?0))
  (should (= (bool-to-char t) ?1)))

(ert-deftest make-header-test ()
  (should (equal (make-header (cons nil nil))
				 "| = |\n|---|\n"))
  (should (equal (make-header (cons (list (cons ?A nil)
										  (cons ?B nil))
									(list nil)))
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"))))

(ert-deftest increment-binary-variables-test ()
  :expected-result :failed
  (sould (equal (increment-binary-variables-test ()) ())))
;;   (should (equal (increment-binary-variables nil) nil))
;;   (should (equal (increment-binary-variables (list (cons 'A nil)))
;; 				 (list (cons 'A t))))
;;   (should (equal (increment-binary-variables
;; 				  (list
;; 				   (cons 'A nil)
;; 				   (const 'B nil)))
;; 				 (list (cons 'A nil) (cons 'B t))))
;;   (should (equal (increment-binary-variables
;; 				  (list
;; 				   (cons 'A nil)
;; 				   (cons 'B t)))
;; 				 (list (cons 'A t) (cons 'B nil)))))


(ert-deftest make-truth-table ()
  :expected-result :failed
  (should-error (make-truth-table "") :type 'invalid-formula-error)
  (should-error (make-truth-table "AA") :type 'invalid-formula-error)
  (should (equal (make-truth-table "A")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 0 |\n"
						 "| 1 | 1 |\n")))
  (should (equal (make-truth-table "A!")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 0 |\n")))
  (should (equal (make-truth-table "AB&")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 0 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  (should (equal (make-truth-table "AB|")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 1 |\n")))
  (should (equal (make-truth-table "AB^")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 0 |\n")))
  (should (equal (make-truth-table "AA=")
				 (concat "| A | = |\n"
						 "| 0 | 1 |\n"
						 "| 1 | 1 |\n"))))

(provide 'print-truth-table)

;;; print-truth-table.el ends here
