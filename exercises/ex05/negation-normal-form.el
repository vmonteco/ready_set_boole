#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; negation-normal-form.el --- Rewrite formulas to their negation normal form.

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
(require 'boolexp)

;;; Code:
(defun NNFexpp (form)
  "Return non-nil if FORM is under a NNF form, nil otherwise."
  (or (boolvalp form)
      (boolvarp form)
      (and (listp form)
		   (length> form 0)
		   (symbolp (car form))
		   (let ((fname (symbol-name (car form))))
			 (or (and (equal fname "not")
					  (length= form 2)
					  (or (boolvarp (cadr form))
						  (boolvalp (cadr form))))
				 (and (or (equal fname "and")
						  (equal fname "or"))
					  (length= form 3)
					  (let ((op1 (cadr form))
							(op2 (caddr form)))
						(and (NNFexpp op1)
							 (NNFexpp op2)))))))))

;; Modify expression:
(defun NNFexp (boolexp)
  "Modify BOOLEXP to one of its NNF forms."
  (unless (boolexpp boolexp)
	(signal 'invalid-boolexp-error))
  ;; Since we already ensured that BOOLEXP was a valid boolexp, we don't need
  ;; to ensure again some details like the length of forms for a given car.
  ;; We don't need to check that the length of a list with not as car is 2 or
  ;; that the length of a form starting with a binary operator is 3 for
  ;; instance.
  (if (or (boolvalp boolexp)
		  (boolvarp boolexp))
      ;; If BOOLEXP is either a boolvar or a boolval, just return it.
      boolexp
    ;; If it's not a boolval or a boolvar, it's a list.
	;; Remember, we *already* know that BOOLEXP is an actual boolexp.
	;; So it's a list with an operator as car and at least one operand.
    (let ((symbol (car boolexp))
		  (op1 (cadr boolexp)))
      ;; If it's a not:
      (if (eq symbol 'not)
		  (if (boolvalp op1)
			  (not op1)					; Here we directly return a boolean.
			(if (boolvarp op1)
				;; Were we could've returned BOOLEXP directly.
				;; But formulating explicitly as a notexp is clearer.
				(list 'not op1)
			  ;; if the NOT operand is neither a boolvar or a boolval,
			  ;; then it's a list.
			  ;; And since a NNF only admits a boolvar as a not operand,
			  ;; we have some changes to do.
			  ;; And again, we know that the operand is a boolexp that is
			  ;; neither a boolvar or a boolval, which is a list with at
			  ;; least an operator and an operand.
			  (let ((subexp-symbol (car op1))
					(subexp-op1 (cadr op1)))
				;; If the subexp is a notexp,
				;; then not operators cancel each other.
				(if (eq subexp-symbol 'not)
					(NNFexp subexp-op1)	; We had `(not (not subexp-op1))`.
				  ;; If it isn't a not it's a binary operator expression.
				  ;; For each case, we can get rid of the outer `not` by
				  ;; changing the form to its equivalent negation.
				  ;; (We move the not deeper).
				  ;; We don't care about convertir xor/implies/equivalent
				  ;; yet. That will be done by calling NNFexp recursively.
				  (let ((subexp-op2 (caddr op1)))
					(pcase subexp-symbol
					  ('and (NNFexp (list 'or
										  (list 'not subexp-op1)
										  (list 'not subexp-op2))))
					  ('or (NNFexp (list 'and
										 (list 'not subexp-op1)
										 (list 'not subexp-op2))))
					  ('xor (NNFexp (list 'and
										  (list 'or
												subexp-op1
												(list 'not subexp-op2))
										  (list 'or
												(list 'not subexp-op1)
												subexp-op2))))
					  ('implies (NNFexp (list 'and
											  subexp-op1
											  (list 'not subexp-op2))))
					  ('equivalent (NNFexp (list 'and
												 (list 'or
													   subexp-op1
													   subexp-op2)
												 (list 'or
													   (list 'not subexp-op1)
													   (list 'not subexp-op2)))))))))))
		;; If it's not a notexp, a boolvar or a boolval, then it's a boolexp
		;; with a binary operator as car.
		(let ((op2 (caddr boolexp)))
		  (pcase symbol
			('and
			 (let ((op1 (NNFexp op1))
				   (op2 (NNFexp op2)))
			   ;; If either operand is a boolval, we just return either
			   ;; the other one directly or nil.
			   (if (boolvalp op1)
				   (and op1 op2)
				 (if (boolvalp op2)
					 (and op2 op1)
				   (list 'and op1 op2)))))
			('or
			 (let ((op1 (NNFexp op1))
				   (op2 (NNFexp op2)))
			   ;; If either operand is a boolval, we just return either
			   ;; the other one directly or t.
			   (if (boolvalp op1)
				   (or op1 op2)
				 (if (boolvalp op2)
					 (or op2 op1)
				   (list 'or op1 op2)))))
			;; We convert any of remaining cases (other than or/and)
			;; into orexps or andexps and recursively apply NNFexp on the
			;; result.
			('xor (NNFexp (list 'and
								(list 'or op1 op2)
								(list 'or
									  (list 'not op1)
									  (list 'not op2)))))
			('implies (NNFexp (list
							   'or
							   (list 'not op1)
							   op2)))
			('equivalent (NNFexp (list
								  'and
								  (list 'or op1 (list 'not op2))
								  (list 'or (list 'not op1) op2))))))))))


;; negation-normal-form:
(defun negation-normal-form (formula)
  "Rewrite FORMULA to its negation normal form."
  (boolexp-to-formula (NNFexp (formula-to-boolexp formula))))

;;; Tests:
(ert-deftest NNFexpp-test ()
  (should (NNFexpp 't))
  (should (NNFexpp 'nil))
  (should (NNFexpp 'A))
  (should (NNFexpp 'Z))
  (should (NNFexpp (list 'not 't)))
  (should (NNFexpp (list 'not 'nil)))
  (should (NNFexpp (list 'not 'A)))
  (should (NNFexpp (list 'not 'Z)))
  (should-not (NNFexpp (list 'not (list 'and 't 't))))
  (should-not (NNFexpp (list 'not (list 'or 't 't))))
  (should-not (NNFexpp (list 'not (list 'xor 't 't))))
  (should-not (NNFexpp (list 'not (list 'implies 't 't))))
  (should-not (NNFexpp (list 'not (list 'equivalent 't 't))))
  (should (NNFexpp (list 'and 't 'nil)))
  (should (NNFexpp (list 'or 't 'nil)))
  (should-not (NNFexpp (list 'xor 't 't)))
  (should-not (NNFexpp (list 'implies 't 't)))
  (should-not (NNFexpp (list 'ewuivalent 't 't))))

;; Modify expression tests:
(ert-deftest NNFexp-test ()
  ;; Passing an NNFexp to NNFexp:
  (should (equal (NNFexp 't) 't))
  (should (equal (NNFexp 'nil) 'nil))
  (should (equal (NNFexp 'A) 'A))
  (should (equal (NNFexp 'Z) 'Z))
  (should (equal (NNFexp (list 'not 'A)) (list 'not 'A)))
  ;; These should recompute the expression:
  (should-not (NNFexp (list 'not 't)))
  (should (equal (NNFexp (list 'not 'nil)) 't))
  ;; Simplifying not(not(x)) to x:
  (should (equal (NNFexp (list 'not (list 'not 't))) 't))
  (should-not (NNFexp (list 'not (list 'not 'nil))))
  ;; Applying De Morgan's laws:
  (should-not (NNFexp (list 'not (list 'and 't 't))))
  (should (equal (NNFexp (list 'not (list 'and 'A 'B)))
				 (list 'or (list 'not 'A) (list 'not 'B))))
  (should-not (NNFexp (list 'not (list 'or 't 't))))
  (should (equal (NNFexp (list 'not (list 'or 'A 'B)))
				 (list 'and (list 'not 'A) (list 'not 'B))))
  ;; Replacing XOR:
  (should (equal (NNFexp (list 'xor 'A 'B))
				 (list 'and
					   (list 'or 'A 'B)
					   (list 'or
							 (list 'not 'A)
							 (list 'not 'B)))))
  ;; not(XOR()):
  (should (equal (NNFexp (list 'not (list 'xor 'A 'B)))
				 (list 'and
					   (list 'or 'A (list 'not 'B))
					   (list 'or (list 'not 'A) 'B))))
  ;; Replacing implication:
  (should (equal (NNFexp (list 'implies 'A 'B))
				 (list 'or (list 'not 'A) 'B)))
  (should (equal (NNFexp (list 'not (list 'implies 'A 'B)))
				 (list 'and 'A (list 'not 'B))))
  ;; Replacing equivalence:
  (should (equal (NNFexp (list 'equivalent 'A 'B))
				 (list 'and
					   (list 'or 'A (list 'not 'B))
					   (list 'or (list 'not 'A) 'B))))
  (should (equal (NNFexp (list 'not (list 'equivalent 'A 'B)))
				 (list 'and
					   (list 'or 'A 'B)
					   (list 'or (list 'not 'A) (list 'not 'B))))))


;; negation-normal-form tests:
(ert-deftest negation-normal-form-test ()
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "0"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "1"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "A"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "Z"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "0!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "1!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "A!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "Z!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA&"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB&"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA|"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB|"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA^"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB^"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA="))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB="))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA&!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB&!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA|!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB|!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA^!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB^!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AA=!"))))
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB=!"))))
  (should-error (negation-normal-form "foo") :type 'invalid-formula-error))

(provide 'negation-normal-form)

;;; negation-normal-form.el ends here
