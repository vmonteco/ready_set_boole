#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; disjunctive-normal-form.el --- Rewrite formulas to their disjunctive normal form.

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

;; Grant access to ../ex05 content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "ex05"))

;;; Commentary:
;; A CNF can be obtained from a NNF by developping the conjunctions repeatedly.

;; Requirements:
(require 'ert)
(require 'boolexp)
(require 'negation-normal-form)

;;; Code:
(defun DNFexpp (boolexp)
  "Return non-nil if BOOLEXP is a DNF, nil otherwise."
  (or (boolvalp boolexp)
	  (boolvarp boolexp)
	  (and (or (orexpp boolexp)
			   (and (andexpp boolexp)
					(not (orexpp (cadr boolexp)))
					(not (orexpp (caddr boolexp)))))
		   (not (boolvalp (cadr boolexp)))
		   (not (boolvalp (caddr boolexp)))
		   (DNFexpp (cadr boolexp))
		   (DNFexpp (caddr boolexp)))
	  (and (notexpp boolexp)
		   (boolvarp (cadr boolexp)))))

(defun prettify-DNFexp (DNF-expression)
  "Re-organize a DNF expression to make it clearer at display."
  (cl-labels ((prettify-DNF-orexp (exp)
				(if (orexpp exp)
					(join-prettified-DNF-orexps (prettify-DNF-orexp (cadr exp))
												(prettify-DNF-orexp (caddr exp)))
				  (prettify-DNF-andexp exp)))
			  (prettify-DNF-andexp (exp)
				(if (andexpp exp)
					(join-prettified-DNF-andexps (prettify-DNF-andexp (cadr exp))
												 (prettify-DNF-andexp (caddr exp)))
				  exp))
			  (join-prettified-DNF-orexps (left right)
				(if (orexpp left)
					(list 'or
						  (cadr left)
						  (join-prettified-DNF-orexps (caddr left)
													  right))
				  (list 'or
						left
						right)))
			  (join-prettified-DNF-andexps (left right)
				(if (andexpp left)
					(list 'and
						  (cadr left)
						  (join-prettified-DNF-andexps (caddr left)
													   right))
				  (list 'and
						left
						right))))
	(prettify-DNF-orexp DNF-expression)))

;; Modify expression:
(defun DNFexp (boolexp)
  "Modify BOOLEXP to one of its DNF forms."
  (prettify-DNFexp
   (named-let DNFexp-rec ((boolexp (NNFexp boolexp)))
	 (if (or (notexpp boolexp)
			 (boolvarp boolexp)
			 (boolvalp boolexp))
		 boolexp
	   (let ((DNFop1 (DNFexp-rec (cadr boolexp)))
			 (DNFop2 (DNFexp-rec (caddr boolexp))))
		 (if (orexpp boolexp)
			 (list 'or DNFop1 DNFop2)
		   ;; Here we know that boolexp is an andexp.
		   (if (orexpp DNFop1)
			   (list 'or
					 (DNFexp-rec (list 'and
									   (cadr DNFop1)
									   DNFop2))
					 (DNFexp-rec (list 'and
									   (caddr DNFop1)
									   DNFop2)))
			 (if (orexpp DNFop2)
				 (list 'or
					   (DNFexp-rec (list 'and
										 DNFop1
										 (cadr DNFop2)))
					   (DNFexp-rec (list 'and
										 DNFop1
										 (caddr DNFop2))))
			   boolexp))))))))

(defun disjunctive-normal-form (formula)
  "Rewrite FORMULA to one of its disjunctive normal forms."
  (boolexp-to-formula (DNFexp (formula-to-boolexp formula))))

;;; Tests
(ert-deftest DNFexpp ()
  (let ((not-DNF-formulas '( "0!"
							 "1!"
							 "0!!"
							 "1!!"
							 "A!!"
							 "AB^"
							 "AB>"
							 "AB="
							 "AB|!"
							 "AB&!"
							 "AB|CD|&"))
		(DNF-formulas '( "0"			; We define boolvals as valid DNFs.
						 "1"
						 "A"
						 "A!"
						 "AB|"
						 "AB&"
						 "A!B!|"
						 "A!B!&"
						 "AB&CD&|")))
	(dolist (formula not-DNF-formulas)
	  (should-not (DNFexpp (formula-to-boolexp formula))))
	(dolist (formula DNF-formulas)
	  (should (DNFexpp (formula-to-boolexp formula))))))

(let ((formulas '( "0"
				   "1"
				   "A"
				   "A!"
				   "AB|"
				   "AB&"
				   "AB^"
				   "AB="
				   
				   "A!B!|!CD|&"
				   "A!B!&CD||"
				   "AB|!"
				   "AB&!"
				   "A!!"
				   "1!"
				   "0!"
				   "A0|"
				   "B1&"
				   "AB|C&D!EF!&|!|"
				   "AB&CD>=")))
  (ert-deftest DNFexp ()
	(dolist (formula formulas)
	  (should (DNFexpp (DNFexp (formula-to-boolexp formula))))))

  (ert-deftest disjunctive-normal-form ()
	(dolist (formula formulas)
	  (should (DNFexpp (formula-to-boolexp (disjunctive-normal-form
											formula)))))))

(provide 'disjunctive-normal-form)
;;; disjunctive-normal-form.el ends here
