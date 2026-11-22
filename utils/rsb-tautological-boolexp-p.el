#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-tautological-boolexp-p.el --- Check if a boolexp can eval to nil

;; Edit load-path to make dedpendencies usable from here.
;; This is necessary for using 'require on libraries
;; that aren't in a 'load-path member.

;; Grant access to current directory (utils) content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-tools)
(require 'rsb-boolexp)
(require 'rsb-check-functions-generators)
(require 'rsb-vars-from-boolexps)
(require 'rsb-map-over-binary-lexical)
(require 'ert)

;;; Code:
(defun rsb-tautological-boolexp-p (boolexp)
  "Return non-nil if BOOLEXP never evaluates to nil, nil other wise."
  (rsb-check-all-combinations (rsb-check-truth-function-generator boolexp)
							  (rsb-vars-from-boolexp boolexp)))

;;; Tests:
(ert-deftest rsb-tautological-boolexp-p ()
  (let ((cases '(("0" nil)
				 ("1" t)
				 ("A" nil)
				 ("1A|" t)
				 ("AA!^" t)
				 ("AA=" t)
				 ("AA>" t)
				 ("AB!|" nil))))
	(dolist (case cases)
	  (let ((boolexp (rsb-formula-to-boolexp (car case)))
			(expected (cadr case)))
		(should (rsb-logical= (rsb-tautological-boolexp-p boolexp)
							  expected))))))

(provide 'rsb-tautological-boolexp-p)
;;; rsb-tautological-boolexp-p.el ends here
