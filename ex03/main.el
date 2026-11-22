#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-eval-formula.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-eval-formula)

;;; Code:
(defun rsb-eval-formula-example (formula)
  "Demonstrate rsb-eval-formula on FORMULA."
  (message "Formula %s evaluates to: %s."
		   formula
		   (condition-case c
			   (rsb-eval-formula formula)
			 (rsb-invalid-formula-error
			  (format "%s: %s" (car c) (cdr c))))))

(defun main ()
  "Demonstrate rsb-eval-formula."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
		(rsb-eval-formula-example arg))
	(let ((formulas '("0"
					  "1"
					  "0!"
					  "1!"
					  "00|"
					  "01|"
					  "10|"
					  "11|"
					  "00&"
					  "01&"
					  "10&"
					  "11&"
					  "00^"
					  "01^"
					  "10^"
					  "11^"
					  "00>"
					  "01>"
					  "10>"
					  "11>"
					  "00="
					  "01="
					  "10="
					  "11="
					  "010&&"
					  "010&|"
					  "010||"
					  ""
					  "a"
					  "!"
					  "00"
					  "0^"
					  "^"
					  "00^00^"
					  "asd")))
	  (dolist (formula formulas)
		(rsb-eval-formula-example formula)))))

;;; main.el ends here
