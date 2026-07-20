#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;; Enable cl-macrolet.
(require 'cl-macs)

(defmacro make-printer (txt)
  "Generate printer displaying TXT."
  `(cl-macrolet
	   ((make-printer-inner (number-of-times)
		  `(defun ,(intern (format "print-%s" ,txt)) ()
			 ,(format "Print \"%s\" %d times." ,txt number-of-times)
			 (dotimes (i ,number-of-times)
			   (message  ,(format "%s #%%d" ,txt) i))
			 )))
     (make-printer-inner 3)))

(make-printer "foo")

(defun main ()
  "My main function."
  (print-foo))
