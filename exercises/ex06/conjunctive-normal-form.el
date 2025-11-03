#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; conjunctive-normal-form --- Rewrite formulas to their conjunctive normal form.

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
;; A CNF can be obtained from a NNF by distributing the disjunctions repeatedly.

;; Requirements:
(require 'ert)
(require 'boolexp)
(require 'negation-normal-form)

;;; Code:
(defun CNFexpp (boolexp)
  "Return non-nil if BOOLEXP is a CNF, nil otherwise."
  (or (boolvalp boolexp)
	  (boolvarp boolexp)
	  (and (or (andexpp boolexp)
			   (and (orexpp boolexp)
					(not (andexpp (cadr boolexp)))
					(not (andexpp (caddr boolexp)))))
		   (not (boolvalp (cadr boolexp)))
		   (not (boolvalp (caddr boolexp)))
		   (CNFexpp (cadr boolexp))
		   (CNFexpp (caddr boolexp)))
	  (and (notexpp boolexp)
		   (boolvarp (cadr boolexp)))))

(defun simplify-CNFexp (CNF-expression)
  CNF-expression)

(defun prettify-CNFexp (CNF-expression)
  "Re-organize a CNF expression to make it clearer at display."
  (cl-labels ((prettify-CNF-andexp (exp)
				(if (andexpp exp)
					(join-prettified-CNF-andexps (prettify-CNF-andexp (cadr exp))
												 (prettify-CNF-andexp (caddr exp)))
				  (prettify-CNF-orexp exp)))
			  (prettify-CNF-orexp (exp)
				(if (orexpp exp)
					(join-prettified-CNF-orexps (prettify-CNF-orexp (cadr exp))
												(prettify-CNF-orexp (caddr exp)))
				  exp))
			  (join-prettified-CNF-andexps (left right)
				(if (andexpp left)
					(list 'and
						  (cadr left)
						  (join-prettified-CNF-andexps (caddr left)
													   right))
				  (list 'and
						left
						right)))
			  (join-prettified-CNF-orexps (left right)
				(if (orexpp left)
					(list 'or
						  (cadr left)
						  (join-prettified-CNF-orexps (caddr left)
													  right))
				  (list 'or
						left
						right))))
	(prettify-CNF-andexp CNF-expression)))


;; Modify expression:
(defun CNFexp (boolexp)
  "Modify BOOLEXP to one of its CNF forms."
  (simplify-CNFexp
   (prettify-CNFexp
	(named-let CNFexp-rec ((boolexp (NNFexp boolexp)))
	  (if (or (notexpp boolexp)
			  (boolvarp boolexp)
			  (boolvalp boolexp))
		  boolexp
		(let ((CNFop1 (CNFexp-rec (cadr boolexp)))
			  (CNFop2 (CNFexp-rec (caddr boolexp))))
		  (if (andexpp boolexp)
			  (list 'and CNFop1 CNFop2)
			;; Here, we know that boolexp is an orexp.
			;; If the first operand is an andexp, we distribute.
			;; NB: Do we need to distribute both if both are andexps?
			;; Since if we distribute the first one, it turns into an and.
			;; Or does it change something deeper in an AND that should then be brought higher?
			;; NB-bis: Since CNFop1 and CNFop2 are the result of CNFexp-rec, they're already
			;; CNF. Which means that if there are andexps in their trees, they're already top-level.
			;; (AB).C+DE<=>(AB+DE).(C+DE)
			;; This implies that now a subexpression isn't a CNF anymore. We have to re-run CNFexp
			;; on it.
			(if (andexpp CNFop1)
				(list 'and
					  (CNFexp-rec (list 'or
										(cadr CNFop1)
										CNFop2))
					  (CNFexp-rec (list 'or
										(caddr CNFop1)
										CNFop2)))
			  (if (andexpp CNFop2)
				  (list 'and
						(CNFexp-rec (list 'or
										  CNFop1
										  (cadr CNFop2)))
						(CNFexp-rec (list 'or
										  CNFop1
										  (caddr CNFop2))))
				boolexp)))))))))

;; conjunctive-normal-form:
(defun conjunctive-normal-form (formula)
  "Rewrite FORMULA to its conjunctive normal form."
  (boolexp-to-formula (CNFexp (formula-to-boolexp formula))))

;;; Tests:
(ert-deftest CNFexpp-test ()
  ;; We define boolean values as valid CNF.
  (should (CNFexpp (formula-to-boolexp "1")))
  (should (CNFexpp (formula-to-boolexp "0")))

  (should (CNFexpp (formula-to-boolexp "A")))
  (should (CNFexpp (formula-to-boolexp "A!")))
  (should (CNFexpp (formula-to-boolexp "AB|")))
  (should (CNFexpp (formula-to-boolexp "AB&")))

  (should-not (CNFexpp (formula-to-boolexp "AB^")))
  (should-not (CNFexpp (formula-to-boolexp "AB>")))
  (should-not (CNFexpp (formula-to-boolexp "AB=")))

  (should (CNFexpp (formula-to-boolexp "A!B|C&")))
  (should (CNFexpp (formula-to-boolexp "A!B!|CD||")))
  (should (CNFexpp (formula-to-boolexp "A!B!|CD|&")))
  (should-not (CNFexpp (formula-to-boolexp "A!B!|!CD|&")))
  (should (CNFexpp (formula-to-boolexp "A!B!&CD|&")))
  (should-not (CNFexpp (formula-to-boolexp "A!B!&CD||")))
  (should-not (CNFexpp (formula-to-boolexp "AB|!")))
  (should-not (CNFexpp (formula-to-boolexp "AB&!")))
  (should-not (CNFexpp (formula-to-boolexp "A!!")))
  (should-not (CNFexpp (formula-to-boolexp "1!")))
  (should-not (CNFexpp (formula-to-boolexp "0!")))
  (should-not (CNFexpp (formula-to-boolexp "A0|")))
  (should-not (CNFexpp (formula-to-boolexp "1B&"))))

(ert-deftest CNFexp-test ()
  (let ((a (CNFexp (formula-to-boolexp "0"))) ))
  (should (CNFexpp (CNFexp (formula-to-boolexp "0"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "1"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "A"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "A!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB|"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB&"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB^"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB>"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB="))))

  (should (CNFexpp (CNFexp (formula-to-boolexp "A!B!|!CD|&"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "A!B!&CD||"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB|!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB&!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "A!!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "1!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "0!"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "A0|"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "B1&"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB|C&D!EF!&|!|"))))
  (should (CNFexpp (CNFexp (formula-to-boolexp "AB^CD>=")))))

(provide 'conjunctive-normal-form)
;;; conjunctive-normal-form.el ends here

