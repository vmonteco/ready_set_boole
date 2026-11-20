#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; set-evaluation.el --- Convert a boolexp in set operations and evaluations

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
(require 'boolexp)
(require 'set-equal)
(require 'conjunctive-normal-form)
(require 'vars-from-boolexps)

(defun union (sets)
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

(defun intersection (sets)
  "Intersection of SETS elements."
  (named-let rec ((sets-head (car sets))
				  (sets-tail (cdr sets)))
	(if sets-tail
		(let ((inter-of-rest (rec (car sets-tail)
								  (cdr sets-tail))))
		  (seq-filter (lambda (e) (member e inter-of-rest))
					  sets-head))
	  sets-head)))

(defun exclusion (set ges)
  "Complement of SET in GES."
  (seq-filter (lambda (e) (not (member e set))) ges))

(defun magic! (boolexp vars-sets-alist)
  "Use awesome Lisp witchcraft to alter BOOLEXP using VARS-SETS-ALIST."
  (let ((ges (union (mapcar #'cdr vars-sets-alist))))
	(named-let rec ((boolexp (CNFexp boolexp)))
	  (cond ((equal boolexp t) (cons 'list ges))
			((equal boolexp nil) nil)
			((boolvarp boolexp) (cons 'list
									  (alist-get boolexp vars-sets-alist)))
			((notexpp boolexp) (list 'exclusion
									 (rec (cadr boolexp))
									 (cons 'list ges)))
			((orexpp boolexp) (list 'union
									(list 'list
										  (rec (cadr boolexp))
										  (rec (caddr boolexp)))))
			((andexpp boolexp) (list 'intersection
									 (list 'list
										   (rec (cadr boolexp))
										   (rec (caddr boolexp)))))))))

(defun set-evaluation (formula sets)
  (let* ((boolexp (formula-to-boolexp formula))
		 (vars (vars-from-boolexp boolexp))
		 (vars-sets-alist
		  (named-let rec ((vars-head (car vars))
						  (vars-tail (cdr vars))
						  (sets-head (car sets))
						  (sets-tail (cdr sets)))
			(unless (equivalent vars-tail
								sets-tail)
			  (error "Number of sets doesn't match number of variables."))
			(if vars-head
				(cons (cons vars-head
							sets-head)
					  (rec (car vars-tail)
						   (cdr vars-tail)
						   (car sets-tail)
						   (cdr sets-tail)))))))
	(eval (magic! boolexp vars-sets-alist))))

;;; Tests:
(ert-deftest exclusion ()
  (let ((cases '((() () ())
				 (() (A) (A))
				 ((A) (A) ())
				 ((A) (A B) (B))
				 ((A B) (A B C) (C)))))
	(dolist (case cases)
	  (let ((set (nth 0 case))
			(ges (nth 1 case))
			(exp (nth 2 case)))
		(should (set-equal (exclusion set ges) exp))))))

(ert-deftest union ()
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
		(should (set-equal (union sets) exp))))))

(ert-deftest intersection ()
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
		(should (set-equal (intersection sets) exp))))))

(ert-deftest set-evaluation ()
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
		(should (set-equal (set-evaluation formula sets)
						   exp))))))

(provide 'set-evaluation)
;;; set-evaluation ends here.
