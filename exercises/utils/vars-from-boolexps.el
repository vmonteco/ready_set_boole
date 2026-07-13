#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; vars-from-boolexps.el --- Extract boolean variables from boolexps.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;;; Commentary:
;; The functions vars-from-boolexp and vars-from-boolexps are assumed to
;; receive valid boolexps as parameters.

;; Requirements:
(require 'ert)
(require 'boolexp)

;;; Code:
;; Merge vars lists:
(defun insert-var-in-vars (var vars)
  "Return lexically ordered union set of (list VAR) and VARS."
  ;; VARS is assumed to be an already lexically ordered set.
  (named-let insert-var-in-vars-rec ((vars-head (car vars))
									 (vars-tail (cdr vars)))
	(if vars-head
		(let ((var-name (symbol-name var))
			  (vars-head-name (symbol-name vars-head)))
		  (if (equal var-name vars-head-name)
			  (cons vars-head vars-tail)
			(if (string-greaterp vars-head-name var-name)
				(cons var (cons vars-head vars-tail))
			  (cons vars-head
					(insert-var-in-vars-rec (car vars-tail)
											(cdr vars-tail))))))
	  (list var))))
  
(defun merge-vars (vars1 vars2)
  "Make a lexically ordered union of VARS1 and VARS2 with unicity of symbols."
  ;; VARS1 and VARS2 are assumed to be both already lexically ordered.
  (named-let merge-vars-rec ((vars1-head (car vars1))
							 (vars1-tail (cdr vars1))
							 (result vars2))
	(if vars1-head
		(merge-vars-rec (car vars1-tail)
						(cdr vars1-tail)
						(insert-var-in-vars vars1-head result))
	  result)))

;; Extract vars from boolean expressions:
(defun vars-from-boolexp (boolexp)
  "Extract binary variable from BOOLEXP as an ordered set of symbols."
  ;; BOOLEXP is assumed to be a valid boolexp.
  (if (boolvarp boolexp)
	  (list boolexp)
	(if (and boolexp (listp boolexp))
		;; Since we're assuming a valid boolexp, we know that we have 2 operand
		;; (second and third) at most.
		(let ((op1-vars (vars-from-boolexp (cadr boolexp)))
			  (op2-vars (vars-from-boolexp (caddr boolexp))))
		  (merge-vars op1-vars op2-vars)))))

(defun vars-from-boolexps (boolexps)
  "Extract binary variables from BOOLEXPS as an ordered list of unique symbols."
  ;; BOOLEXP is asusmed to be a list of valid boolexps.
  (if boolexps
	  (merge-vars (vars-from-boolexp (car boolexps))
				  (vars-from-boolexps (cdr boolexps)))))

;;; Tests
(ert-deftest insert-var-in-vars ()
  (should (equal (insert-var-in-vars 'A ()) '(A)))
  (should (equal (insert-var-in-vars 'A '(A)) '(A)))
  (should (equal (insert-var-in-vars 'A '(B)) '(A B)))
  (should (equal (insert-var-in-vars 'B '(A)) '(A B)))
  (should (equal (insert-var-in-vars 'A '(B C)) '(A B C)))
  (should (equal (insert-var-in-vars 'B '(A C)) '(A B C)))
  (should (equal (insert-var-in-vars 'C '(A B)) '(A B C)))
  (should (equal (insert-var-in-vars 'B '(A B C)) '(A B C)))
  (should (equal (insert-var-in-vars 'C '(A B D)) '(A B C D))))

(ert-deftest merge-vars-test ()
  (should (equal (merge-vars () ()) ()))
  (should (equal (merge-vars '(A) ()) '(A)))
  (should (equal (merge-vars () '(A)) '(A)))
  (should (equal (merge-vars '(A) '(A)) '(A)))
  (should (equal (merge-vars '(A) '(B)) '(A B)))
  (should (equal (merge-vars '(B) '(A)) '(A B)))
  (should (equal (merge-vars '(A B) ()) '(A B)))
  (should (equal (merge-vars () '(A B)) '(A B)))
  (should (equal (merge-vars '(A C) '(B)) '(A B C)))
  (should (equal (merge-vars '(B) '(A C)) '(A B C)))
  (should (equal (merge-vars '(A B C) '(B)) '(A B C))))

(ert-deftest vars-from-boolexp-test ()
  (should (equal (vars-from-boolexp 'nil) ()))
  (should (equal (vars-from-boolexp 't) ()))
  (should (equal (vars-from-boolexp 'A) (list 'A)))
  (should (equal (vars-from-boolexp '(not A)) (list 'A)))
  (should (equal (vars-from-boolexp '(and A A)) (list 'A)))
  (should (equal (vars-from-boolexp '(and A B)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(and B A)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(or A A)) (list 'A)))
  (should (equal (vars-from-boolexp '(or A B)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(or B A)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(xor A A)) (list 'A)))
  (should (equal (vars-from-boolexp '(xor A B)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(xor B A)) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(not (and A (not A)))) (list 'A)))
  (should (equal (vars-from-boolexp '(not (and A (not B)))) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(not (and B (not A)))) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(not (xor A A))) (list 'A)))
  (should (equal (vars-from-boolexp '(not (xor A B))) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(not (xor B A))) (list 'A 'B)))
  (should (equal (vars-from-boolexp '(not (and (and (not A) B) (not (or C D)))))
				 (list 'A 'B 'C 'D))))

(ert-deftest vars-from-boolexps-test ()
  (should (equal (vars-from-boolexps '(nil nil)) ()))
  (should (equal (vars-from-boolexps ()) ()))
  (should (equal (vars-from-boolexps (list 'A)) '(A)))
  (should (equal (vars-from-boolexps (list 'A 'A)) '(A)))
  (should (equal (vars-from-boolexps (list 'A 'B)) '(A B)))
  (should (equal (vars-from-boolexps '((and A B) (or C D))) '(A B C D)))
  (should (equal (vars-from-boolexps (list 'A 'B 'C)) '(A B C))))

(provide 'vars-from-boolexps)
;;; vars-from-boolexps.el ends here
