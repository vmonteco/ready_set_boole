#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-check-functions-generators --- Provide checking function generators.

;; Edit load-path to make-dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-boolexp)
(require 'ert)

;;; Code:
(defun rsb-check-falseness-function-generator (exp)
  "Return a function checking that EXP evals to nil for a given lexical."
  (lambda (lexical)
	(not (eval exp (if (length> lexical 0) lexical t)))))

(defun rsb-check-truth-function-generator (exp)
  "Return a function checking that EXP evals to non-nil for a given lexical."
  (lambda (lexical)
	(eval exp (if (length> lexical 0) lexical t))))

;;; Tests:
(ert-deftest rsb-check-falseness-function-generator-tests ()
  (cl-flet ((check-or-falseness (rsb-check-falseness-function-generator
								 (rsb-formula-to-boolexp "AB|")))
			(check-and-falseness (rsb-check-falseness-function-generator
								  (rsb-formula-to-boolexp "AB&"))))
	(should (check-or-falseness '((A . nil) (B . nil))))
	(should-not (check-or-falseness '((A . nil) (B . t))))
	(should-not (check-or-falseness '((A . t) (B . nil))))
	(should-not (check-or-falseness '((A . t) (B . t))))
	(should (check-and-falseness '((A . nil) (B . nil))))
	(should (check-and-falseness '((A . nil) (B . t))))
	(should (check-and-falseness '((A . t) (B . nil))))
	(should-not (check-and-falseness '((A . t) (B . t))))))

(ert-deftest rsb-check-truth-function-generator-tests ()
  (cl-flet ((check-or-truth (rsb-check-truth-function-generator
							 (rsb-formula-to-boolexp "AB|")))
			(check-and-truth (rsb-check-truth-function-generator
							  (rsb-formula-to-boolexp "AB&"))))
	(should-not (check-or-truth '((A . nil) (B . nil))))
	(should (check-or-truth '((A . nil) (B . t))))
	(should (check-or-truth '((A . t) (B . nil))))
	(should (check-or-truth '((A . t) (B . t))))
	(should-not (check-and-truth '((A . nil) (B . nil))))
	(should-not (check-and-truth '((A . nil) (B . t))))
	(should-not (check-and-truth '((A . t) (B . nil))))
	(should (check-and-truth '((A . t) (B . t))))))

(provide 'rsb-check-functions-generators)
;;; rsb-check-functions-generators.el ends here
