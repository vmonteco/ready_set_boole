#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el --- Demonstrate print-truth-table.

;; Edit load-path to make print-truth-table.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'negation-normal-form)
(require 'print-truth-table)

;;; Code:
(defun negation-normal-form-example (formula)
  "Demonstrate negation-normal-form on FORMULA."
  (condition-case var
	  (let ((nnf (negation-normal-form formula)))
		(message
		 (format "For the formula %s, negation-normal-form returned: %s\n"
				 formula
				 nnf))
		(message (format "Truth table for formula %s:" formula))
		(print-truth-table formula)
		(message (format "Truth table for formula %s:" nnf))
		(print-truth-table nnf))
	('invalid-boolexp-error (message (format "%s: %s" (car var) (cdr var))))
	('invalid-formula-error (message (format "%s: %s" (car var) (cdr var))))))

(defun main ()
  "Without argument, main will provide some examples.  \
With arguments it will loop over argument and successively treat them."
  (if (length> command-line-args-left 0)
      (named-let main-rec ((args command-line-args-left))
	(if args
	    (let ((head (car args))
		  (tail (cdr args)))
	      (progn (negation-normal-form-example head)
		     (main-rec tail)))))
    (progn
      (negation-normal-form-example "AB!")
      ;; Bugs:
      (negation-normal-form-example "AB^CD>="))))

(provide 'main)

;;; main.el ends here
