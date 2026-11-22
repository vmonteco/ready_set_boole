#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-eval-formula.el --- Logical propositions evaluation function.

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
;; NB:
;; - In implication, "xy>" means "x implies y" (the first operand is the left
;;   one).

;; Requirements:
(require 'ert)

(require 'rsb-tools)

;;; Code:
(define-error 'rsb-invalid-formula-error "Provided formula wasn't correct")

(defun rsb-handle-token (char bool-vector)
  "Apply the CHAR effect on BOOL-VECTOR and return it."
  ;; binary operator case.
  (if (string-match (string char) "&|^>=")
	  (progn
		(unless (length> bool-vector 1)
		  (signal 'rsb-invalid-formula-error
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
				 (signal 'rsb-invalid-formula-error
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
		  (_ (signal 'rsb-invalid-formula-error
					 (format "Unknown token %s" (string char))))))
	   bool-vector))))

;; rsb-eval-formula function:
(defun rsb-eval-formula (string)
  "Evaluate RPN-formatted boolean proposition expression STRING."
  ;; BOOL-VECTOR will hold the successive evaluated boolean values.
  ;; At the end of the evaluation, if the formula is valid, a single
  ;; boolean should be remaining (it will be the result of
  ;; rsb-eval-formula.
  ;; STRING will hold the remaining characters from the formula
  ;; to evaluate.
  (named-let rsb-eval-formula-rec ((bool-vector (vector))
								   (string string))
	;; End condition is when STRING has been fully evaluated.
	(if (length> string 0)
		;; If there still are characters to evaluate.
		(let* ((string-head (aref string 0)) ; STRING-HEAD holds the 1st char.
			   (string-tail (substring string 1)) ; STRING-tail holds the rest.
			   ;; NEXT-BOOL-VECTOR holds the evaluated bools
			   ;; that will be passed on.
			   (next-bool-vector (rsb-handle-token string-head bool-vector)))
		  (rsb-eval-formula-rec next-bool-vector string-tail))
	  (progn
		(unless (length= bool-vector 1)
		  (signal
		   'rsb-invalid-formula-error
		   (format "Expected 1 result boolean at the end of evaluation, got %s"
				   (length bool-vector))))
		(aref bool-vector 0)))))

;; Tests:
(ert-deftest rsb-eval-formula ()
  (let ((valid-formula-cases '(("0" nil)
							   ("1" t)
							   ("0!" t)
							   ("1!" nil)
							   ("0!!" nil)
							   ("1!!" t)
							   ("0!!!" t)
							   ("1!!!" nil)
							   ("00|" nil)
							   ("01|" t)
							   ("10|" t)
							   ("11|" t)
							   ("00&" nil)
							   ("01&" nil)
							   ("10&" nil)
							   ("11&" t)
							   ("00^" nil)
							   ("01^" t)
							   ("10^" t)
							   ("11^" nil)
							   ("00>" t)
							   ("01>" t)
							   ("10>" nil)
							   ("11>" t)
							   ("00=" t)
							   ("01=" nil)
							   ("10=" nil)
							   ("11=" t)
							   ("11!^" t)
							   ("10^1|" t))))
	(dolist (valid-formula-case valid-formula-cases)
	  (let ((formula (nth 0 valid-formula-case))
			(expected (nth 1 valid-formula-case)))
		(should (rsb-logical= (rsb-eval-formula formula)
							   expected)))))
  (let ((invalid-formulas '(""
							"a"
							"|"
							"00"
							"0|"
							"!"
							"^"
							"^^"
							"="
							">"
							">>"
							"=="
							"aa")))
	(dolist (invalid-formula invalid-formulas)
	  (should-error (rsb-eval-formula invalid-formula)
					:type 'rsb-invalid-formula-error))))

(provide 'rsb-eval-formula)
;;; rsb-eval-formula.el ends here
