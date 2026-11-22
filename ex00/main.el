#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- A main program to demonstrate rsb-adder.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Add current directory (grants access to content of current directory):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-adder)

;;; Code:
;;; Commentary:
;; rsb-adder is supposed to signal a wrong-type-argument error if it doesn't
;; receive a natural number.

(defun rsb-adder-example (a b)
  "Demonstrate rsb-adder with parameters A and B."
  (condition-case c
	  (message "Calling rsb-adder with parameters %s and %s resulted in: %s."
			   a b (rsb-adder a b))
	(wrong-type-argument
	 (message "%s: Expected natural numbers, got %s"
			  (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-adder."
  (condition-case c
	  (if command-line-args-left
		  (progn
			(unless (length= command-line-args-left 2)
			  (user-error (format (concat "Wrong number of arguments "
										  "(expecting either 0 or 2, got %s)")
								  (length command-line-args-left))))
			(let ((arg1 (car command-line-args-left))
				  (arg2 (cadr command-line-args-left)))
			  (unless (and (rsb-string-match-natnum-p arg1)
						   (rsb-string-match-natnum-p arg2))
				(user-error "Expected natural numbers, got %s and %s"
							arg1 arg2))
			  (let ((a (string-to-number arg1))
					(b (string-to-number arg2)))
				(rsb-adder-example a b))))
		(let ((cases `((0 0)
					   (0 1)
					   (1 0)
					   (1 1)
					   (42 21)
					   (,most-positive-fixnum 0)
					   (0 ,most-positive-fixnum)
					   (,most-positive-fixnum 1)
					   (1 ,most-positive-fixnum)
					   (,(1- most-positive-fixnum) 1)
					   (1 ,(1- most-positive-fixnum))
					   (-1 0)
					   (0 -1)
					   (t nil)
					   ("foo" "bar"))))
		  (dolist (case cases)
			(let ((a (car case))
				  (b (cadr case)))
			  (rsb-adder-example a b)))))
	(user-error (message "%s: %s" (car c) (cadr c)))))

;;; main.el ends here
