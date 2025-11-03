#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate SAT.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
	     (file-name-directory (file-truename load-file-name)))

;; Grand access to ../ex04 content:
(add-to-list 'load-path
	     (file-name-concat
	      (file-name-parent-directory
	       (file-name-directory
		(file-truename load-file-name)))
	      "ex04"))

;; Grand access to ../utils content:
(add-to-list 'load-path
	     (file-name-concat
	      (file-name-parent-directory
	       (file-name-directory
		(file-truename load-file-name)))
	      "utils"))

;; Requirements:
(require 'SAT)
(require 'boolexp)
(require 'print-truth-table)

;;; Code:
(defun SAT-example (formula)
  "Demonstrate SAT on FORMULA."
  (condition-case var
      (let ((satisfiability (SAT formula)))
	(message
	 (format "for the formula %s, SAT returned %s\n"
		 formula
		 satisfiability)
	 (message (format "Truth table for formula %s:" formula))
	 (print-truth-table formula)))
    ('invalid-boolexp-error (message (format "%s: %s" (car var) (cdr var))))
    ('invalid-formula-error (message (format "%s: %s" (car var) (cdr var))))))

(defun main ()
  "Without argument, main will provide some examples.  \
With arguments it will loop over arguments and successively treat them."
  (if (length> command-line-args-left 0)
      (named-let main-rec ((args command-line-args-left))
	(if args
	    (let ((head (car args))
		  (tail (cdr args)))
	      (progn (SAT-example head)
		     (main-rec tail)))))
    (progn
      (SAT-example "AB!")
      (SAT-example "AB^CD>=")
      (SAT-example "AA^"))))

(provide 'main)

;;; main.el ends here
