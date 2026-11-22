#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; conjunctive-normal-form.el --- Rewrite formulas to their CNF.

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
;; A CNF can be obtained from a NNF by distributing the disjunctions.

;; Requirements:
(require 'ert)

(require 'rsb-boolexp)
(require 'rsb-negation-normal-form)

;;; Code:
(defun rsb-CNFexpp (boolexp)
  "Return non-nil if BOOLEXP is a CNF, nil otherwise."
  (or (rsb-boolvalp boolexp)
	  (rsb-boolvarp boolexp)
	  (and (or (rsb-andexpp boolexp)
			   (and (rsb-orexpp boolexp)
					(not (rsb-andexpp (cadr boolexp)))
					(not (rsb-andexpp (caddr boolexp)))))
		   (not (rsb-boolvalp (cadr boolexp)))
		   (not (rsb-boolvalp (caddr boolexp)))
		   (rsb-CNFexpp (cadr boolexp))
		   (rsb-CNFexpp (caddr boolexp)))
	  (and (rsb-notexpp boolexp)
		   (rsb-boolvarp (cadr boolexp)))))

(defun rsb-prettify-CNFexp (CNF-expression)
  "Re-organize a CNF expression to make it clearer at display."
  (cl-labels ((prettify-andexp (exp)
				(if (rsb-andexpp exp)
					(join-prettified-andexps (prettify-andexp (cadr exp))
											 (prettify-andexp (caddr exp)))
				  (prettify-orexp exp)))
			  (prettify-orexp (exp)
				(if (rsb-orexpp exp)
					(join-prettified-orexps (prettify-orexp (cadr exp))
											(prettify-orexp (caddr exp)))
				  exp))
			  (join-prettified-andexps (l r)
				(if (rsb-andexpp l)
					`(and ,(cadr l)
						  ,(join-prettified-andexps (caddr l) r))
				  `(and ,l ,r)))
			  (join-prettified-orexps (l r)
				(if (rsb-orexpp l)
					`(or ,(cadr l)
						 ,(join-prettified-orexps (caddr l) r))
				  `(or ,l ,r))))
	(prettify-andexp CNF-expression)))

;; Modify expression:
(defun rsb-CNFexp (boolexp)
  "Modify BOOLEXP to one of its Conjunctive Normal Forms.."
  (rsb-prettify-CNFexp
   (named-let rec ((boolexp (rsb-NNFexp boolexp)))
	 (if (or (rsb-notexpp boolexp)
			 (rsb-boolvarp boolexp)
			 (rsb-boolvalp boolexp))
		 boolexp
	   (let ((CNFop1 (rec (cadr boolexp)))
			 (CNFop2 (rec (caddr boolexp))))
		 (if (rsb-andexpp boolexp)
			 (list 'and CNFop1 CNFop2)
		   ;; Here, we know that boolexp is an orexp.
		   (if (rsb-andexpp CNFop1)
			   `(and ,(rec `(or ,(cadr CNFop1) ,CNFop2))
					 ,(rec `(or ,(caddr CNFop1) ,CNFop2)))
			 (if (rsb-andexpp CNFop2)
				 `(and ,(rec `(or ,CNFop1 ,(cadr CNFop2)))
					   ,(rec `(or ,CNFop1 ,(caddr CNFop2))))
			   boolexp))))))))

;; conjunctive-normal-form:
(defun rsb-conjunctive-normal-form (formula)
  "Rewrite FORMULA to one of its Conjunctive Normal Forms."
  (rsb-boolexp-to-formula (rsb-CNFexp (rsb-formula-to-boolexp formula))))

;;; Tests:
(ert-deftest rsb-CNFexpp ()
  (let ((valid-CNF-formulas '("0"
							  "1"
							  "A"
							  "A!"
							  "AB|"
							  "AB&"
							  "A!B!|"
							  "A!B!&"
							  "AB|CD|&"
							  "A!B|C&"
							  "A!B!|CD||"
							  "A!B!|CD|&"))
		(invalid-CNF-formulas '("0!"
								"1!"
								"0!!"
								"1!!"
								"A!!"
								"AB^"
								"AB>"
								"AB="
								"AB|!"
								"A0|"
								"1B&"
								"AB&!"
								"AB&CD&|"
								"A!B!|!CD|&"
								"A!B!&CD||")))
	(dolist (valid-formula valid-CNF-formulas)
	  (should (rsb-CNFexpp (rsb-formula-to-boolexp valid-formula))))
	(dolist (invalid-formula invalid-CNF-formulas)
	  (should-not (rsb-CNFexpp (rsb-formula-to-boolexp invalid-formula))))))

(let ((formulas '("0"
				  "1"
				  "A"
				  "A!"
				  "AB|"
				  "AB&"
				  "AB^"
				  "AB="
				  "A!B!&!CD&|"
				  "A!B!|CD&&"
				  "AB&!"
				  "AB|!"
				  "A!!"
				  "1!"
				  "0!"
				  "A0&"
				  "B1|"
				  "AB&C|D!EF!|&!&"
				  "AB&CD>="
				  "AB!|C|")))
  (ert-deftest rsb-CNFexp ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (cnf (rsb-CNFexp boolexp)))
		(should (rsb-CNFexpp cnf))
		(should (rsb-equivalent-boolexps-p boolexp cnf)))))

  (ert-deftest rsb-conjunctive-normal-form ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (cnf-formula (rsb-conjunctive-normal-form formula))
			 (cnf-boolexp (rsb-formula-to-boolexp cnf-formula)))
		(should (rsb-CNFexpp cnf-boolexp))
		(should (rsb-equivalent-boolexps-p boolexp cnf-boolexp))))))

(provide 'rsb-conjunctive-normal-form)
;;; rsb-conjunctive-normal-form.el ends here
