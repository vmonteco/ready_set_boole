#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-map-over-binary-lexical.el --- Iteration over boolean combinations.

;; Edit load-path to make dependencies usable from here.
;; This is neceessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-tools)
(require 'rsb-boolexp)
(require 'rsb-vars-from-boolexps)
(require 'rsb-check-functions-generators)
(require 'ert)

;;; Code:
(defun rsb-make-initial-lexical-from-vars (vars)
  "Make a lexical out of VARS for eval purpose, binding every symbol to nil."
  ;; NB: list applied to a single element is equivalent to a
  ;; (lambda (x) (cons x nil))
  (mapcar #'list vars))

(defun rsb-can-increment-lexical-p (lexical)
  "Ensure there are still nil values in LEXICAL."
  (if (length> lexical 0)
	  (if (cdr (car lexical))
		  (rsb-can-increment-lexical-p (cdr lexical))
		t)
	nil))

(defun rsb-increment-lexical (lexical)
  "Increment LEXICAL (by boolean values of its components)."
  (let ((result
		 (named-let rsb-increment-lexical-rec ((lexical lexical))
		   (if lexical
			   (let* ((lexical-head (car lexical))
					  (lexical-tail (cdr lexical))
					  (cur-symbol (car lexical-head))
					  (cur-value (cdr lexical-head))
					  (prev (rsb-increment-lexical-rec lexical-tail))
					  (prev-lexical (car prev))
					  (carry-flag (cdr prev))
					  (next-carry-flag (and carry-flag cur-value))
					  (new-value (xor carry-flag cur-value))
					  (new-cons (cons cur-symbol new-value)))
				 (cons (append (list new-cons) prev-lexical)
					   next-carry-flag))
			 (cons ()					; CAR is lexical.
				   t)))))				; CDR is carry-flag.
	(car result)))

(defun rsb-make-lexical-combinations (vars)
  "Return a list containing every boolean combination derived from VARS.
Return a list containing every cons having e as its car and an associated
boolean value as its cdr for each element e of VARS."
  (named-let rec ((lexical (rsb-make-initial-lexical-from-vars vars)))
	(if (rsb-can-increment-lexical-p lexical)
		(append (list lexical)
				(rec (rsb-increment-lexical lexical)))
	  (list lexical))))

(defun rsb-check-all-combinations (function vars)
  "Return non-nil if FUNCTION is tautological over VARS combinations.
Return nil otherwise."
  (if vars
	  (named-let rec ((lexical (rsb-make-initial-lexical-from-vars vars)))
		(let ((current-result (funcall function lexical)))
		  (if (rsb-can-increment-lexical-p lexical)
			  (and current-result (rec (rsb-increment-lexical lexical)))
			current-result)))
	(funcall function nil)))

(defun rsb-map-over-binary-lexical (function vars)
  "Map on every binary combination derived from VARS applying FUNCTION.

FUNCTION must expect a lexical, which is a list of conses having an element of
VARS as its car and an associated boolean as its cdr."
  (if vars
	  (named-let rec ((lexical (rsb-make-initial-lexical-from-vars vars)))
		(if (rsb-can-increment-lexical-p lexical)
			(cons (funcall function lexical)
				  (rec (rsb-increment-lexical lexical)))
		  (list (funcall function lexical))))))

;; Tests:
(ert-deftest rsb-make-initial-lexical-from-vars ()
  (let ((cases '(((A) ((A . nil)))
				 ((A B) ((A . nil) (B . nil)))
				 ((A B C D) ((A . nil) (B . nil) (C . nil) (D . nil))))))
	(dolist (case cases)
	  (let ((vars (car case))
			(expected (cadr case)))
		(should (equal (rsb-make-initial-lexical-from-vars vars)
					   expected))))))

(ert-deftest rsb-increment-lexical ()
  (let ((cases '((() ())
				 (((A . nil))
				  ((A . t)))
				 (((A . nil) (B . nil))
				  ((A . nil) (B . t)))
				 (((A . nil) (B . t))
				  ((A . t) (B . nil)))
				 (((A . t) (B . nil))
				  ((A . t) (B . t)))
				 (((A . nil) (B . nil) (C . nil) (D . nil))
				  ((A . nil) (B . nil) (C . nil) (D . t)))
				 (((A . nil) (B . nil) (C . nil) (D . t))
				  ((A . nil) (B . nil) (C . t) (D . nil)))
				 (((A . nil) (B . nil) (C . t) (D . nil))
				  ((A . nil) (B . nil) (C . t) (D . t)))
				 (((A . nil) (B . nil) (C . t) (D . t))
				  ((A . nil) (B . t) (C . nil) (D . nil)))
				 (((A . nil) (B . t) (C . nil) (D . nil))
				  ((A . nil) (B . t) (C . nil) (D . t)))
				 (((A . nil) (B . t) (C . nil) (D . t))
				  ((A . nil) (B . t) (C . t) (D . nil)))
				 (((A . nil) (B . t) (C . t) (D . nil))
				  ((A . nil) (B . t) (C . t) (D . t)))
				 (((A . nil) (B . t) (C . t) (D . t))
				  ((A . t) (B . nil) (C . nil) (D . nil)))
				 (((A . t) (B . nil) (C . nil) (D . nil))
				  ((A . t) (B . nil) (C . nil) (D . t)))
				 (((A . t) (B . nil) (C . nil) (D . t))
				  ((A . t) (B . nil) (C . t) (D . nil)))
				 (((A . t) (B . nil) (C . t) (D . nil))
				  ((A . t) (B . nil) (C . t) (D . t)))
				 (((A . t) (B . nil) (C . t) (D . t))
				  ((A . t) (B . t) (C . nil) (D . nil)))
				 (((A . t) (B . t) (C . nil) (D . nil))
				  ((A . t) (B . t) (C . nil) (D . t)))
				 (((A . t) (B . t) (C . nil) (D . t))
				  ((A . t) (B . t) (C . t) (D . nil)))
				 (((A . t) (B . t) (C . t) (D . nil))
				  ((A . t) (B . t) (C . t) (D . t))))))
	(dolist (case cases)
	  (let ((lexical (car case))
			(expected (cadr case)))
		(should (equal (rsb-increment-lexical lexical)
					   expected))))))

(ert-deftest rsb-can-increment-lexical-p ()
  (let ((cases '((((A . nil)) t)
				 (((A . t)) nil)
				 (((A . nil) (B . nil)) t)
				 (((A . nil) (B . t)) t)
				 (((A . t) (B . nil)) t)
				 (((A . t) (B . t)) nil))))
	(dolist (case cases)
	  (let ((lexical (car case))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-can-increment-lexical-p lexical)
							  expected))))))

(ert-deftest rsb-check-all-combinations ()
  (let ((cases '(("0" nil t)
				 ("1" t nil)
				 ("1A&" nil nil)
				 ("0A&" nil t)
				 ("A!A&" nil t)
				 ("A!A&B|" nil nil))))
	(dolist (case cases)
	  (let* ((formula (car case))
			 (expected-truth-value (cadr case))
			 (expected-falseness-value (caddr case))
			 (boolexp (rsb-formula-to-boolexp formula)))
		(should (rsb-logical= (rsb-check-all-combinations
							   (rsb-check-truth-function-generator boolexp)
							   (rsb-vars-from-boolexp boolexp))
							  expected-truth-value))
		(should (rsb-logical= (rsb-check-all-combinations
							   (rsb-check-falseness-function-generator boolexp)
							   (rsb-vars-from-boolexp boolexp))
							  expected-falseness-value))))))

(ert-deftest rsb-map-over-binary-lexical ()
  (let ((cases '((() ())
				 ((A) (((A . nil)) ((A . t))))
				 ((A B) (((A . nil) (B . nil))
						 ((A . nil) (B . t))
						 ((A . t) (B . nil))
						 ((A . t) (B . t)))))))
	(dolist (case cases)
	  (let ((vars (car case))
			(expected (cadr case)))
		(should (equal (rsb-map-over-binary-lexical #'identity vars)
					   expected))))))

(provide 'rsb-map-over-binary-lexical)
;;; rsb-map-over-binary-lexical.el ends here
