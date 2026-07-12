#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; string-to-exps.el --- Convert a formula to an ELisp expression.

;; Requirements:
(require 'ert)

;;; Code:
;; Defining error type to use:
(define-error 'invalid-formula-error "Invalid formula")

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

(provide 'string-to-exps)

;;; string-to-exps.el ends here
