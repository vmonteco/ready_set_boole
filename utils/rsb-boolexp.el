#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-boolexp.el --- Tool functions for handling boolean expressions.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'rsb-tools)
(require 'ert)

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
;;   A list of three elements, the first element being the 'rsb-implies symbol
;;   and the two remaining elements being boolean expressions.  An impexp
;;   depicts a logical implication between two boolean expression operands.
;; - An "eqexp":
;;   A list of three elements, the first element being the 'rsb-equivalent
;;   symbol and the two remaining elements being boolean expressions.
;;   An eqexp depicts a logical equivalence between the two booleap expression
;;   operands.
;; This library also provides rsb-boolexp representation tool functions which are
;; rsb-formula-to-boolexp and rsb-boolexp-to-formula.

;;; Code:
;; Errors:
(define-error 'rsb-invalid-formula-error "Invalid formula")
(define-error 'rsb-invalid-boolexp-error "Invalid boolexp")

;; Logical functions:
(defun rsb-implies (bool1 bool2)
  "Return nil if BOOL1 is non-nil and BOOL2 is nil, t otherwise."
  (if (and bool1 (not bool2)) nil t))

(defun rsb-equivalent (bool1 bool2)
  "Return t if BOOL1 and BOOL2 are logically equivalent, nil otherwise."
  ;; Two different non-nil values are logically rsb-equivalent."
  (eq (not bool1) (not bool2)))

;; Predicates:
(defun rsb-boolexpp (form)
  "Return non-nil if FORM is a valid boolean expression, nil otherwise."
  (or (rsb-boolvalp form)
      (rsb-boolvarp form)
      (rsb-notexpp form)
      (rsb-andexpp form)
      (rsb-orexpp form)
      (rsb-xorexpp form)
      (rsb-impexpp form)
      (rsb-eqexpp form)))

(defun rsb-boolvalp (form)
  "Return non-nil if FORM is a literal t or nil, nil otherwise."
  (and (symbolp form)
       (let ((name (symbol-name form)))
		 (or (equal name "t")
			 (equal name "nil")))))

(defun rsb-boolvarp (form)
  "Return non-nil if FORM is a boolean variable, nil otherwise."
  (and (symbolp form)
       (let ((name (symbol-name form)))
		 (and (length= name 1)
			  (let ((char (aref name 0)))
				(and (<= char ?Z)
					 (>= char ?A)))))))

(defun rsb-notexpp (form)
  "Return non-nil if FORM is a NOT expression, nil otherwise."
  (and (listp form)
       (length= form 2)
       (let ((f (car form))
			 (a (car (cdr form))))
		 (and (symbolp f)
			  (equal (symbol-name f) "not")
			  (rsb-boolexpp a)))))

(defun rsb-andexpp (form)
  "Return non-nil if FORM is an AND expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
			 (a1 (car (cdr form)))
			 (a2 (car (cdr (cdr form)))))
		 (and (symbolp f)
			  (equal (symbol-name f) "and")
			  (rsb-boolexpp a1)
			  (rsb-boolexpp a2)))))

(defun rsb-orexpp (form)
  "Return non-nil if FORM is an OR expresssion, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
			 (a1 (car (cdr form)))
			 (a2 (car (cdr (cdr form)))))
		 (and (symbolp f)
			  (equal (symbol-name f) "or")
			  (rsb-boolexpp a1)
			  (rsb-boolexpp a2)))))

(defun rsb-xorexpp (form)
  "Return non-nil if FORM is a XOR expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
			 (a1 (car (cdr form)))
			 (a2 (car (cdr (cdr form)))))
		 (and (symbolp f)
			  (equal (symbol-name f) "xor")
			  (rsb-boolexpp a1)
			  (rsb-boolexpp a2)))))

(defun rsb-impexpp (form)
  "Return non-nil if FORM is an implication expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
			 (a1 (car (cdr form)))
			 (a2 (car (cdr (cdr form)))))
		 (and (symbolp f)
			  (equal (symbol-name f) "rsb-implies")
			  (rsb-boolexpp a1)
			  (rsb-boolexpp a2)))))

(defun rsb-eqexpp (form)
  "Return non-nil if FORM is an equivalence expression, nil otherwise."
  (and (listp form)
       (length= form 3)
       (let ((f (car form))
			 (a1 (car (cdr form)))
			 (a2 (car (cdr (cdr form)))))
		 (and (symbolp f)
			  (equal (symbol-name f) "rsb-equivalent")
			  (rsb-boolexpp a1)
			  (rsb-boolexpp a2)))))

