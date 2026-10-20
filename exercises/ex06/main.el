#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el --- Demonstrate print-truth-table.

;; Edit load-path to make print-truth-table.el usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Grant access to ../ex04 contnet:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "ex04"))

;; Requirements:
(require 'conjunctive-normal-form)
(require 'print-truth-table)

;;; Code:
(defun conjunctive-normal-form-example (formula)
  "Demonstrate conjunctive-normal-form on FORMULA."9
  
  (condition-case var
	  (let ((cnf (conjunctive-normal-form formula)))
		(message
		 (format "For the formula %s, conjunctive-normal-form returned: %s\n"
				 formula
				 cnf))
		(message (format "Truth table for formula %s:" formula))
		(print-truth-table formula)
		(message (format "Truth table for formula %s:" cnf))
		(print-truth-table cnf))
	('invalid-boolexp-error (message (format "%s: %s" (car var) (cdr var))))
	('invalid-formula-error (message (format "%s: %s" (car var) (cdr var))))))

(defun main ()
  "Without argument, main will provide some examples.
With arguments it will loop over argument and successively treat them."
  (if (length> command-line-args-left 0)
      (named-let main-rec ((args command-line-args-left))
		(if args
			(let ((head (car args))
				  (tail (cdr args)))
			  (progn (conjunctive-normal-form-example head)
					 (main-rec tail)))))
    (conjunctive-normal-form-example "AB^CD>=")
	(conjunctive-normal-form-example "A!B!C!&&A!BC&&AB!C!&&AB!C&&|||")))

(provide 'main)

;;; main.el ends here
