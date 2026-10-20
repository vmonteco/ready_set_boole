#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; tautological-boolexp-p.el --- Check if a boolexp is unable to eval to nil

;; Edit load-path to make dedpendencies usable from here.
;; This is necessary for using 'require on libraries
;; that aren't in a 'load-path member.

;; Grant access to current directory (utils) content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'ert)
(require 'boolexp)
(require 'check-functions-generators)
(require 'vars-from-boolexps)
(require 'map-over-binary-lexical)

;;; Code:
(defun tautological-boolexp-p (boolexp)
  "Return non-nil if BOOLEXP never evaluates to nil, nil other wise."
  (check-all-combinations (check-truth-function-generator boolexp)
						  (vars-from-boolexp boolexp)))

;;; Tests:
(ert-deftest tautological-boolexp-p-test ()
  (should-not (tautological-boolexp-p (formula-to-boolexp "0")))
  (should (tautological-boolexp-p (formula-to-boolexp "1")))
  (should-not (tautological-boolexp-p (formula-to-boolexp "A")))
  (should (tautological-boolexp-p (formula-to-boolexp "1A|")))
  (should (tautological-boolexp-p (formula-to-boolexp "AA!^")))
  (should (tautological-boolexp-p (formula-to-boolexp "AA=")))
  (should (tautological-boolexp-p (formula-to-boolexp "AA!|")))
  (should (tautological-boolexp-p (formula-to-boolexp "AA>")))
  (should-not (tautological-boolexp-p (formula-to-boolexp "AB!|"))))

(provide 'tautological-boolexp-p)
;;; tautological-boolexp-p.el ends here
