#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-SAT.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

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
(require 'rsb-boolexp)
(require 'rsb-print-truth-table)
(require 'rsb-SAT)

;;; Code:
(defun rsb-SAT-example (formula)
  "Demonstrate rsb-SAT on FORMULA."
  (condition-case c
      (let ((satisfiability (rsb-SAT formula)))
		(message "for the formula %s, rsb-SAT returned %s"
				 formula satisfiability)
		(message "Truth table for formula %s:" formula)
		(rsb-print-truth-table formula))
	((rsb-invalid-boolexp-error
	  rsb-invalid-formula-error)
	 (message "Issue occured with formula %s: %s: %s\n" formula (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-SAT."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
	    (rsb-SAT-example arg))
    (rsb-SAT-example "AB!")
    (rsb-SAT-example "AB^CD>=")
    (rsb-SAT-example "AA^")
	(rsb-SAT-example "AA!^")))

;;; main.el ends here
