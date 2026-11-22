#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-SAT.el --- Determine if a logical proposition is satisfiable.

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

(require 'rsb-boolexp)
(require 'rsb-map-over-binary-lexical)
(require 'rsb-tools)
(require 'rsb-vars-from-boolexps)

;;; Code:
(defun rsb-satisfiablep (boolexp)
  "Return non-nil if BOOLEXP is satisfiable, nil otherwise."
  (not (rsb-check-all-combinations
		(rsb-check-falseness-function-generator boolexp)
		(rsb-vars-from-boolexp boolexp))))

(defun rsb-SAT (formula)
  "Return non-nil if FORMULA is satisfiable, nil otherwise."
  (rsb-satisfiablep (rsb-formula-to-boolexp formula)))

;;; Tests:
(ert-deftest rsb-satisfiablep ()
  (let ((cases '(("0" nil)
				 ("1" t)
				 ("A" t)
				 ("AA!&" nil)
				 ("AA^" nil))))
	(dolist (case cases)
	  (let ((formula (car case))
			(exp (cadr case)))
		(should (rsb-logical= (rsb-satisfiablep
							   (rsb-formula-to-boolexp formula))
							  exp))))))

(ert-deftest rsb-SAT ()
  (let ((cases '(("0" nil)
				 ("1" t)
				 ("A" t)
				 ("AA!&" nil)
				 ("AA^" nil))))
	(dolist (case cases)
	  (let ((formula (car case))
			(exp (cadr case)))
		(should (rsb-logical= (rsb-SAT formula)
							  exp))))))

(provide 'rsb-SAT)
;;; rsb-SAT.el ends here
