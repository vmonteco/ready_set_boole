#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; equivalent-boolexps-p.el --- Estimate equivalence between two boolexps.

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
(defun equivalent-boolexps-p (boolexp1 boolexp2)
  "Return non-nil if BOOLEXP1 and BOOLEXP2 are equivalent. Nil otherwise."
  (check-all-combinations
   (check-truth-function-generator (list 'equivalent boolexp1 boolexp2))
   (vars-from-boolexps (list boolexp1 boolexp2))))

;;; Tests:
(ert-deftest equivalent-boolexps-p-test ()
  (should (equivalent-boolexps-p (formula-to-boolexp "0")
								 (formula-to-boolexp "0")))
  (should-not (equivalent-boolexps-p (formula-to-boolexp "0")
									 (formula-to-boolexp "1")))
  (should-not (equivalent-boolexps-p (formula-to-boolexp "1")
									 (formula-to-boolexp "0")))
  (should (equivalent-boolexps-p (formula-to-boolexp "1")
								 (formula-to-boolexp "1")))
  (should (equivalent-boolexps-p (formula-to-boolexp "A")
								 (formula-to-boolexp "A")))
  (should-not (equivalent-boolexps-p (formula-to-boolexp "A")
									 (formula-to-boolexp "B")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB|")
								 (formula-to-boolexp "BA|")))
  (should (equivalent-boolexps-p (formula-to-boolexp "A!!")
								 (formula-to-boolexp "A")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB&")
								 (formula-to-boolexp "BA&")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB^")
								 (formula-to-boolexp "BA^")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB=")
								 (formula-to-boolexp "BA=")))
  (should-not (equivalent-boolexps-p (formula-to-boolexp "AB>")
									 (formula-to-boolexp "BA>")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB&!")
								 (formula-to-boolexp "B!A!|")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB|!")
								 (formula-to-boolexp "B!A!&")))
  (should (equivalent-boolexps-p (formula-to-boolexp "AB&!")
								 (formula-to-boolexp "B!A!|"))))

(provide 'equivalent-boolexps-p)
;;; equivalent-boolexps-p.el ends here
 