;; String to expression and expression to string:
(defun rsb-formula-to-boolexps (formula)
  "Convert FORMULA to list of rsb-boolexp expressions."
  (named-let rec ((formula formula)
				  (exps nil))
    (if (length> formula 0)
		(let* ((formula-head-char (aref formula 0))
			   (formula-head (substring formula 0 1))
			   (formula-tail (substring formula 1))
			   (exps
				(if (string-match formula-head "&|^>=")
					;; Binary operators
					(progn
					  (unless (length> exps 1)
						(signal 'rsb-invalid-formula-error
								(format (concat "Not enough operands "
												"retrieved for binary "
												"operator token %c")
										formula-head-char)))
					  (let ((symbol (pcase formula-head-char
									  (?& 'and)
									  (?| 'or)
									  (?^ 'xor)
									  (?> 'rsb-implies)
									  (?= 'rsb-equivalent)))
							(op1 (car (cdr exps)))
							(op2 (car exps)))
						(append (list (list symbol op1 op2))
								(cdr (cdr exps)))))
				  (if (string-match formula-head "!")
					  ;; Unary operators
					  (progn
						(unless (length> exps 0)
						  (signal 'rsb-invalid-formula-error
								  (format (concat "Not enough operands "
												  "retrieved for unary "
												  "operator token %c")
										  formula-head-char)))
						(append (list (list  'not (car exps)))
								(cdr exps )))
					;; If it's not an operator it should be a boolval or a
					;; boolvar.
					(if (and (>= formula-head-char ?A)
							 (<= formula-head-char ?Z))
						;; Boolvar case.
						(append (list (intern formula-head)) exps)
					  (if (string-match formula-head "01")
						  ;; Boolval case.
						  (append (list (eq formula-head-char ?1)) exps)
						;; In other cases, it's an invalid token.
						(signal 'rsb-invalid-formula-error
								(format "Invalid token: %c"
										formula-head-char))))))))
		  (rec formula-tail exps))
      exps)))

(defun rsb-formula-to-boolexp (formula)
  "Convert FORMULA to a rsb-boolexp."
  (let* ((exps (rsb-formula-to-boolexps formula))
		 (length (length exps)))
    (unless (= length 1)
      (signal 'rsb-invalid-formula-error
			  (format "Formula %s resolved to %d rsb-boolexps (expected 1)"
					  formula
					  length)))
    (car exps)))

(defun rsb-boolexp-to-formula (rsb-boolexp)
  "Convert RSB-BOOLEXP to its string representation."
  (if (rsb-boolvalp rsb-boolexp)
      (if rsb-boolexp "1" "0")
    (if (rsb-boolvarp rsb-boolexp)
		(symbol-name rsb-boolexp)
      (progn
		(unless
			(listp rsb-boolexp)
		  (signal 'rsb-invalid-boolexp-error
				  (format "%s is neither a boolval, a boolvar or a list"
						  rsb-boolexp)))
		(unless
			(length> rsb-boolexp 1)
		  (signal 'rsb-invalid-boolexp-error
				  (format (concat "%s is a list but can't be a rsb-boolexp "
								  "(not enough arguments)")
						  rsb-boolexp)))
		(if (and (eq (car rsb-boolexp) 'not)
				 (length= rsb-boolexp 2))
			(concat (rsb-boolexp-to-formula (car (cdr rsb-boolexp))) "!")
		  (progn
			(unless (length= rsb-boolexp 3)
			  (signal 'rsb-invalid-boolexp-error
					  (format (concat "%s is a list but isn't a notexp and "
									  "can't be a binary expression (hasn't a "
									  "length of 3)")
							  rsb-boolexp)))
			(let ((operator-string
				   (pcase (car rsb-boolexp)
					 ('and "&")
					 ('or "|")
					 ('xor "^")
					 ('rsb-implies ">")
					 ('rsb-equivalent "=")
					 (_ (signal 'rsb-invalid-boolexp-error
								(format (concat "%s isn't a known binary "
												"operator"))))))
				  (op1 (rsb-boolexp-to-formula (car (cdr rsb-boolexp))))
				  (op2 (rsb-boolexp-to-formula (car (cdr (cdr rsb-boolexp))))))
			  (concat op1 op2 operator-string))))))))

;;; Tests:
;; Logical functions tests:
(ert-deftest rsb-implies-test ()
  (should (rsb-implies nil nil))
  (should (rsb-implies nil t))
  (should-not (rsb-implies t nil))
  (should (rsb-implies t t)))

(ert-deftest rsb-equivalent-test ()
  (should (rsb-equivalent nil nil))
  (should-not (rsb-equivalent nil t))
  (should-not (rsb-equivalent t nil))
  (should (rsb-equivalent t t)))

;; Predicates tests:
(ert-deftest rsb-boolexpp-test ()
  (let ((cases '((t t)
				 ("t" nil)
				 (nil t)
				 ("nil" nil)
				 (A t)
				 ("A" nil)
				 (AB nil)
				 (1 nil)
				 (B t)
				 (Z t)
				 ((not t) t)
				 ((not nil) t)
				 ((not (not t)) t)
				 ((not A) t)
				 ((not AB) nil)
				 ((not "A") nil)
				 ((not) nil)
				 ((not A A) nil)
				 (not nil)
				 ((and nil nil) t)
				 ((and (and A B) t) t)
				 ((and) nil)
				 ((and nil) nil)
				 ((and nil t t) nil)
				 ((and nil "A") nil)
				 ((or t t) t)
				 ((or (or t t) t) t)
				 ((or) nil)
				 ((or nil) nil)
				 ((or nil nil nil) nil)
				 ((or t "A") nil)
				 ((xor t nil) t)
				 ((xor (xor t t) t) t)
				 ((xor) nil)
				 ((xor nil) nil)
				 ((xor t t t) nil)
				 ((xor t "A") nil)
				 ((rsb-implies t nil) t)
				 ((rsb-implies (rsb-implies t t) t) t)
				 ((rsb-implies) nil)
				 ((rsb-implies t) nil)
				 ((rsb-implis t t t) nil)
				 ((rsb-implies t "A") nil)
				 ((rsb-equivalent t nil) t)
				 ((rsb-equivalent (rsb-equivalent t t) t) t)
				 ((rsb-equivalent) nil)
				 ((rsb-equivalent t) nil)
				 ((rsb-equivalent t t t) nil)
				 ((rsb-equivalent t "A") nil)
				 ((or (and (xor t t) (rsb-implies t nil))
					  (or (rsb-equivalent t nil) nil))
				  t))))
	(dolist (case cases)
	  (let ((expression (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-boolexpp expression) expected))))))

(ert-deftest rsb-boolvalp ()
  (let ((cases '((t t)
				 (nil t)
				 (0 nil)
				 (1 nil)
				 (A nil)
				 (a nil)
				 ("t" nil)
				 ("nil" nil)
				 ("A" nil)
				 (1 nil)
				 (0 nil)
				 ((or t t) nil)
				 ((and t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-boolvalp boolexp) expected))))))

(ert-deftest rsb-boolvarp ()
  (let ((cases '((A t)
				 (B t)
				 (Z t)
				 (a nil)
				 ("A" nil)
				 (t nil)
				 (nil nil)
				 (1 nil)
				 (0 nil)
				 ((or t t) nil)
				 ((and t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-boolvarp boolexp) expected))))))

(ert-deftest rsb-notexpp ()
  (let ((cases '(((not t) t)
				 ((not nil) t)
				 ((not A) t)
				 ((not Z) t)
				 ((not (and t t)) t)
				 ((not (or t t)) t)
				 ((not (xor t t)) t)
				 ((not (rsb-implies t t)) t)
				 ((not (rsb-equivalent t t)) t)
				 (A nil)
				 (t nil)
				 ((not) nil)
				 ((not t t) nil)
				 ((not 1) nil)
				 ((and t t) nil)
				 ((or t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-notexpp boolexp) expected))))))

(ert-deftest rsb-andexpp ()
  (let ((cases '(((and t t) t)
				 ((and (or t t) t) t)
				 ((and) nil)
				 ((and t) nil)
				 ((and t t t) nil)
				 (t nil)
				 (A nil)
				 ((or t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-andexpp boolexp) expected))))))

(ert-deftest rsb-orexpp ()
  (let ((cases '(((or t t) t)
				 ((or (and t t) t) t)
				 ((or) nil)
				 ((or t) nil)
				 ((or t t t) nil)
				 (t nil)
				 (A nil)
				 ((and t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-orexpp boolexp) expected))))))

(ert-deftest rsb-xorexpp ()
  (let ((cases '(((xor t t) t)
				 ((xor (and t t) t) t)
				 ((xor) nil)
				 ((xor t) nil)
				 ((xor t t t) nil)
				 (t nil)
				 (A nil)
				 ((and t t) nil)
				 ((or t t) nil)
				 ((rsb-implies t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-xorexpp boolexp) expected))))))

(ert-deftest rsb-impexpp ()
  (let ((cases '(((rsb-implies t t) t)
				 ((rsb-implies (or t t) t) t)
				 ((rsb-implies) nil)
				 ((rsb-implies t) nil)
				 ((rsb-implies t t t) nil)
				 (t nil)
				 (A nil)
				 ((and t t) nil)
				 ((or t t) nil)
				 ((xor t t) nil)
				 ((rsb-equivalent t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-impexpp boolexp) expected))))))

(ert-deftest rsb-eqexpp ()
  (let ((cases '(((rsb-equivalent t t) t)
				 ((rsb-equivalent (and t t) T) t)
				 ((rsb-equivalent) nil)
				 ((rsb-equivalent t) nil)
				 ((rsb-equivalent t t t) nil)
				 (t nil)
				 (A nil)
				 ((not t) nil)
				 ((and t t) nil)
				 ((or t t) nil)
				 ((xor t t) nil)
				 ((rsb-implies t t) nil)
				 ((eq t t) nil))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-eqexpp boolexp)
							  expected))))))

;; String to expression and expression to string:
(ert-deftest rsb-formula-to-boolexps ()
  (let ((cases '(("" ())
				 ("0" (nil))
				 ("1" (t))
				 ("A" (A))
				 ("B" (B))
				 ("Z" (Z))
				 ("AA" (A A))
				 ("AZ" (Z A))
				 ("0!" ((not nil)))
				 ("1!" ((not t)))
				 ("A!" ((not A)))
				 ("Z!" ((not Z)))
				 ("10&" ((and t nil)))
				 ("10|" ((or t nil)))
				 ("10^" ((xor t nil)))
				 ("10>" ((rsb-implies t nil)))
				 ("10=" ((rsb-equivalent t nil)))
				 ("AB|!" ((not (or A B)))))))
	(dolist (case cases)
	  (let ((formula (car case))
			(boolexps (cadr case)))
		(should (equal (rsb-formula-to-boolexps formula)
					   boolexps)))))
  (let ((invalid-formulas '("a"
							"!"
							"&"
							"0&"
							"|"
							"0|"
							"^"
							"0^"
							">"
							"0>"
							"="
							"0=")))
	(dolist (invalid-formula invalid-formulas)
	  (should-error (rsb-formula-to-boolexps invalid-formula)
					:type 'rsb-invalid-formula-error))))

(ert-deftest rsb-formula-to-boolexp ()
  (let ((cases '(("0" nil)
				 ("1" t)
				 ("A" A)
				 ("B" B)
				 ("Z" Z)
				 ("0!" (not nil))
				 ("1!" (not t))
				 ("A!" (not A))
				 ("Z!" (not Z))
				 ("10&" (and t nil))
				 ("10|" (or t nil))
				 ("10^" (xor t nil))
				 ("10>" (rsb-implies t nil))
				 ("10=" (rsb-equivalent t nil)))))
	(dolist (case cases)
	  (let ((formula (car case))
			(expected (cadr case)))
		(should (equal (rsb-formula-to-boolexp formula)
					   expected)))))
  (let ((error-cases '(""
					   "a"
					   "!"
					   "&"
					   "0&"
					   "|"
					   "0|"
					   "^"
					   "0^"
					   ">"
					   "0>"
					   "="
					   "0="
					   "AA"
					   "AZ")))
	(dolist (error-case error-cases)
	  (should-error (rsb-formula-to-boolexp error-case)
					:type 'rsb-invalid-formula-error))))

;; Expression to string tests:
(ert-deftest rsb-boolexp-to-formula ()
  (let ((cases '((nil "0")
				 (t "1")
				 (A "A")
				 (Z "Z")
				 ((not t) "1!")
				 ((not nil) "0!")
				 ((not A) "A!")
				 ((not Z) "Z!")
				 ((not (not t)) "1!!")
				 ((not (and t nil)) "10&!")
				 ((not (or t nil)) "10|!")
				 ((not (xor t nil)) "10^!")
				 ((not (rsb-implies t nil)) "10>!")
				 ((not (rsb-equivalent t nil)) "10=!")
				 ((and t nil) "10&")
				 ((or t nil) "10|")
				 ((xor t nil) "10^")
				 ((rsb-implies t nil) "10>")
				 ((rsb-equivalent t nil) "10="))))
	(dolist (case cases)
	  (let ((boolexp (car case))
			(expected (cadr case)))
		(should (equal (rsb-boolexp-to-formula boolexp)
					   expected)))))
  ;; Error cases:
  (should-error (rsb-boolexp-to-formula 'a) :type 'rsb-invalid-boolexp-error))

(provide 'rsb-boolexp)
;;; rsb-boolexp.el ends here
