#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-
;;; main.el --- Demonstrate rsb-conjunctive-normal-form.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Grant access to ../ex04 contnet:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "ex04"))

;; Requirements:
(require 'rsb-conjunctive-normal-form)
(require 'rsb-print-truth-table)

;;; Code:
(defun rsb-conjunctive-normal-form-example (formula)
  "Demonstrate rsb-conjunctive-normal-form on FORMULA."9  
  (condition-case c
	  (let ((cnf (rsb-conjunctive-normal-form formula)))
		(message (concat "For the formula %s, rsb-conjunctive-normal-form "
						 "returned: %s\n")
				 formula
				 cnf)
		(message "Truth table for formula %s:" formula)
		(rsb-print-truth-table formula)
		(message "Truth table for formula %s:" cnf)
		(rsb-print-truth-table cnf))
	((rsb-invalid-boolexp-error
	  rsb-invalid-formula-error)
	 (message "%s: %s" (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-conjunctive-normal-form."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
		(rsb-conjunctive-normal-form-example arg))
    (rsb-conjunctive-normal-form-example "AB^CD>=")
	(rsb-conjunctive-normal-form-example "A!B!C!&&A!BC&&AB!C!&&AB!C&&|||")))

;;; main.el ends here
