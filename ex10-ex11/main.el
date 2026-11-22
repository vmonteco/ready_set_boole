#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-map and rsb-unmap.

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
(require 'rsb-map-unmap)
(require 'rsb-tools)

;;; Code
(defun rsb-map-example (natnum1 natnum2)
  "Remonstrate rsb-map on NATNUM1 and NATNUM2."
  (message "%s and %s were provided for rsb-map" natnum1 natnum2)
  (let ((result (rsb-map natnum1 natnum2)))
	(message "rsb-map returned %s." result)
	(let ((unmapped (rsb-unmap result)))
	  (message "Passing this value to rsb-unmap will give %s and %s."
			   (car unmapped)
			   (cadr unmapped)))))

(defun rsb-unmap-example (float)
  "Demonstrate rsb-unmap on FLOAT."
  (message "%s was provided for rsb-unmap." float)
  (let ((result (rsb-unmap float)))
	(message "rsb-unmap returned %s and %s."
			 (car result)
			 (cadr result))
	(message "Passing those values back to rsb-map gives %s."
			 (rsb-map (car result) (cadr result)))))

(defun main ()
  "Demonstrate rsb-map and rsb-unmap."
  (condition-case c
	  (progn
		(unless (length< command-line-args-left 3)
		  (signal 'wrong-number-of-arguments
				  (concat "Expecting either no argument (predefined "
						  "examples), one argument (one float for rsb-unmap), "
						  "or two arguments (two natural numbers for "
						  "rsb-map).")))
		(pcase (length command-line-args-left)
		  (0 (progn (rsb-map-example 42 21)
					(rsb-unmap-example 0.5)))
		  (1 (let ((arg (car command-line-args-left)))
			   (unless (or (rsb-string-match-float-p arg)
						   (rsb-string-match-natnum-p arg))
				 (signal 'wrong-type-argument
						 (format "Expecting a float, got %s." arg)))
			   (rsb-unmap-example (float (string-to-number arg)))))
		  (2 (let ((arg1 (car command-line-args-left))
				   (arg2 (cadr command-line-args-left)))
			   (unless (and (rsb-string-match-natnum-p arg1)
							(rsb-string-match-natnum-p arg2))
				 (signal 'wrong-type-argument
						 (format (concat "Expecting two natural numbers, got "
										 "%s and %s.")
								 arg1
								 arg2)))
			   (rsb-map-example (string-to-number arg1)
								(string-to-number arg2))))))
	((range-error
	  wrong-number-of-arguments
	  wrong-type-argument)
	 (message "%s: %s" (car c) (cdr c)))))

;;; main.el ends here
