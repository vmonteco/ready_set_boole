#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-powerset.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-powerset)

;;; Code:
(defun rsb-powerset-example (set)
  "Demonstrate rsb-powerset on SET."
  (let ((powerset (rsb-powerset set)))
	(message "The powerset of %s is %s of size %d."
			 set powerset (length powerset))))

(defun main ()
  "Demonstrate rsb-powerset."
  (if command-line-args-left
	  (rsb-powerset-example command-line-args-left)
	(rsb-powerset-example '())
	(rsb-powerset-example '(0))
	(rsb-powerset-example '(0 1))
	(rsb-powerset-example '(0 1 2))))

;;; main.el ends here
