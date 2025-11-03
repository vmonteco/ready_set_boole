#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; check-functions-generators --- Provide checking function generators.

;; Edit load-path to make-dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'ert)
(require 'boolexp)

;;; Code:
(defun check-falseness-function-generator (exp)
  "Return a function checking that for the provided lexical, EXP evals to nil."
  (lambda (lexical)
	(not (eval exp (if (length> lexical 0) lexical t)))))

(defun check-truth-function-generator (exp)
  "Return a function checking that for the provided lexical, EXP evals to nil."
  (lambda (lexical)
	(eval exp (if (length> lexical 0) lexical t))))


;;; Tests:
(ert-deftest check-falseness-function-generator-tests ()
  (cl-flet ((check-or-falseness (check-falseness-function-generator
								 (formula-to-boolexp "AB|")))
			(check-and-falseness (check-falseness-function-generator
								  (formula-to-boolexp "AB&"))))
	(should (check-or-falseness '((A . nil) (B . nil))))
	(should-not (check-or-falseness '((A . nil) (B . t))))
	(should-not (check-or-falseness '((A . t) (B . nil))))
	(should-not (check-or-falseness '((A . t) (B . t))))
	(should (check-and-falseness '((A . nil) (B . nil))))
	(should (check-and-falseness '((A . nil) (B . t))))
	(should (check-and-falseness '((A . t) (B . nil))))
	(should-not (check-and-falseness '((A . t) (B . t))))))

(ert-deftest check-truth-function-generator-tests ()
  (cl-flet ((check-or-truth (check-truth-function-generator
							 (formula-to-boolexp "AB|")))
			(check-and-truth (check-truth-function-generator
							  (formula-to-boolexp "AB&"))))
	(should-not (check-or-truth '((A . nil) (B . nil))))
	(should (check-or-truth '((A . nil) (B . t))))
	(should (check-or-truth '((A . t) (B . nil))))
	(should (check-or-truth '((A . t) (B . t))))
	(should-not (check-and-truth '((A . nil) (B . nil))))
	(should-not (check-and-truth '((A . nil) (B . t))))
	(should-not (check-and-truth '((A . t) (B . nil))))
	(should (check-and-truth '((A . t) (B . t))))))

(provide 'check-functions-generators)
;;; check-functions-generators.el ends here
