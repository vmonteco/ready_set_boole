#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate powerset.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'powerset)

;;; Code:
(defun powerset-example (set)
  "Demonstrate powerset on SET."
  (let* ((powerset (powerset set))
		 (size (length powerset)))
    (message "The powerset of %s is %s of size %d"
			 set
			 powerset
			 size)))

(defun main ()
  (if (length> command-line-args-left 0)
	  (let ((args (mapcar #'string-to-number command-line-args-left)))
		(powerset-example args))
	(progn
	  (powerset-example '())
	  (powerset-example '(0))
	  (powerset-example '(0 1))
	  (powerset-example '(0 1 2)))))

;;; main.el ends here
