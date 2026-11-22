#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-negation-normal-form.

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

;; Requirements:
(require 'rsb-negation-normal-form)
(require 'rsb-print-truth-table)

;;; Code:
(defun rsb-negation-normal-form-example (formula)
  "Demonstrate rsb-negation-normal-form on FORMULA."
  (condition-case c
	  (let ((nnf (rsb-negation-normal-form formula)))
		(message "For the formula %s, rsb-negation-normal-form returned: %s"
				 formula
				 nnf)
		(message "Truth table for formula %s:" formula)
		(rsb-print-truth-table formula)
		(message "Truth table for formula %s:" nnf)
		(rsb-print-truth-table nnf))
	((rsb-invalid-boolexp-error
	  rsb-invalid-formula-error)
	 (message "%s: %s" (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-negation-normal-form."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
		(rsb-negation-normal-form-example arg))
    (progn
      (rsb-negation-normal-form-example "AB|!")
      (rsb-negation-normal-form-example "AB^CD>="))))

;;; main.el ends here
