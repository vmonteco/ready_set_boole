#!/usr/bin/env -S emacs -f main -Q --script

(require 'cl-macs)

(defmacro make-foo-printer ()
  (let ((txt "foo"))
	`(message ,txt)))

;; (let ((txt "bar"))
;;   (defmacro make-bar-printer ()
;; 	`(message ,txt)))

(defun main ()
  (make-foo-printer))
