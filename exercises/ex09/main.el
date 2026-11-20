#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate set evaluation.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'set-evaluation)

;;; Code:
(defun set-evaluation-example (formula sets)
  "Demonstrate set evaluation for FORMULA and SETS."
  (message "The formula %s associated with the sets %s evaluated to:\n%s"
		   formula
		   sets
		   (set-evaluation formula sets)))

(defun main ()
  (if (length> command-line-args-left 0)
	  (let ((formula (car command-line-args-left))
			(numbers-sets
			 (mapcar (lambda (s)
					   (mapcar #'string-to-number
							   (seq-filter (lambda (s) (length> s 0))
										   (string-split s ","))))
					 (cdr command-line-args-left))))
		(set-evaluation-example formula
								numbers-sets))
	(progn
	  (set-evaluation-example "0" ())
	  (set-evaluation-example "1A!A&|" '((1 2 3)))
	  (set-evaluation-example "A" '((1 2 3)))
	  (set-evaluation-example "A!" '((1 2 3)))
	  (set-evaluation-example "A!B!C&|" '((1 2 3) (2 3 4) (3 4 5)))
	  (set-evaluation-example "AB|" '((1 2 3) (2 3 4)))
	  (set-evaluation-example "AB&" '((1 2 3) (2 3 4)))
	  (set-evaluation-example "AB^" '((1 2 3) (2 3 4)))
	  (set-evaluation-example "AB=" '((1 2 3) (2 3 4)))
	  (set-evaluation-example "AB=C!C&|" '((1 2 3) (2 3 4) (0 5)))
	  (set-evaluation-example "AB>" '((1 2 3) (2 3 4)))
	  (set-evaluation-example "AB>C!C&|" '((1 2 3) (2 3 4) (0 5))))))

;;; main.el ends here
