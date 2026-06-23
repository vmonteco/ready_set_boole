#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; eval-formula.el --- Logical propositions evaluation function.

;;; Commentary:
;; NB:
;; - In implication, "xy>" means "x implies y" (the first operand is the left
;;   one).

;; Requirements:
(require 'ert)

;;; Code:
(define-error 'invalid-formula-error "Provided formula wasn't correct")

(defun handle-token (char bool-vector)
  "Apply the CHAR effect on BOOL-VECTOR and return it."
  ;; binary operator case.
  (if (string-match (string char) "&|^>=")
	  (progn
		(unless (length> bool-vector 1)
		  (signal 'invalid-formula-error
				  (format "Not enough operands for operator %s"
						  (string char))))
		(let* ((first-bool (aref bool-vector 1))
			   (second-bool (aref bool-vector 0))
			   (bool-vector-tail (seq-subseq bool-vector 2))
			   (new-bool (pcase char
						   (?& (and first-bool second-bool))
						   (?| (or first-bool second-bool))
						   (?^ (xor first-bool second-bool))
						   (?> (not (and first-bool (not second-bool))))
						   (?= (eq first-bool second-bool)))))
		  (vconcat (vector new-bool) bool-vector-tail)))
	;; Unary operator
	(if (= char ?!)
		(progn (unless (length> bool-vector 0)
				 (signal 'invalid-formula-error
						 (format "Not enough operands for operator %s"
								 (string char))))
			   (let ((new-bool (not (aref bool-vector 0)))
					 (bool-vector-tail (seq-subseq bool-vector 1)))
				 (vconcat (vector new-bool) bool-vector-tail)))
	  ;; Either t or nil (or error)
	  (vconcat
	   (vector
		(pcase char
		  (?0 nil)
		  (?1 t)
		  (_ (signal 'invalid-formula-error
					 (format "Unknown token %s" (string char))))))
	   bool-vector))))

;; eval-formula function:
(defun eval-formula (string)
  "Evaluate RPN-formatted boolean proposition expression STRING."
  ;; BOOL-VECTOR will hold the successive evaluated boolean values.
  ;; At the end of the evaluation, if the formula is valid, a single
  ;; boolean should be remaining (it will be the result of
  ;; eval-formula.
  ;; STRING will hold the remaining characters from the formula
  ;; to evaluate.
  (named-let eval-formula-rec ((bool-vector (vector))
							   (string string))
	;; End condition is when STRING has been fully evaluated.
	(if (length> string 0)
		;; If there still are characters to evaluate.
		(let* ((string-head (aref string 0)) ; STRING-HEAD holds the 1st char.
			   (string-tail (substring string 1)) ; STRING-tail holds the rest.
			   ;; NEXT-BOOL-VECTOR holds the evaluated bools
			   ;; that will be passed on.
			   (next-bool-vector (handle-token string-head bool-vector)))
		  (eval-formula-rec next-bool-vector string-tail))
	  (progn
		(unless (length= bool-vector 1)
		  (signal
		   'invalid-formula-error
		   (format "Expected 1 result boolean at the end of evaluation, got %s"
				   (length bool-vector))))
		(aref bool-vector 0)))))

;; Tests:
(ert-deftest eval-formula ()
  ;; False:
  (should-not (eval-formula "0"))
  ;; True:
  (should (eval-formula "1"))
  ;; Negation:
  (should (eval-formula "0!"))
  (should-not (eval-formula "1!"))
  ;; OR:
  (should-not (eval-formula "00|"))
  (should (eval-formula "01|"))
  (should (eval-formula "10|"))
  (should (eval-formula "11|"))
  ;; AND:
  (should-not (eval-formula "00&"))
  (should-not (eval-formula "01&"))
  (should-not (eval-formula "10&"))
  (should (eval-formula "11&"))
  ;; XOR:
  (should-not (eval-formula "00^"))
  (should (eval-formula "01^"))
  (should (eval-formula "10^"))
  (should-not (eval-formula "11^"))
  ;; Implication:
  (should (eval-formula "00>"))
  (should (eval-formula "01>"))
  (should-not (eval-formula "10>"))
  (should (eval-formula "11>"))
  ;; Equivalence:
  (should (eval-formula "00="))
  (should-not (eval-formula "01="))
  (should-not (eval-formula "10="))
  (should (eval-formula "11="))
  ;; Complex cases:
  (should (eval-formula "11!^"))		; (xor t (not t))
  (should (eval-formula "10&1|"))		; (or t (and t nil))
  ;; Error cases:
  (should-error (eval-formula "") :type 'invalid-formula-error)
  (should-error (eval-formula "a") :type 'invalid-formula-error)
  (should-error (eval-formula "|") :type 'invalid-formula-error)
  (should-error (eval-formula "00") :type 'invalid-formula-error)
  (should-error (eval-formula "0|") :type 'invalid-formula-error)
  (should-error (eval-formula "!") :type 'invalid-formula-error)
  (should-error (eval-formula "^") :type 'invalid-formula-error)
  (should-error (eval-formula "^^") :type 'invalid-formula-error)
  (should-error (eval-formula "=") :type 'invalid-formula-error)
  (should-error (eval-formula ">") :type 'invalid-formula-error)
  (should-error (eval-formula ">>") :type 'invalid-formula-error)
  (should-error (eval-formula "==") :type 'invalid-formula-error)
  (should-error (eval-formula "aa=") :type 'invalid-formula-error))

(provide 'eval-formula)

;;; eval-formula.el ends here
