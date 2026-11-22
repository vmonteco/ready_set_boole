#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-negation-normal-form.el --- Rewrite formulas to their NNF.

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

;;; Commentary:
;; This library introduces the concept of Negation Normal Form (NNFexp).

;; Requirements:
(require 'ert)

(require 'rsb-boolexp)
(require 'rsb-equivalent-boolexps-p)

;;; Code:
(defun rsb-NNFexpp (form)
  "Return non-nil if FORM is under a NNF form, nil otherwise."
  (or (rsb-boolvalp form)
	  (named-let rec ((form form))
		(or (rsb-boolvarp form)
			(and (rsb-notexpp form)
				 (rsb-boolvarp (cadr form)))
			(and (or (rsb-orexpp form)
					 (rsb-andexpp form))
				 (rec (cadr form))
				 (rec (caddr form)))))))

;; Modify expression:
(defun rsb-NNFexp (boolexp)
  "Modify BOOLEXP to one of its NNF forms."
  (unless (rsb-boolexpp boolexp)
	(signal 'rsb-invalid-boolexp-error))
  (if (rsb-boolvalp boolexp)
	  boolexp
	(named-let rec ((boolexp boolexp))
	  (cond ((rsb-boolvalp boolexp) boolexp)
			((rsb-boolvarp boolexp) boolexp)
			((rsb-notexpp boolexp)
			 (let ((op (cadr boolexp)))
			   (cond ((rsb-boolvalp op) (not op))
					 ((rsb-boolvarp op) boolexp)
					 ((rsb-notexpp op) (rec (cadr op)))
					 ((rsb-orexpp op) (rec `(and ,(rec `(not ,(cadr op)))
												 ,(rec `(not ,(caddr op))))))
					 ((rsb-andexpp op) (rec `(or ,(rec `(not ,(cadr op)))
												 ,(rec `(not ,(caddr op))))))
					 (t (rec `(not ,(rec op)))))))
			((rsb-andexpp boolexp)
 			 (let ((op1 (rec (cadr boolexp)))
				   (op2 (rec (caddr boolexp))))
			   (cond ((rsb-boolvalp op1) (if op1 op2 nil))
					 ((rsb-boolvalp op2) (if op2 op1 nil))
					 (t `(and ,op1 ,op2)))))
			((rsb-orexpp boolexp)
			 (let ((op1 (rec (cadr boolexp)))
				   (op2 (rec (caddr boolexp))))
			   (cond ((rsb-boolvalp op1) (or op1 op2))
					 ((rsb-boolvalp op2) (or op2 op1))
					 (t `(or ,op1 ,op2)))))
			((rsb-xorexpp boolexp) `(and (or ,(rec (cadr boolexp))
											 ,(rec (caddr boolexp)))
										 (or ,(rec `(not ,(cadr boolexp)))
											 ,(rec `(not ,(caddr boolexp))))))
			((rsb-impexpp boolexp) `(or ,(rec `(not ,(cadr boolexp)))
										,(rec (caddr boolexp))))
			((rsb-eqexpp boolexp) `(and (or ,(rec (cadr boolexp))
											,(rec `(not ,(caddr boolexp))))
										(or ,(rec `(not ,(cadr boolexp)))
											,(rec (caddr boolexp)))))))))

;; negation-normal-form:
(defun rsb-negation-normal-form (formula)
  "Rewrite FORMULA to its negation normal form."
  (rsb-boolexp-to-formula (rsb-NNFexp (rsb-formula-to-boolexp formula))))

;;; Tests:
(ert-deftest rsb-NNFexpp ()
  (let ((cases '((t t)
				 (nil t)
				 (A t)
				 (Z t)
				 ((not t) nil)
				 ((not nil) nil)
				 ((not A) t)
				 ((not Z) t)
				 ((not (and t t)) nil)
				 ((not (or t t)) nil)
				 ((not (xor t t)) nil)
				 ((not (rsb-implies t t)) nil)
				 ((not (rsb-equivalent t t)) nil)
				 ((and t nil) nil)
				 ((or t nil) nil)
				 ((or nil nil) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((and A B) t)
				 ((or A B) t)
				 ((xor A B) nil)
				 ((rsb-implies A B) nil)
				 ((rsb-equivalent A B) nil))))
	(dolist (case cases)
	  (let ((form (car case))
			(exp (cadr case)))
		(should (rsb-logical= (rsb-NNFexpp form)
							  exp))))))

;; Modify expression tests:
(ert-deftest rsb-NNFexp ()
  (let ((boolexps '(t
					nil
					A
					Z
					(not A)
					(not t)
					(not nil)
					(not (not t))
					(not (not nil))
					(not (and t t))
					(not (and A B))
					(not (or t t))
					(not (or A B))
					(xor A B)
					(not (xor A B))
					(rsb-implies A B)
					(not (rsb-implies A B))
					(rsb-equivalent A B)
					(not (rsb-equivalent A B)))))
	(dolist (boolexp boolexps)
	  (let ((nnf (rsb-NNFexp boolexp)))
		(should (rsb-NNFexpp nnf))
		(should (rsb-equivalent-boolexps-p nnf boolexp))))))

;; negation-normal-form tests:
(ert-deftest rsb-negation-normal-form ()
  (let ((formulas '("0"
					"1"
					"A"
					"Z"
					"0!"
					"1!"
					"A!"
					"Z!"
					"AA&"
					"AB&"
					"AA|"
					"AB|"
					"AA^"
					"AB^"
					"AA="
					"AB="
					"AA&!"
					"AB&!"
					"AA|!"
					"AB|!"
					"AA^!"
					"AB^!"
					"AA=!"
					"AA=!")))
	(dolist (formula formulas)
	  (let ((boolexp (rsb-formula-to-boolexp formula))
			(nnf (rsb-formula-to-boolexp
				  (rsb-negation-normal-form formula))))
		(should (rsb-NNFexpp nnf))
		(should (rsb-equivalent-boolexps-p nnf boolexp)))))
  (should-error (rsb-negation-normal-form "foo")
				:type 'rsb-invalid-formula-error))

(provide 'rsb-negation-normal-form)
;;; rsb-negation-normal-form.el ends here
