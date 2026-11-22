#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- A main program to demonstrate rsb-gray-code.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "utils"))

;; Requirements:
(require 'rsb-gray-code)
(require 'rsb-tools)

;;; Code:
(defun rsb-gray-code-example (natnum)
  "Demonstrate rsb-gray-code on NATNUM."
  (condition-case c
	  (let* ((natnum-binstr (rsb-natnum-to-binstr natnum))
			 (gray-code (rsb-gray-code natnum))
			 (gray-code-binstr (rsb-natnum-to-binstr gray-code)))
		(message (concat "Calling rsb-gray-code with %s (%s) results in: "
						 "%s (%s).")
				 natnum
				 natnum-binstr
				 gray-code
				 gray-code-binstr))
	(wrong-type-argument
	 (message "%s: Expected natnum, got %s"
			  (car c) (cdr c)))))

(defun main ()
  "Demonstrate rsb-gray-code."
  (if command-line-args-left
	  (dolist (arg command-line-args-left)
		(condition-case c
			(progn
			  (unless (rsb-string-match-natnum-p arg)
				(user-error (concat "Wrong argument type (expected a natural "
									"number, got %s)")
							arg))
			  (rsb-gray-code-example (string-to-number arg)))
		  (user-error (message "%s: %s" (car c) (cadr c)))))
	(let ((cases '(#b00000
				   #b00001
				   #b00010
				   #b00011
				   #b00100
				   #b00101
				   #b00110
				   #b00111
				   #b01000
				   #b01001
				   #b01010
				   #b01011
				   #b01100
				   #b01101
				   #b01110
				   #b01111
				   #b10000
				   #b10001
				   #b10010
				   #b10011
				   #b10100
				   #b10101
				   #b10110
				   #b10111
				   #b11000
				   #b11001
				   #b11010
				   #b11011
				   #b11100
				   #b11101
				   #b11110
				   #b11111)))
	  (dolist (case cases)
		(let ((natnum case))
		  (rsb-gray-code-example natnum))))))

;;; main.el ends here
