#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-disjunctive-normal-form.el --- Rewrite formulas to their DNF.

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
;; A DNF can be obtained from a NNF by factorizing the disjunctions repeatedly.

;; Requirements:
(require 'ert)

(require 'rsb-boolexp)
(require 'rsb-negation-normal-form)

;;; Code:
(defun rsb-DNFexpp (boolexp)
  "Return non-nil if BOOLEXP is a DNF, nil otherwise."
  (or (rsb-boolvalp boolexp)
	  (rsb-boolvarp boolexp)
	  (and (or (rsb-orexpp boolexp)
			   (and (rsb-andexpp boolexp)
					(not (rsb-orexpp (cadr boolexp)))
					(not (rsb-orexpp (caddr boolexp)))))
		   (not (rsb-boolvalp (cadr boolexp)))
		   (not (rsb-boolvalp (caddr boolexp)))
		   (rsb-DNFexpp (cadr boolexp))
		   (rsb-DNFexpp (caddr boolexp)))
	  (and (rsb-notexpp boolexp)
		   (rsb-boolvarp (cadr boolexp)))))

(defun rsb-prettify-DNFexp (DNF-expression)
  "Re-organize a DNF expression to make it clearer at display."
  (cl-labels ((prettify-orexp (exp)
				(if (rsb-orexpp exp)
					(join-prettified-orexps (prettify-orexp (cadr exp))
											(prettify-orexp (caddr exp)))
				  (prettify-andexp exp)))
			  (prettify-andexp (exp)
				(if (rsb-andexpp exp)
					(join-prettified-andexps (prettify-andexp (cadr exp))
											 (prettify-andexp (caddr exp)))
				  exp))
			  (join-prettified-orexps (l r)
				(if (rsb-orexpp l)
					`(or ,(cadr l)
						  ,(join-prettified-orexps (caddr l) r))
				  `(or ,l ,r)))
			  (join-prettified-andexps (l r)
				(if (rsb-andexpp l)
					`(and ,(cadr l)
						 ,(join-prettified-andexps (caddr l) r))
				  `(and ,l ,r))))
	(prettify-orexp DNF-expression)))

;; Modify expression:
(defun rsb-DNFexp (boolexp)
  "Modify BOOLEXP to one of its DNF forms."
  (rsb-prettify-DNFexp
   (named-let rec ((boolexp (rsb-NNFexp boolexp)))
	 (if (or (rsb-notexpp boolexp)
			 (rsb-boolvarp boolexp)
			 (rsb-boolvalp boolexp))
		 boolexp
	   (let ((DNFop1 (rec (cadr boolexp)))
			 (DNFop2 (rec (caddr boolexp))))
		 (if (rsb-orexpp boolexp)
			 `(or ,DNFop1 ,DNFop2)
		   ;; Here we know that boolexp is an andexp.
		   (if (rsb-orexpp DNFop1)
			   `(or ,(rec `(and ,(cadr DNFop1) ,DNFop2))
					,(rec `(and ,(caddr DNFop1) ,DNFop2)))
			 (if (rsb-orexpp DNFop2)
				 `(or ,(rec `(and ,DNFop1 ,(cadr DNFop2)))
					  ,(rec `(and ,DNFop1 ,(caddr DNFop2))))
			   boolexp))))))))

(defun rsb-disjunctive-normal-form (formula)
  "Rewrite FORMULA to one of its disjunctive normal forms."
  (rsb-boolexp-to-formula (rsb-DNFexp (rsb-formula-to-boolexp formula))))

;;; Tests
(ert-deftest rsb-DNFexpp ()
  (let ((invalid-DNF-formulas '("0!"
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
		(valid-DNF-formulas '("0"  ; We define boolvals as valid DNFs.
							  "1"
							  "A"
							  "A!"
							  "AB|"
							  "AB&"
							  "A!B!|"
							  "A!B!&"
							  "AB&CD&|")))
	(dolist (invalid-formula invalid-DNF-formulas)
	  (should-not (rsb-DNFexpp (rsb-formula-to-boolexp invalid-formula))))
	(dolist (valid-formula valid-DNF-formulas)
	  (should (rsb-DNFexpp (rsb-formula-to-boolexp valid-formula))))))

(let ((formulas '("0"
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
  (ert-deftest rsb-DNFexp ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (dnf (rsb-DNFexp boolexp)))
		(should (rsb-DNFexpp dnf))
		(should (rsb-equivalent-boolexps-p boolexp dnf)))))

  (ert-deftest rsb-disjunctive-normal-form ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (dnf-formula (rsb-disjunctive-normal-form formula))
			 (dnf-boolexp (rsb-formula-to-boolexp dnf-formula)))
		(should (rsb-DNFexpp dnf-boolexp))
		(should (rsb-equivalent-boolexps-p boolexp dnf-boolexp))))))

(provide 'rsb-disjunctive-normal-form)
;;; rsb-disjunctive-normal-form.el ends here
