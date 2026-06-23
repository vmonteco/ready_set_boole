#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; negation-normal-form.el --- Rewrite formulas to their negation normal form.

;;; Commentary:
;; This library offers functions to handle boolean expressions.
;; A boolean expression ("boolexp") is an elisp form.
;; A boolexp can be:
;; - A "boolval":
;;   A boolean value symbol ('t or 'nil).
;; - A "boolvar":
;;   A symbol with a name of length one consisting in a single uppercase
;;   alphabetic character (A-Z).
;; - A "notexp":
;;   A list of two elements, the first element being the 'not symbol and
;;   the second one a boolexp operand.
;; - An "orexp":
;;   A list of three elements, the first element being the 'or symbol and
;;   the two remaining elements being boolean expression operands.
;; - An "andexp":
;;   A list of three elements, the first element being the 'and symbol and
;;   the two remaining elements being boolean expression operands.
;; - A "xorexp":
;;   A list of three elements, the first element being the 'xor symbol and
;;   the two remaining elements being boolean expression operands.
;; - An "impexp":
;;   A list of three elements, the first element being the 'implies symbol and
;;   the two remaining elements being boolean expressions.  An impexp depicts
;;   a logical implication between two boolean expression operands.
;; - An "eqexp":
;;   A list of three elements, the first element being the 'equivalent symbol
;; It also introduces the concept of Negation Normal Form (NNFexp).



;; Requirements:
(require 'ert)

;;; Code:

;; Errors:
(define-error 'invalid-formula-error "Invalid formula")
(define-error 'invalid-boolexp-error "Invalid boolexp")

;; Logical functions:
(defun implies (bool1 bool2)
  "Return nil if BOOL1 is non-nil and BOOL2 is nil, t otherwise."
  (if (and bool1 (not bool2))
      nil
    t))

(defun equivalent (bool1 bool2)
  "Return t if BOOL1 and BOOL2 are logically equivalent, nil otherwise.\
Two different non-nil values are logically equivalent."
  (eq (not bool1) (not bool2)))

;; Predicates:
(defun boolexpp (form)
  "Return non-nil if FORM is a valid boolean expression, nil otherwise."
  (or (boolvalp form)
      (boolvarp form)
      (notexpp form)
      (andexpp form)
      (orexpp form)
      (xorexpp form)
      (impexpp form)
      (eqexpp form)))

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
		      (or (boolvarp (car (cdr form)))
			  (boolvalp (car (cdr form)))))
		 (and (or (equal fname "and")
			  (equal fname "or"))
		      (length= form 3)
		      (let ((op1 (car (cdr form)))
			    (op2 (car (cdr (cdr form)))))
			(and (NNFexpp op1)
			     (NNFexpp op2)))))))))

(defun boolvalp (form)
  "Return non-nil if FORM is a literal t or nil, nil otherwise."
  (and (symbolp form)
       (let ((name (symbol-name form)))
	 (or (equal name "t")
	     (equal name "nil")))))

(defun boolvarp (form)
  "Return non-nil if FORM is a boolean variable, nil otherwise."
  (and (symbolp form)
       (let ((name (symbol-name form)))
	 (and (length= name 1)
	      (let ((char (aref name 0)))
		(and (<= char ?Z)
		     (>= char ?A)))))))

(defun notexpp (form)
  "Return non-nil if FORM is a NOT expression, nil otherwise."
  (and (listp form)
       (length= form 2)
       (let ((f (car form))
	     (a (car (cdr form))))
	 (and (symbolp f)
	      (equal (symbol-name f) "not")
	      (boolexpp a)))))

(defun andexpp (form)
  "Return non-nil if FORM is an AND expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
	     (a1 (car (cdr form)))
	     (a2 (car (cdr (cdr form)))))
	 (and (symbolp f)
	      (equal (symbol-name f) "and")
	      (boolexpp a1)
	      (boolexpp a2)))))

(defun orexpp (form)
  "Return non-nil if FORM is an OR expresssion, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
	     (a1 (car (cdr form)))
	     (a2 (car (cdr (cdr form)))))
	 (and (symbolp f)
	      (equal (symbol-name f) "or")
	      (boolexpp a1)
	      (boolexpp a2)))))

(defun xorexpp (form)
  "Return non-nil if FORM is a XOR expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
	     (a1 (car (cdr form)))
	     (a2 (car (cdr (cdr form)))))
	 (and (symbolp f)
	      (equal (symbol-name f) "xor")
	      (boolexpp a1)
	      (boolexpp a2)))))

