#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; foo.el --- Simply testing ways to edit a variable passed as parameter like a "pointer".

(defun edit-var (var)
  (set var 42))

(defun main ()
  (let ((my-var 21))
	(progn
	  (edit-var 'my-var)
	  (message "%s" my-var))))

;;; foo.el ends here
