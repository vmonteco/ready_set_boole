#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-set-evaluation.el --- Convert a boolexp in set operations.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "utils"))

;; Grant access to ../ex06 content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "ex06"))

;; Requirements:
(require 'ert)

(require 'rsb-boolexp)
(require 'rsb-conjunctive-normal-form)
(require 'rsb-set-equal)
(require 'rsb-tools)
(require 'rsb-vars-from-boolexps)

;;; Code:
(define-error 'rsb-vars-and-sets-cardinals-mismatch
			  "Number of variables and number of sets do not match")

(defun rsb-union (sets)
  "Union of SETS elements."
  (named-let rec ((sets-head (car sets))
				  (sets-tail (cdr sets)))
	(if sets-tail
		(let ((union-of-rest (rec (car sets-tail)
								  (cdr sets-tail))))
		  (append (seq-filter (lambda (e) (not (member e union-of-rest)))
							  sets-head)
				  union-of-rest))
	  sets-head)))

(defun rsb-intersection (sets)
  "Intersection of SETS elements."
  (named-let rec ((sets-head (car sets))
				  (sets-tail (cdr sets)))
	(if sets-tail
		(let ((inter-of-rest (rec (car sets-tail)
								  (cdr sets-tail))))
		  (seq-filter (lambda (e) (member e inter-of-rest))
					  sets-head))
	  sets-head)))

(defun rsb-exclusion (set ges)
  "Complement of SET in GES."
  (seq-filter (lambda (e) (not (member e set))) ges))

(defun rsb-magic! (boolexp vars-sets-alist)
  "Use awesome Lisp witchcraft to alter BOOLEXP using VARS-SETS-ALIST."
  (let ((ges (rsb-union (mapcar #'cdr vars-sets-alist))))
	(named-let rec ((boolexp (rsb-CNFexp boolexp)))
	  (cond ((equal boolexp t) (cons 'list ges))
			((equal boolexp nil) nil)
			((rsb-boolvarp boolexp) (cons 'list
										  (alist-get boolexp vars-sets-alist)))
			((rsb-notexpp boolexp) (list 'rsb-exclusion
										 (rec (cadr boolexp))
					
					 (cons 'list ges)))
			((rsb-orexpp boolexp) (list 'rsb-union
									(list 'list
										  (rec (cadr boolexp))
										  (rec (caddr boolexp)))))
			((rsb-andexpp boolexp) (list 'rsb-intersection
									 (list 'list
										   (rec (cadr boolexp))
										   (rec (caddr boolexp)))))))))

(defun rsb-set-evaluation (formula sets)
  "Eval FORMULA on SETS."
  (let* ((boolexp (rsb-formula-to-boolexp formula))
		 (vars (rsb-vars-from-boolexp boolexp))
		 (vars-sets-alist
		  (named-let rec ((vars-head (car vars))
						  (vars-tail (cdr vars))
						  (sets-head (car sets))
						  (sets-tail (cdr sets)))
			(unless (rsb-logical= vars-tail
								  sets-tail)
			  (signal 'rsb-vars-and-sets-cardinals-mismatch
					  (list formula sets)))
			(if vars-head
				(cons (cons vars-head
							sets-head)
					  (rec (car vars-tail)
						   (cdr vars-tail)
						   (car sets-tail)
						   (cdr sets-tail)))))))
	(eval (rsb-magic! boolexp vars-sets-alist))))

;;; Tests:
(ert-deftest rsb-exclusion ()
  (let ((cases '((() () ())
				 (() (A) (A))
				 ((A) (A) ())
				 ((A) (A B) (B))
				 ((A B) (A B C) (C)))))
	(dolist (case cases)
	  (let ((set (nth 0 case))
			(ges (nth 1 case))
			(exp (nth 2 case)))
		(should (rsb-set-equal (rsb-exclusion set ges) exp))))))

(ert-deftest rsb-union ()
  (let ((cases '((() ())
				 ((()) ())
				 (((A)) (A))
				 (((A) (A)) (A))
				 (((A) ()) (A))
				 (((A) (B)) (A B))
				 (((A B) (B C)) (A B C))
				 (((A B) (B C) (C D)) (A B C D)))))
	(dolist (case cases)
	  (let ((sets (nth 0 case))
			(exp (nth 1 case)))
		(should (rsb-set-equal (rsb-union sets) exp))))))

(ert-deftest rsb-intersection ()
  (let ((cases '((() ())
				 ((()) ())
				 (((A)) (A))
				 (((A) (A)) (A))
				 (((A) ()) ())
				 (((A) (B)) ())
				 (((A B) (B C)) (B))
				 (((A B) (B C) (B D)) (B)))))
	(dolist (case cases)
	  (let ((sets (nth 0 case))
			(exp (nth 1 case)))
		(should (rsb-set-equal (rsb-intersection sets) exp))))))

(ert-deftest rsb-set-evaluation ()
  (let ((cases '(("0" () ())
				 ("0A!A&|" ((1 2 3 4)) ())
				 ("1" () ())
				 ("1A!A|&" ((1 2 3 4)) (1 2 3 4))
				 ("A" ((1 2 3)) (1 2 3))
				 ("A!" ((1 2 3)) ())
				 ("AB&" ((1 2 3) (2 3 4)) (2 3))
				 ("AB|" ((1 2 3) (2 3 4)) (1 2 3 4))
				 ("AB^" ((1 2 3) (2 3 4)) (1 4))
				 ("AB>" ((1 2 3) (2 3 4)) (2 3 4))
				 ("AB>CC!&|" ((1 2 3) (2 3 4) (5 6 7)) (2 3 4 5 6 7))
				 ("AB=" ((1 2 3) (2 3 4)) (2 3))
				 ("AB=CC!&|" ((1 2 3) (2 3 4) (5 6 7)) (2 3 5 6 7)))))
	(dolist (case cases)
	  (let ((formula (nth 0 case))
			(sets (nth 1 case))
			(exp (nth 2 case)))
		(should (rsb-set-equal (rsb-set-evaluation formula sets)
							   exp))))))

(provide 'rsb-set-evaluation)
;;; rsb-set-evaluation ends here.
