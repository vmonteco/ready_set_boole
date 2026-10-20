#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; map-over-binary-lexical.el --- Iteration over boolean combinations.

;; Edit load-path to make dependencies usable from here.
;; This is neceessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'boolexp)
(require 'vars-from-boolexps)
(require 'check-functions-generators)
(require 'ert)

;;; Code:
(defun make-initial-lexical-from-vars (vars)
  "Make a lexical out of VARS for eval purpose, binding every symbol to nil."
  ;; NB: list applied to a single element is equivalent to a
  ;; (lambda (x) (cons x nil))
  (mapcar #'list vars))

(defun can-increment-lexical-p (lexical)
  "Ensure there are still nil values in LEXICAL."
  (if (length> lexical 0)
	  (if (cdr (car lexical))
		  (can-increment-lexical-p (cdr lexical))
		t)
nil))

(defun increment-lexical (lexical)
  "Increment LEXICAL (by boolean values of its components)."
  (let ((result
		 (named-let increment-lexical-rec ((lexical lexical))
		   (if lexical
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
			 (cons ()					; CAR is lexical.
				   t)))))				; CDR is carry-flag.
	(car result)))

(defun make-lexical-combinations (vars)
  "Return a list containing every boolean combination derived from VARS.
Return a list containing every cons having e as its car and an associated
boolean value as its cdr for each element e of VARS."
  (named-let make-lexical-combinations-rec
	  ((lexical (make-initial-lexical-from-vars vars)))
	(if (can-increment-lexical-p lexical)
		(append (list lexical)
				(make-lexical-combinations-rec (increment-lexical lexical)))
	  (list lexical))))

(defun check-all-combinations (function vars)
  "Return nil if for any of the lexical combinations of VARS, FUNCTION returns nil.
Return non-nil otherwise.

Stops evaluation when FUNCTION returns nil for one of the combinations of VARS."
  (if vars
	  (named-let check-all-combinations-rec
		  ((lexical (make-initial-lexical-from-vars vars)))
		(let ((current-result (funcall function lexical)))
		  (if (can-increment-lexical-p lexical)
			  (and current-result (check-all-combinations-rec (increment-lexical lexical)))
			current-result)))
	(funcall function nil)))

(defun map-over-binary-lexical (function vars)
  "Map on every binary combination derived from VARS applying FUNCTION.

FUNCTION must expect a lexical, which is a list of conses having an element of
VARS as its car and an associated boolean as its cdr."
  (if vars
	  (named-let map-over-binary-lexical-rec
		  ((lexical (make-initial-lexical-from-vars vars)))
		(if (can-increment-lexical-p lexical)
			(cons (funcall function lexical)
				  (map-over-binary-lexical-rec (increment-lexical lexical)))
		  (list (funcall function lexical))))))

;; Tests:
(ert-deftest make-initial-lexical-from-vars-test ()
  (should (equal (make-initial-lexical-from-vars ()) ()))
  (should (equal (make-initial-lexical-from-vars (list 'A)) (list (cons 'A nil))))
  (should (equal (make-initial-lexical-from-vars (list 'A 'B))
				 (list (cons 'A nil) (cons 'B nil))))
  (should (equal (make-initial-lexical-from-vars (list 'A 'B 'C 'D))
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

(ert-deftest check-all-combinations-test ()
  (cl-macrolet ((check-all-combinations-testcase (func formula)
				  `(let ((boolexp (formula-to-boolexp ,formula)))
					 (check-all-combinations
					  (,func boolexp)
					  (vars-from-boolexp boolexp)))))
	(should-not (check-all-combinations-testcase
				 check-truth-function-generator
				 "0"))
	(should (check-all-combinations-testcase
			 check-falseness-function-generator
			 "0"))
	(should (check-all-combinations-testcase
			 check-truth-function-generator
			 "1"))
	(should-not (check-all-combinations-testcase
				 check-falseness-function-generator
				 "1"))
	(should-not (check-all-combinations-testcase
				 check-truth-function-generator
				 "0A&"))
	(should (check-all-combinations-testcase
			 check-falseness-function-generator
			 "0A&"))
	(should-not (check-all-combinations-testcase
				 check-truth-function-generator
				 "A!A&"))
	(should (check-all-combinations-testcase
			 check-falseness-function-generator
			 "A!A&"))
	(should-not (check-all-combinations-testcase
				 check-truth-function-generator
				 "A!A&B|"))
	(should-not (check-all-combinations-testcase
				 check-falseness-function-generator
				 "A!A&B|"))))

(ert-deftest map-over-binary-lexical-test ()
  (should (equal (map-over-binary-lexical #'identity ()) ()))
  (should (equal (map-over-binary-lexical #'identity (list 'A))
				 (list (list (cons 'A nil))
					   (list (cons 'A t)))))
  (should (equal (map-over-binary-lexical #'identity (list 'A 'B))
				 (list (list (cons 'A nil) (cons 'B nil))
					   (list (cons 'A nil) (cons 'B t))
					   (list (cons 'A t) (cons 'B nil))
					   (list (cons 'A t) (cons 'B t))))))

(provide 'map-over-binary-lexical)

;;; map-over-binary-lexical.el ends here
