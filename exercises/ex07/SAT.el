#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; SAT.el --- Determine if a logical proposition is satisfiable.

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
;; A logical proposition is satisfiable if there is at least one "true"
;; case in its truth table.

;; Requirements:
(require 'ert)
(require 'boolexp)
(require 'vars-from-boolexps)
(require 'map-over-binary-lexical)

;;; Code:
(defun satisfiablep (boolexp)
  "Return non-nil if BOOLEXP is satisfiable, nil otherwise."
  (let ((vars (vars-from-boolexp boolexp)))
	(not (check-all-combinations (check-falseness-function-generator boolexp)
								 vars))))

(defun SAT (formula)
  "Return non-nil if FORMULA is satisfiable, nil otherwise."
  (satisfiablep (formula-to-boolexp formula)))

;;; Tests:
(ert-deftest satisfiablep-test ()
  (should-not (satisfiablep (formula-to-boolexp "0")))
  (should (satisfiablep (formula-to-boolexp "1")))
  (should (satisfiablep (formula-to-boolexp "A")))
  (should-not (satisfiablep (formula-to-boolexp "AA!&")))
  (should-not (satisfiablep (formula-to-boolexp "AA^"))))

(ert-deftest SAT-test ()
  (should-not (SAT "0"))
  (should (SAT "1"))
  (should (SAT "A"))
  (should-not (SAT "AA!&"))
  (should-not (SAT "AA^")))

(provide 'SAT)
;;; SAT.el ends here
