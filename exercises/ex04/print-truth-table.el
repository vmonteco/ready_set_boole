#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; print-truth-table.el --- Print truth table for given logical expression.

;;; Commentary:
;; In order to print a truth table, we will organize computation around
;; a structure that will be:
;; (vars . exp)

;; Requirements:
(require 'ert)

;;; Code:
;; Defining error type to use:
(define-error 'invalid-formula-error "Invalid formula")

(defun bool-to-char (bool)
  "Return char representation of BOOL."
  (if bool ?1 ?0))

(defun make-cell (char)
  "Make cell string with CHAR in it."
  (format "| %c " char))

(defun make-line (exp lexical)
  "Render string for a line for given LEXICAL and EXP."
  (named-let make-line-rec ((bools (mapcar #'cdr lexical)))
	  (if (length> bools 0)
		  (concat (make-cell (bool-to-char (car bools)))
				  (make-line-rec (cdr bools)))
		(concat
		 (make-cell
		  (bool-to-char
		   (eval exp (if (length> lexical 0) lexical t))))
		 "|\n"))))

(defun make-lines (vars exp)
  "Render string for truth-table-lines using given VARS and EXP."
  (if (length> vars 0)
	  ;; If there are vars
	  (named-let make-lines-rec ((lexical (initial-lexical-from-vars vars)))
		(if (can-increment-lexical-p lexical)
			(concat (make-line exp lexical)
					(make-lines-rec (increment-lexical lexical)))
		  (make-line exp lexical)))
	;; If that's just one expression without any var (one line without
	;; increment):
	(make-line exp nil)))

(defun handle-binary-operator (exps char)
  "Apply binary operator defineed by CHAR to EXPS."
  (unless (length> exps 1)
	(signal 'invalid-formula-error
			(format "Not enough operands for binary operator %c" char)))
  (let ((first-operand (car (cdr exps)))
		(second-operand (car exps))
		(tail (cdr (cdr exps))))
	(append
	 (list
	  (pcase char
		(?& (list 'and first-operand second-operand))
		(?| (list 'or first-operand second-operand))
		(?^ (list 'xor first-operand second-operand))
		(?> (list 'not (list 'and first-operand (list 'not second-operand))))
		(?= (list 'not (list 'xor first-operand second-operand)))))
	 tail)))


(defun handle-unary-operator (exps char)
  "Apply unary operator defined by CHAR (will be ?!, negation) to EXPS."
  (unless (length> exps 0)
	(signal 'invalid-formula-error
			(format "Not enough operands for unary operator %c" char)))
  (let ((exps-head (car exps))
		(exps-tail (cdr exps)))
	(append (list (list 'not exps-head))
			exps-tail)))
  
(defun handle-fact (exps char)
  "Add symbol of name CHAR to EXPS."
  (append
   (list (intern (string char)))
   exps))

(defun handle-bool (exps char)
  "Convert CHAR (either ?0 or ?1) to a boolean and add it to EXPS."
  (append
   (list (if (eq char ?1) 't 'nil))
   exps))

(defun string-to-exps (string)
  "Build expressions as Lisp objects out of STRING."
  (named-let string-to-exps-rec ((string string) (exps nil))
	(if (length> string 0)
		(let* ((char (aref string 0))
			   (char-string (string char))
			   (string-rest (substring string 1))
			   (exps
				(if (string-match char-string "&|^>=")
					;; Binary operators:
					(handle-binary-operator exps char)
				  (if (string-match char-string "!")
					  ;; Unary operators:
					  (handle-unary-operator exps char)
					(if (and (>= char ?A) (<= char ?Z))
						;; Facts:
						(handle-fact exps char)
					  (if (string-match char-string "01")
						  ;; Bool:
						  (handle-bool exps char)
						;; Error:
						(signal 'invalid-formula-error
								(format "Invalid doken: %c" char))))))))
		  (string-to-exps-rec string-rest exps))
	  exps)))

(defun vars-from-exp (exp)
  "Extract binary variables from EXP as an ordered list of unique symbols."
  ;; If EXP is a list, apply vars-from-exp to each element.
  (if (listp exp)
	  ;; Loop on each on exp, successively retrieve and
	  ;; merge recursive application of vars-from-exp on
	  ;; each successive element.
	  (if exp
		  (named-let merge-res ((res-to-add (vars-from-exp (car exp)))
								(tail-res (vars-from-exp (cdr exp))))
			(if res-to-add
				(merge-res
 				 (cdr res-to-add)
				 (named-let add-sorted-unique ((elem (car res-to-add))
											   (list tail-res))
				   (if list
					   (let* ((name (symbol-name elem))
							  (head (car list))
							  (head-name (symbol-name head))
							  (tail (cdr list)))
						 (if (string-greaterp head-name name)
							 (append (list elem)
									 list)
						   (if (equal head-name name)
							   list
							 (append (list head)
									 (add-sorted-unique
									  elem
									  tail)))))
					 (list elem))))
			  tail-res)))
	;; If EXP is a fact symbol, return (list EXP).
	(if (symbolp exp)
		(let ((name (symbol-name exp)))
		  (if (and (length= name 1)
				   (let ((char (aref name 0)))
					 (and (>= char ?A)
						  (<= char ?Z))))
			  (list exp))))))

(defun initial-lexical-from-vars (vars)
  "Make a lexical out of VARS for eval call by binding every symbol to nil."
  (mapcar (lambda (x) (cons x nil)) vars))

(defun increment-lexical (lexical)
  "Increment LEXICAL (by boolean values of its components)."
  (let ((result
		 (named-let increment-lexical-rec ((lexical lexical))
		   (if (length> lexical 0)
			   (let* ((lexical-head (car lexical))
					  (lexical-tail (cdr lexical))
					  (cur-symbol (car lexical-head))
					  (cur-value (cdr lexical-head))
					  (prev (increment-lexical-rec lexical-tail))
					  (prev-lexical (car prev))
					  (carry-flag (cdr prev))
					  (next-carry-flag (and carry-flag cur-value))
					  (new-value (xor carry-flag cur-value))
					  (new-cons (cons cur-symbol new-value)))
				 (cons (append (list new-cons) prev-lexical)
					   next-carry-flag))
			 (cons () t)))))
	(car result)))

(defun can-increment-lexical-p (lexical)
  "Ensure there are still nil values in LEXICAL."
  (if (length> lexical 0)
	  (if (cdr (car lexical))
		  (can-increment-lexical-p (cdr lexical))
		t)
	nil))

(defun vars-to-header (vars)
  "Make header string out of VARS."
  (let ((lines (named-let vars-to-header-rec
				   ((vars vars))
				 (if (length> vars 0)
					 (let* ((vars-head (car vars))
							(vars-tail (cdr vars))
							(lines-rest (vars-to-header-rec vars-tail)))
					   (cons (concat (make-cell (aref (symbol-name vars-head) 0))
									 (car lines-rest))
							 (concat "|---" (cdr lines-rest))))
				   (cons "| = |\n" "|---|\n")))))
	(concat (car lines) (cdr lines))))
					   
	  
(defun make-truth-table (string)
  "Make truth table string for formula STRING."
  (let* ((exps (string-to-exps string))
		 (length (length exps)))
	(unless (length= exps 1)
	  (signal 'invalid-formula-error
			  (format
			   "Formula %s evaluated to %d logical expressions (expected 1)"
			   string
			   length)))
	(let* ((exp (car exps))
		  (vars (vars-from-exp exp)))
	  (concat (vars-to-header vars)
			  (make-lines vars exp)))))

(defun print-truth-table (string)
  "Display truth table for formula STRING."
  (message (make-truth-table string)))

;; Tests:
(ert-deftest handle-binary-operator-test ()
  (should (equal (handle-binary-operator (list 'B 'A) ?&)
				 (list '(and A B))))
  (should (equal (handle-binary-operator (list 'B 'A) ?|)
				 (list '(or A B))))
  (should (equal (handle-binary-operator (list 'B 'A) ?^)
				 (list '(xor A B))))
  (should (equal (handle-binary-operator (list 'B 'A) ?>)
				 (list '(not (and A (not B))))))
  (should (equal (handle-binary-operator (list 'B 'A) ?=)
				 (list '(not (xor A B)))))
  (should (equal (handle-binary-operator (list 'B 'A 'C) ?&)
				 (list '(and A B) 'C)))
  (should (equal (handle-binary-operator (list 'B 'A 'C) ?|)
				 (list '(or A B) 'C)))
  (should (equal (handle-binary-operator (list 'B 'A 'C) ?^)
				 (list '(xor A B) 'C)))
  (should (equal (handle-binary-operator (list 'B 'A 'C) ?>)
				 (list '(not (and A (not B))) 'C)))
  (should (equal (handle-binary-operator (list 'B 'A 'C) ?=)
				 (list '(not (xor A B)) 'C)))
  (should-error (handle-binary-operator (list 'A) ?&)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator (list 'A) ?|)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator (list 'A) ?^)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator (list 'A) ?>)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator (list 'A) ?=)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator () ?&)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator () ?|)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator () ?^)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator () ?>)
				:type 'invalid-formula-error)
  (should-error (handle-binary-operator () ?=)
				:type 'invalid-formula-error))

(ert-deftest handle-unary-operator-test ()
  (should (equal (handle-unary-operator (list 'A) ?!)
				 (list '(not A))))
  (should-error (handle-unary-operator nil ?!) :type 'invalid-formula-error))

(ert-deftest handle-fact-test ()
  (should (equal (handle-fact nil ?A)
				 (list 'A)))
  (should (equal (handle-fact (list 'A) ?B)
				 (list 'B 'A)))
  (should (equal (handle-fact nil ?B)
				 (list 'B)))
  (should (equal (handle-fact nil ?Z)
				 (list 'Z))))
  
(ert-deftest handle-bool-test ()
  (should (equal (handle-bool nil ?0)
				 (list 'nil)))
  (should (equal (handle-bool (list 'A) ?0)
				 (list 'nil 'A)))
  (should (equal (handle-bool nil ?1)
				 (list 't)))
  (should (equal (handle-bool (list 'A) ?1)
				 (list 't 'A))))

(ert-deftest string-to-exps-test ()
  (should (equal (string-to-exps "0") (list 'nil)))
  (should (equal (string-to-exps "1") (list 't)))
  (should (equal (string-to-exps "A") (list 'A)))
  (should (equal (string-to-exps "A!") (list '(not A))))
  (should (equal (string-to-exps "AA&") (list '(and A A))))
  (should (equal (string-to-exps "AB&") (list '(and A B))))
  (should (equal (string-to-exps "AA|") (list '(or A A))))
  (should (equal (string-to-exps "AB|") (list '(or A B))))
  (should (equal (string-to-exps "AA^") (list '(xor A A))))
  (should (equal (string-to-exps "AB^") (list '(xor A B))))
  (should (equal (string-to-exps "AA>") (list '(not (and A (not A))))))
  (should (equal (string-to-exps "AB>") (list '(not (and A (not B))))))
  (should (equal (string-to-exps "AA=") (list '(not (xor A A)))))
  (should (equal (string-to-exps "AB=") (list '(not (xor A B)))))
  (should (equal (string-to-exps "A!B&CD|>")
				 (list '(not (and (and (not A) B) (not (or C D)))))))
  (should (equal (string-to-exps "") ()))
  (should (equal (string-to-exps "AA") (list 'A 'A)))
  (should (equal (string-to-exps "AB") (list 'B 'A)))
  (should-error (string-to-exps ".") :type 'invalid-formula-error)
  (should-error (string-to-exps "!") :type 'invalid-formula-error)
  (should-error (string-to-exps "&") :type 'invalid-formula-error)
  (should-error (string-to-exps "A&") :type 'invalid-formula-error)
  (should-error (string-to-exps "|") :type 'invalid-formula-error)
  (should-error (string-to-exps "A|") :type 'invalid-formula-error)
  (should-error (string-to-exps "^") :type 'invalid-formula-error)
  (should-error (string-to-exps "A^") :type 'invalid-formula-error)
  (should-error (string-to-exps ">") :type 'invalid-formula-error)
  (should-error (string-to-exps "A>") :type 'invalid-formula-error)
  (should-error (string-to-exps "=") :type 'invalid-formula-error)
  (should-error (string-to-exps "A=") :type 'invalid-formula-error))

(ert-deftest vars-from-exp-test ()
  (should (equal (vars-from-exp 'nil) ()))
  (should (equal (vars-from-exp 't) ()))
  (should (equal (vars-from-exp 'A) (list 'A)))
  (should (equal (vars-from-exp '(not A)) (list 'A)))
  (should (equal (vars-from-exp '(and A A)) (list 'A)))
  (should (equal (vars-from-exp '(and A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(and B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(or A A)) (list 'A)))
  (should (equal (vars-from-exp '(or A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(or B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(xor A A)) (list 'A)))
  (should (equal (vars-from-exp '(xor A B)) (list 'A 'B)))
  (should (equal (vars-from-exp '(xor B A)) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and A (not A)))) (list 'A)))
  (should (equal (vars-from-exp '(not (and A (not B)))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and B (not A)))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (xor A A))) (list 'A)))
  (should (equal (vars-from-exp '(not (xor A B))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (xor B A))) (list 'A 'B)))
  (should (equal (vars-from-exp '(not (and (and (not A) B) (not (or C D)))))
				 (list 'A 'B 'C 'D))))

(ert-deftest initial-lexical-from-vars-test ()
  (should (equal (initial-lexical-from-vars ()) ()))
  (should (equal (initial-lexical-from-vars (list 'A)) (list (cons 'A nil))))
  (should (equal (initial-lexical-from-vars (list 'A 'B))
				 (list (cons 'A nil) (cons 'B nil))))
  (should (equal (initial-lexical-from-vars (list 'A 'B 'C 'D))
				 (list (cons 'A nil)
					   (cons 'B nil)
					   (cons 'C nil)
					   (cons 'D nil)))))

(ert-deftest increment-lexical-test ()
  (should (equal (increment-lexical ())
				 ()))
  (should (equal (increment-lexical (list (cons 'A nil)))
				 (list (cons 'A t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B nil)))
				 (list (cons 'A nil)
					   (cons 'B t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B t)))
				 (list (cons 'A t)
					   (cons 'B nil))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B nil)))
				 (list (cons 'A t)
					   (cons 'B t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B nil)
										  (cons 'C nil)
										  (cons 'D nil)))
				 (list (cons 'A nil)
					   (cons 'B nil)
					   (cons 'C nil)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B nil)
										  (cons 'C nil)
										  (cons 'D t)))
				 (list (cons 'A nil)
					   (cons 'B nil)
					   (cons 'C t)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B nil)
										  (cons 'C t)
										  (cons 'D nil)))
				 (list (cons 'A nil)
					   (cons 'B nil)
					   (cons 'C t)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B nil)
										  (cons 'C t)
										  (cons 'D t)))
				 (list (cons 'A nil)
					   (cons 'B t)
					   (cons 'C nil)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B t)
										  (cons 'C nil)
										  (cons 'D nil)))
				 (list (cons 'A nil)
					   (cons 'B t)
					   (cons 'C nil)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B t)
										  (cons 'C nil)
										  (cons 'D t)))
				 (list (cons 'A nil)
					   (cons 'B t)
					   (cons 'C t)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B t)
										  (cons 'C t)
										  (cons 'D nil)))
				 (list (cons 'A nil)
					   (cons 'B t)
					   (cons 'C t)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A nil)
										  (cons 'B t)
										  (cons 'C t)
										  (cons 'D t)))
				 (list (cons 'A t)
					   (cons 'B nil)
					   (cons 'C nil)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B nil)
										  (cons 'C nil)
										  (cons 'D nil)))
				 (list (cons 'A t)
					   (cons 'B nil)
					   (cons 'C nil)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B nil)
										  (cons 'C nil)
										  (cons 'D t)))
				 (list (cons 'A t)
					   (cons 'B nil)
					   (cons 'C t)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B nil)
										  (cons 'C t)
										  (cons 'D nil)))
				 (list (cons 'A t)
					   (cons 'B nil)
					   (cons 'C t)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B nil)
										  (cons 'C t)
										  (cons 'D t)))
				 (list (cons 'A t)
					   (cons 'B t)
					   (cons 'C nil)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B t)
										  (cons 'C nil)
										  (cons 'D nil)))
				 (list (cons 'A t)
					   (cons 'B t)
					   (cons 'C nil)
					   (cons 'D t))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B t)
										  (cons 'C nil)
										  (cons 'D t)))
				 (list (cons 'A t)
					   (cons 'B t)
					   (cons 'C t)
					   (cons 'D nil))))
  (should (equal (increment-lexical (list (cons 'A t)
										  (cons 'B t)
										  (cons 'C t)
										  (cons 'D nil)))
				 (list (cons 'A t)
					   (cons 'B t)
					   (cons 'C t)
					   (cons 'D t)))))

(ert-deftest can-increment-lexical-p-test ()
  (should (can-increment-lexical-p (list (cons 'A nil))))
  (should-not (can-increment-lexical-p (list (cons 'A t))))
  (should (can-increment-lexical-p (list (cons 'A nil) (cons 'B nil))))
  (should (can-increment-lexical-p (list (cons 'A nil) (cons 'B t))))
  (should (can-increment-lexical-p (list (cons 'A t) (cons 'B nil))))
  (should-not (can-increment-lexical-p (list (cons 'A t) (cons 'B t)))))

(ert-deftest vars-to-header-test ()
  (should (equal (vars-to-header ())
				 (concat "| = |\n"
						 "|---|\n")))
  (should (equal (vars-to-header (list 'A))
				 (concat "| A | = |\n"
						 "|---|---|\n")))
  (should (equal (vars-to-header (list 'B))
				 (concat "| B | = |\n"
						 "|---|---|\n")))
  (should (equal (vars-to-header (list 'A 'C))
				 (concat "| A | C | = |\n"
						 "|---|---|---|\n")))
  (should (equal (vars-to-header (list 'A 'B 'C 'D))
				 (concat "| A | B | C | D | = |\n"
						 "|---|---|---|---|---|\n"))))

(ert-deftest bool-to-char ()
  (should (equal (bool-to-char nil) ?0))
  (should (equal (bool-to-char t) ?1)))

(ert-deftest make-cell-test ()
  (should (equal (make-cell ?0) "| 0 "))
  (should (equal (make-cell ?A) "| A ")))

(ert-deftest make-line-test ()
  (should (equal (make-line ''nil nil) "| 0 |\n"))
  (should (equal (make-line 't nil) "| 1 |\n"))
  (should (equal (make-line '(or t nil) nil) "| 1 |\n"))
  (should (equal (make-line '(or A B)
							(list (cons 'A nil)
								  (cons 'B t)))
				 "| 0 | 1 | 1 |\n")))

(ert-deftest make-lines-test ()
  (should (equal (make-lines nil 'nil) "| 0 |\n"))
  (should (equal (make-lines nil 't) "| 1 |\n"))
  (should (equal (make-lines nil '(or t nil)) "| 1 |\n"))
  (should (equal (make-lines (list 'A 'B) '(or A B))
				 (concat "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 1 |\n"))))

(ert-deftest make-truth-table-test ()
  ;; Applying on simple expression without variables:
  (should (equal (make-truth-table "0")
				 (concat "| = |\n"
						 "|---|\n"
						 "| 0 |\n")))
  (should (equal (make-truth-table "1")
				 (concat "| = |\n"
						 "|---|\n"
						 "| 1 |\n")))
  ;; Applying on simple expression only made of one variable:
  (should (equal (make-truth-table "A")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 0 |\n"
						 "| 1 | 1 |\n")))
  ;; Applying on negation:
  (should (equal (make-truth-table "A!")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 0 |\n")))
  ;; AND:
  (should (equal (make-truth-table "AB&")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 0 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; OR:
  (should (equal (make-truth-table "AB|")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; XOR:
  (should (equal (make-truth-table "AB^")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 0 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 1 |\n"
						 "| 1 | 1 | 0 |\n")))
  ;; Implication:
  (should (equal (make-truth-table "AA>")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 1 |\n")))
  (should (equal (make-truth-table "AB>")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 1 |\n"
						 "| 0 | 1 | 1 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; Equivalence
  (should (equal (make-truth-table "AA=")
				 (concat "| A | = |\n"
						 "|---|---|\n"
						 "| 0 | 1 |\n"
						 "| 1 | 1 |\n")))
  (should (equal (make-truth-table "AB=")
				 (concat "| A | B | = |\n"
						 "|---|---|---|\n"
						 "| 0 | 0 | 1 |\n"
						 "| 0 | 1 | 0 |\n"
						 "| 1 | 0 | 0 |\n"
						 "| 1 | 1 | 1 |\n")))
  ;; Error cases:
  (should-error (make-truth-table "") :type 'invalid-formula-error)
  (should-error (make-truth-table "AA") :type 'invalid-formula-error))

(provide 'print-truth-table)

;;; print-truth-table.el ends here
