#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-vars-from-boolexps.el --- Extract boolean variables from boolexps.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;;; Commentary:
;; The functions rsb-vars-from-boolexp and rsb-vars-from-boolexps are assumed to
;; receive valid boolexps as parameters.

;; Requirements:
(require 'rsb-boolexp)
(require 'ert)

;;; Code:
;; Merge vars lists:
(defun rsb-insert-var-in-vars (var vars)
  "Return lexically ordered union set of (list VAR) and VARS."
  ;; VARS is assumed to be an already lexically ordered set.
  (named-let rec ((vars-head (car vars))
				  (vars-tail (cdr vars)))
	(if vars-head
		(let ((var-name (symbol-name var))
			  (vars-head-name (symbol-name vars-head)))
		  (if (equal var-name vars-head-name)
			  (cons vars-head vars-tail)
			(if (string-greaterp vars-head-name var-name)
				(cons var (cons vars-head vars-tail))
			  (cons vars-head
					(rec (car vars-tail)
						 (cdr vars-tail))))))
	  (list var))))

(defun rsb-merge-vars (vars1 vars2)
  "Make a lexically ordered union of VARS1 and VARS2 with unicity of symbols."
  ;; VARS1 and VARS2 are assumed to be both already lexically ordered.
  (named-let rec ((vars1-head (car vars1))
				  (vars1-tail (cdr vars1))
				  (result vars2))
	(if vars1-head
		(rec (car vars1-tail)
			 (cdr vars1-tail)
			 (rsb-insert-var-in-vars vars1-head result))
	  result)))

;; Extract vars from boolean expressions:
(defun rsb-vars-from-boolexp (boolexp)
  "Extract binary variable from BOOLEXP as an ordered set of symbols."
  ;; BOOLEXP is assumed to be a valid boolexp.
  (if (rsb-boolvarp boolexp)
	  (list boolexp)
	(if (and boolexp (listp boolexp))
		;; Since we're assuming a valid boolexp, we know that we have 2 operand
		;; (second and third) at most.
		(let ((op1-vars (rsb-vars-from-boolexp (cadr boolexp)))
			  (op2-vars (rsb-vars-from-boolexp (caddr boolexp))))
		  (rsb-merge-vars op1-vars op2-vars)))))

(defun rsb-vars-from-boolexps (boolexps)
  "Extract binary variables from BOOLEXPS as an ordered list of unique symbols."
  ;; BOOLEXP is asusmed to be a list of valid boolexps.
  (if boolexps
	  (rsb-merge-vars (rsb-vars-from-boolexp (car boolexps))
					  (rsb-vars-from-boolexps (cdr boolexps)))))

;;; Tests
(ert-deftest rsb-insert-var-in-vars ()
  (let ((cases '(((A ()) (A))
				 ((A (A)) (A))
				 ((A (B)) (A B))
				 ((B (A)) (A B))
				 ((A (B C)) (A B C))
				 ((B (A C)) (A B C))
				 ((C (A B)) (A B C))
				 ((B (A B C)) (A B C))
				 ((C (A B D)) (A B C D)))))
	(dolist (case cases)
	  (let ((args (car case))
			(expected (cadr case)))
		(should (equal (apply #'rsb-insert-var-in-vars args)
					   expected))))))

(ert-deftest rsb-merge-vars ()
  (let ((cases '(((() ()) ())
				 (((A) ()) (A))
				 ((() (A)) (A))
				 (((A) (A)) (A))
				 (((A) (B)) (A B))
				 (((B) (A)) (A B))
				 (((A B) ()) (A B))
				 ((() (A B)) (A B))
				 (((A C) (B)) (A B C))
				 (((B) (A C)) (A B C))
				 (((A B C) (B)) (A B C)))))
	(dolist (case cases)
	  (let ((args (car case))
			(expected (cadr case)))
		(should (equal (apply #'rsb-merge-vars args)
					   expected))))))

(ert-deftest rsb-vars-from-boolexp ()
  (let ((cases '((nil ())
				 (t ())
				 (A (A))
				 ((not A) (A))
				 ((and A A) (A))
				 ((and A B) (A B))
				 ((and B A) (A B))
				 ((or A A) (A))
				 ((or A B) (A B))
				 ((or B A) (A B))
				 ((xor A A) (A))
				 ((xor A B) (A B))
				 ((xor B A) (A B))
				 ((not (and A (not A))) (A))
				 ((not (and A (not B))) (A B))
				 ((not (and B (not A))) (A B))
				 ((not (xor A A)) (A))
				 ((not (xor A B)) (A B))
				 ((not (xor B A)) (A B))
				 ((not (and (and (not A) B) (not (or C D)))) (A B C D)))))
	(dolist (case cases)
	  (let ((form (car case))
			(expected (cadr case)))
		(should (equal (funcall #'rsb-vars-from-boolexp form)
					   expected))))))

(ert-deftest rsb-vars-from-boolexps ()
  (let ((cases '(((nil nil) ())
				 (() ())
				 ((A) (A))
				 ((A A) (A))
				 ((A B) (A B))
				 (((and A B) (or C D)) (A B C D))
				 ((A B C) (A B C)))))
	(dolist (case cases)
	  (let ((boolexps (car case))
			(expected (cadr case)))
		(should (equal (rsb-vars-from-boolexps boolexps)
					   expected))))))

(provide 'rsb-vars-from-boolexps)
;;; rsb-vars-from-boolexps.el ends here
