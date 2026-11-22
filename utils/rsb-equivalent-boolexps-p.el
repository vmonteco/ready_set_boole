#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-equivalent-boolexps-p.el --- Estimate equivalence between two boolexps.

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
(require 'rsb-map-over-binary-lexical)
(require 'rsb-vars-from-boolexps)
(require 'ert)

;;; Code:
(defun rsb-equivalent-boolexps-p (boolexp1 boolexp2)
  "Return non-nil if BOOLEXP1 and BOOLEXP2 are equivalent. Nil otherwise."
  (rsb-check-all-combinations
   (rsb-check-truth-function-generator
	(list 'rsb-equivalent boolexp1 boolexp2))
   (rsb-vars-from-boolexps (list boolexp1 boolexp2))))

;;; Tests:
(ert-deftest rsb-equivalent-boolexps-p ()
  (let ((cases '(("0" "0" t)
				 ("0" "1" nil)
				 ("1" "0" nil)
				 ("1" "1" t)
				 ("A" "A" t)
				 ("A" "B" nil)
				 ("AB|" "BA|" t)
				 ("A!!" "A" t)
				 ("A!" "A" nil)
				 ("AB&" "BA&" t)
				 ("AB^" "BA^" t)
				 ("AB=" "BA=" t)
				 ("AB>" "BA>" nil)
				 ("AB&!" "A!B!|" t)
				 ("AB|!" "A!B!&" t))))
	(dolist (case cases)
	  (let ((b1 (rsb-formula-to-boolexp (nth 0 case)))
			(b2 (rsb-formula-to-boolexp (nth 1 case)))
			(exp (nth 2 case)))
		(should (rsb-logical= (rsb-equivalent-boolexps-p b1 b2)
							  exp))))))

(provide 'rsb-equivalent-boolexps-p)
;;; rsb-equivalent-boolexps-p.el ends here
 