(defun impexpp (form)
  "Return non-nil if FORM is an implication expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
	     (a1 (car (cdr form)))
	     (a2 (car (cdr (cdr form)))))
	 (and (symbolp f)
	      (equal (symbol-name f) "implies")
	      (boolexpp a1)
	      (boolexpp a2)))))

(defun eqexpp (form)
  "Return non-nil if FORM is an equivalence expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
	     (a1 (car (cdr form)))
	     (a2 (car (cdr (cdr form)))))
	 (and (symbolp f)
	      (equal (symbol-name f) "equivalent")
	      (boolexpp a1)
	      (boolexpp a2)))))

;; String to expression:
(defun formula-to-boolexps (formula)
  "Convert FORMULA to list of boolexp expressions."
  (named-let formula-to-boolexps-rec ((formula formula) (exps nil))
    (if (length> formula 0)
	(let* ((formula-head-char (aref formula 0))
	       (formula-head (substring formula 0 1))
	       (formula-tail (substring formula 1))
	       (exps
		(if (string-match formula-head "&|^>=")
		    ;; Binary operators
		    (progn
		      (unless (length> exps 1)
			(signal 'invalid-formula-error
				(format (concat "Not enough operands retrieved "
						"for binary operator token %c")
					formula-head-char)))
		      (let ((symbol (pcase formula-head-char
				      (?& 'and)
				      (?| 'or)
				      (?^ 'xor)
				      (?> 'implies)
				      (?= 'equivalent)))
			    (op1 (car (cdr exps)))
			    (op2 (car exps)))
			(append (list (list symbol op1 op2))
				(cdr (cdr exps)))))
		  (if (string-match formula-head "!")
		      ;; Unary operators
		      (progn
			(unless (length> exps 0)
			  (signal 'invalid-formula-error
				  (format (concat "Not enough operands retrieved "
						  "for unary operator token %c")
					  formula-head-char)))
			(append (list (list  'not (car exps)))
				(cdr exps )))
		    ;; If it's not an operator it should be a boolval or a boolvar
		    (if (and (>= formula-head-char ?A)
			     (<= formula-head-char ?Z))
			;; Boolvar case.
			(append (list (intern formula-head)) exps)
		      (if (string-match formula-head "01")
			  ;; Boolval case.
			  (append (list (eq formula-head-char ?1)) exps)
			;; In other cases, it's an invalid token.
			(signal 'invalid-formula-error
				(format "Invalid token: %c" formula-head-char))))))))
	  (formula-to-boolexps-rec formula-tail exps))
      exps)))

(defun formula-to-boolexp (formula)
  "Convert FORMULA to a boolexp.  \
An error is signaled if FORMULA isn't equivalent to a single expression."
  (let* ((exps (formula-to-boolexps formula))
	(length (length exps)))
    (unless (= length 1)
      (signal 'invalid-formula-error
	      (format "Formula %s resolved to %d boolexps (expected 1)"
		      formula
		      length)))
    (car exps)))

;; Modify expression:
(defun NNFexp (boolexp)
  "Modify BOOLEXP to one of its NNF forms."
  ;; We're assuming that NNFexp receives a valid boolexp.
  (if (or (boolvalp boolexp)
	  (boolvarp boolexp))
      ;; If BOOLEXP is either a boolvar or a boolval, just return it.
      boolexp
    ;; If it's not, it's a list.
    (let ((symbol (car boolexp))
	  (op1 (car (cdr boolexp))))
      ;; If it's a not:
      (if (eq symbol 'not)
	  (if (boolvalp op1)
	      (not op1)
	    (if (boolvarp op1)
		(list 'not op1)
	      ;; If the NOT operand is neither a boolvar or a boolval,
	      ;; then it's a list.
	      (let ((subexpsymbol (car op1))
		    (subexpop1 (car (cdr op1))))
		;; If the subexp is a notexp,
		;; then not operators cancel each other.
		(if (eq subexpsymbol 'not)
		    (NNFexp subexpop1)
		  ;; If it's not a not it's a binary operator expression.
		  (let ((subexpop2 (car (cdr (cdr op1)))))
		    (pcase subexpsymbol
		      ('and (NNFexp (list 'or
					  (list 'not subexpop1)
					  (list 'not subexpop2))))
		      ('or (NNFexp (list 'and
					 (list 'not subexpop1)
					 (list 'not subexpop2))))
		      ('xor (NNFexp (list 'equivalent subexpop1 subexpop2)))
		      ('implies (NNFexp (list 'and
					      subexpop1
					      (list 'not subexpop2))))
		      ('equivalent (NNFexp (list 'xor
						 subexpop1
						 subexpop2)))))))))
	;; If it's not a not: it's a binary operator expression.
	(let ((op2 (car (cdr (cdr boolexp)))))
	  (pcase symbol
	    ('and
	     (let ((op1 (NNFexp op1))
		   (op2 (NNFexp op2)))
	       (if (boolvalp op1)
		   (and op1 op2)
		 (if (boolvalp op2)
		     (and op2 opq)
		   (list 'and op1 op2)))))
	    ('or
	     (let ((op1 (NNFexp op1))
		   (op2 (NNFexp op2)))
	       (if (boolvalp op1)
		   (or op1 op2)
		 (if (boolvalp op2)
		     (or op2 op1)
		   (list 'or op1 op2)))))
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

;; Expression to string:
(defun boolexp-to-string (boolexp)
  "Convert BOOLEXP to its string representation."
  (if (boolvalp boolexp)
      (if boolexp "1" "0")
    (if (boolvarp boolexp)
	(symbol-name boolexp)
      (progn
	(unless
	    (listp boolexp)
	  (signal 'invalid-boolexp-error
		  (format "%s is neither a boolval, a boolvar or a list" boolexp)))
	(unless
	    (length> boolexp 1)
	  (signal 'invalid-boolexp-error
		  (format "%s is a list but can't be a boolexp (not enough arguments)"
			  boolexp)))
	(if (and (eq (car boolexp) 'not)
		 (length= boolexp 2))
	    (concat (boolexp-to-string (car (cdr boolexp))) "!")
	  (progn
	    (unless (length= boolexp 3)
	      (signal 'invalid-boolexp-error
		      (format (concat "%s is a list but isn't a notexp and "
				      "can't be a binary expression (hasn't a "
				      "length of 3)")
			      boolexp)))
	    (let ((operator-string
		   (pcase (car boolexp)
		     ('and "&")
		     ('or "|")
		     ('xor "^")
		     ('implies ">")
		     ('equivalent "=")
		     (_ (signal 'invalid-boolexp-error
				(format (concat "%s isn't a known binary "
						"operator"))))))
		(op1 (boolexp-to-string (car (cdr boolexp))))
		(op2 (boolexp-to-string (car (cdr (cdr boolexp))))))
	    (concat op1 op2 operator-string))))))))

;; negation-normal-form:
(defun negation-normal-form (formula)
  "Rewrite FORMULA to its negation normal form."
  (boolexp-to-string (NNFexp (formula-to-boolexp formula))))

;;; Tests:
;; Logical functions tests:
(ert-deftest implies-test ()
  (should (implies nil nil))
  (should (implies nil t))
  (should-not (implies t nil))
  (should (implies t t)))

(ert-deftest equivalent-test ()
  (should (equivalent nil nil))
  (should-not (equivalent nil t))
  (should-not (equivalent t nil))
  (should (equivalent t t)))

;; Predicates tests:
(ert-deftest boolexpp-test ()
  ;; boolval:
  (should (boolexpp 't))
  (should-not (boolexpp "t"))
  (should (boolexpp 'nil))
  (should-not (boolexpp "nil"))
  ;; boolvar:
  (should (boolexpp 'A))
  (should-not (boolexpp "A"))
  (should-not (boolexpp 'AB))
  (should-not (boolexpp 'a))
  (should-not (boolexpp '1))
  (should (boolexpp 'B))
  (should (boolexpp 'Z))
  ;; notexp:
  (should (boolexpp (list 'not 't)))
  (should (boolexpp (list 'not 'nil)))
  (should (boolexpp (list 'not (list 'not 't))))
  (should (boolexpp (list 'not 'A)))
  (should-not (boolexpp (list 'not 'AB)))
  (should-not (boolexpp (list 'not "A")))
  (should-not (boolexpp (list 'not)))
  (should-not (boolexpp (list 'not 'A 'A)))
  (should-not (boolexpp 'not))
  ;; andexp:
  (should (boolexpp (list 'and 'nil 'nil)))
  (should (boolexpp (list 'and (list 'and 'A 'B) 't)))
  (should-not (boolexpp (list 'and)))
  (should-not (boolexpp (list 'and 'nil)))
  (should-not (boolexpp (list 'and 'nil 't 't)))
  (should-not (boolexpp (list 'and 'nil "A")))
  ;; orexp:
  (should (boolexpp (list 'or 't 't)))
  (should (boolexpp (list 'or (list 'or 't 't) 't)))
  (should-not (boolexpp (list 'or)))
  (should-not (boolexpp (list 'or 'nil)))
  (should-not (boolexpp (list 'or 'nil 'nil 'nil)))
  (should-not (boolexpp (list 'or 't "A")))
  ;; xorexp:
  (should (boolexpp (list 'xor 't 'nil)))
  (should (boolexpp (list 'xor (list 'xor 't 't) 't)))
  (should-not (boolexpp (list 'xor)))
  (should-not (boolexpp (list 'xor 'nil)))
  (should-not (boolexpp (list 'xor 't 't 't)))
  (should-not (boolexpp (list 'xor 't "A")))
  ;; impexp:
  (should (boolexpp (list 'implies 't 'nil)))
  (should (boolexpp (list 'implies (list 'implies 't 't) 't)))
  (should-not (boolexpp (list 'implies)))
  (should-not (boolexpp (list 'implies 't)))
  (should-not (boolexpp (list 'implies 't 't 't)))
  (should-not (boolexpp (list 'implies 't "A")))
  ;; eqexp:
  (should (boolexpp (list 'equivalent 't 'nil)))
  (should (boolexpp (list 'equivalent (list 'equivalent 't 't) 't)))
  (should-not (boolexpp (list 'equivalent)))
  (should-not (boolexpp (list 'equivalent 't)))
  (should-not (boolexpp (list 'equivalent 't 't 't)))
  (should-not (boolexpp (list 'equivalent 't "A")))
  ;; Mixed:
  (should
   (boolexpp
	(list 'or
		  (list 'and
				(list 'xor 't 't)
				(list 'implies 't nil))
		  (list 'or
				(list 'equivalent 't 'nil)
				nil)))))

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

(ert-deftest boolvalp-test ()
  (should (boolvalp 't))
  (should (boolvalp 'nil))
  (should-not (boolvalp "t"))
  (should-not (boolvalp 1))
  (should-not (boolvalp 0))
  (should-not (boolvalp 'A))
  (should-not (boolvalp (list 'or 't 't)))
  (should-not (boolvalp (list 'and 't 't)))
  (should-not (boolvalp (list 'xor 't 't)))
  (should-not (boolvalp (list 'implies 't 't)))
  (should-not (boolvalp (list 'equivalent 't 't))))

(ert-deftest boolvarp-test ()
  (should (boolvarp 'A))
  (should (boolvarp 'B))
  (should (boolvarp 'Z))
  (should-not (boolvarp 'a))
  (should-not (boolvarp "A"))
  (should-not (boolvarp 't))
  (should-not (boolvarp 'nil))
  (should-not (boolvarp 1))
  (should-not (boolvarp 0))
  (should-not (boolvarp (list 'or 't 't)))
  (should-not (boolvarp (list 'and 't 't)))
  (should-not (boolvarp (list 'xor 't 't)))
  (should-not (boolvarp (list 'implies 't 't)))
  (should-not (boolvarp (list 'equivalent 't 't))))

(ert-deftest notexpp-test ()
  (should (notexpp (list 'not 't)))
  (should (notexpp (list 'not 'nil)))
  (should (notexpp (list 'not 'A)))
  (should (notexpp (list 'not 'Z)))
  (should (notexpp (list 'not (list 'and 't 't))))
  (should (notexpp (list 'not (list 'or 't 't))))
  (should (notexpp (list 'not (list 'xor 't 't))))
  (should (notexpp (list 'not (list 'implies 't 't))))
  (should (notexpp (list 'not (list 'equivalent 't 't))))
  (should-not (notexpp 'A))
  (should-not (notexpp 't))
  (should-not (notexpp (list 'not)))
  (should-not (notexpp (list 'not 1)))
  (should-not (notexpp (list 'not 't 't)))
  (should-not (notexpp (list 'and 't 't)))
  (should-not (notexpp (list 'or 't 't)))
  (should-not (notexpp (list 'xor 't 't)))
  (should-not (notexpp (list 'implies 't 't)))
  (should-not (notexpp (list 'equivalent 't 't))))

(ert-deftest andexpp-test ()
  (should (andexpp (list 'and 't 't)))
  (should (andexpp (list 'and (list 'or 't 't) 't)))
  (should-not (andexpp (list 'and)))
  (should-not (andexpp (list 'and 't)))
  (should-not (andexpp (list 'and 't 't 't)))
  (should-not (andexpp 't))
  (should-not (andexpp 'nil))
  (should-not (andexpp 'A))
  (should-not (andexpp 'Z))
  (should-not (andexpp (list 'not 't)))
  (should-not (andexpp (list 'or 't 't)))
  (should-not (andexpp (list 'xor 't 't)))
  (should-not (andexpp (list 'implies 't 't)))
  (should-not (andexpp (list 'equivalent 't 't)))
  (should-not (andexpp (list 'eq 't 't))))

(ert-deftest orexpp-test ()
  (should (orexpp (list 'or 't 't)))
  (should (orexpp (list 'or (list 'and 't 't) 't)))
  (should-not (orexpp (list 'or)))
  (should-not (orexpp (list 'or 't)))
  (should-not (orexpp (list 'or 't 't 't)))
  (should-not (orexpp 't))
  (should-not (orexpp 'nil))
  (should-not (orexpp 'A))
  (should-not (orexpp 'Z))
  (should-not (orexpp (list 'not 't)))
  (should-not (orexpp (list 'and 't 't)))
  (should-not (orexpp (list 'xor 't 't)))
  (should-not (orexpp (list 'implies 't 't)))
  (should-not (orexpp (list 'equivalent 't 't)))
  (should-not (orexpp (list 'eq 't 't))))

(ert-deftest xorexpp-test ()
  (should (xorexpp (list 'xor 't 't)))
  (should (xorexpp (list 'xor (list 'and 't 't) 't)))
  (should-not (xorexpp (list 'xor)))
  (should-not (xorexpp (list 'xor 't)))
  (should-not (xorexpp (list 'xor 't 't 't)))
  (should-not (xorexpp 'A))
  (should-not (xorexpp 't))
  (should-not (xorexpp (list 'and 't 't)))
  (should-not (xorexpp (list 'or 't 't)))
  (should-not (xorexpp (list 'implies 't 't)))
  (should-not (xorexpp (list 'equivalent 't 't)))
  (should-not (xorexpp (list 'eq 't 't))))

(ert-deftest impexpp-test ()
  (should (impexpp (list 'implies 't 't)))
  (should (impexpp (list 'implies (list 'or 't 't) 't)))
  (should-not (impexpp (list 'implies)))
  (should-not (impexpp (list 'implies t)))
  (should-not (impexpp (list 'implies 't 't 't)))
  (should-not (impexpp 't))
  (should-not (impexpp 'A))
  (should-not (impexpp (list 'and 't 't)))
  (should-not (impexpp (list 'or 't 't)))
  (should-not (impexpp (list 'xor 't 't)))
  (should-not (impexpp (list 'equivalent 't 't)))
  (should-not (impexpp (list 'eq 't 't))))

(ert-deftest eqexpp-test ()
  (should (eqexpp (list 'equivalent 't 't)))
  (should (eqexpp (list 'equivalent (list 'and 't 't) 't)))
  (should-not (eqexpp (list 'equivalent)))
  (should-not (eqexpp (list 'equivalent 't)))
  (should-not (eqexpp (list 'equivalent 't 't 't)))
  (should-not (eqexpp 't))
  (should-not (eqexpp 'A))
  (should-not (eqexpp (list 'not 't)))
  (should-not (eqexpp (list 'and 't 't)))
  (should-not (eqexpp (list 'or 't 't)))
  (should-not (eqexpp (list 'xor 't 't)))
  (should-not (eqexpp (list 'implies 't 't)))
  (should-not (eqexpp (list 'eq 't 't))))

;; Formula to expression tests:
(ert-deftest formula-to-boolexps-test ()
  (should-not (formula-to-boolexps ""))
  (should (equal (formula-to-boolexps "0")
		 (list 'nil)))
  (should (equal (formula-to-boolexps "1")
		 (list 't)))
  (should (equal (formula-to-boolexps "A")
		 (list 'A)))
  (should (equal (formula-to-boolexps "B")
		 (list 'B)))
  (should (equal (formula-to-boolexps "Z")
		 (list 'Z)))
  (should (equal (formula-to-boolexps "AA")
		 (list 'A 'A)))
  (should (equal (formula-to-boolexps "AZ")
		 (list 'Z 'A)))
  (should (equal (formula-to-boolexps "0!")
		 (list (list 'not 'nil))))
  (should (equal (formula-to-boolexps "1!")
		 (list (list 'not 't))))
  (should (equal (formula-to-boolexps "A!")
		 (list (list 'not 'A))))
  (should (equal (formula-to-boolexps "Z!")
		 (list (list 'not 'Z))))
  (should (equal (formula-to-boolexps "10&")
		 (list (list 'and 't 'nil))))
  (should (equal (formula-to-boolexps "10|")
		 (list (list 'or 't 'nil))))
  (should (equal (formula-to-boolexps "10^")
		 (list (list 'xor 't 'nil))))
  (should (equal (formula-to-boolexps "10>")
		 (list (list 'implies 't 'nil))))
  (should (equal (formula-to-boolexps "10=")
		 (list (list 'equivalent 't 'nil))))
  ;; Errors:
  (should-error (formula-to-boolexps "a") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "!") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "&") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "0&") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "|") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "0|") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "^") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "0^") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps ">") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "0>") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "=") :type 'invalid-formula-error)
  (should-error (formula-to-boolexps "0=") :type 'invalid-formula-error))

(ert-deftest formula-to-boolexp-test ()
  (should (equal (formula-to-boolexp "0") 'nil))
  (should (equal (formula-to-boolexp "1") 't))
  (should (equal (formula-to-boolexp "A") 'A))
  (should (equal (formula-to-boolexp "B") 'B))
  (should (equal (formula-to-boolexp "Z") 'Z))
  (should (equal (formula-to-boolexp "0!") (list 'not 'nil)))
  (should (equal (formula-to-boolexp "1!") (list 'not 't)))
  (should (equal (formula-to-boolexp "A!") (list 'not 'A)))
  (should (equal (formula-to-boolexp "Z!") (list 'not 'Z)))
  (should (equal (formula-to-boolexp "10&") (list 'and 't 'nil)))
  (should (equal (formula-to-boolexp "10|") (list 'or 't 'nil)))
  (should (equal (formula-to-boolexp "10^") (list 'xor 't 'nil)))
  (should (equal (formula-to-boolexp "10>") (list 'implies 't 'nil)))
  (should (equal (formula-to-boolexp "10=") (list 'equivalent 't 'nil)))
  ;; Errors:
  (should-error (formula-to-boolexp "") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "a") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "!") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "&") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "0&") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "|") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "0|") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "^") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "0^") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp ">") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "0>") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "=") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "0=") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "AA") :type 'invalid-formula-error)
  (should-error (formula-to-boolexp "AZ") :type 'invalid-formula-error))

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

;; Expression to string tests:
(ert-deftest boolexp-to-string-test ()
  (should (equal (boolexp-to-string 'nil) "0"))
  (should (equal (boolexp-to-string 't) "1"))
  (should (equal (boolexp-to-string 'A) "A"))
  (should (equal (boolexp-to-string 'Z) "Z"))
  (should (equal (boolexp-to-string (list 'not 't)) "1!"))
  (should (equal (boolexp-to-string (list 'not 'nil)) "0!"))
  (should (equal (boolexp-to-string (list 'not 'A)) "A!"))
  (should (equal (boolexp-to-string (list 'not 'Z)) "Z!"))
  (should (equal (boolexp-to-string (list 'not (list 'not 't))) "1!!"))
  (should (equal (boolexp-to-string (list 'not (list 'and 't 'nil))) "10&!"))
  (should (equal (boolexp-to-string (list 'not (list 'or 't 'nil))) "10|!"))
  (should (equal (boolexp-to-string (list 'not (list 'xor 't 'nil))) "10^!"))
  (should (equal (boolexp-to-string (list 'not (list 'implies 't 'nil))) "10>!"))
  (should (equal (boolexp-to-string (list 'not (list 'equivalent 't 'nil))) "10=!"))
  (should (equal (boolexp-to-string (list 'and 't 'nil)) "10&"))
  (should (equal (boolexp-to-string (list 'or 't 'nil)) "10|"))
  (should (equal (boolexp-to-string (list 'xor 't 'nil)) "10^"))
  (should (equal (boolexp-to-string (list 'implies 't 'nil)) "10>"))
  (should (equal (boolexp-to-string (list 'equivalent 't 'nil)) "10="))
  ;; Error cases:
  (should-error (boolexp-to-string 'a) :type 'invalid-boolexp-error))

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
  (should (NNFexpp (formula-to-boolexp (negation-normal-form "AB=!")))))

(provide 'negation-normal-form)

;;; negation-normal-form.el ends here
