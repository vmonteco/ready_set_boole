#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

(defmacro make-printer (txt)
  "Generate printer displaying TXT."
  `(defun ,(intern (format "print-%s" txt)) ()
	 ,(format "Print \"%s\"." txt)
	 (message ,txt)))

;; Will create the function print-foo.
(make-printer "foo")

(defun main ()
  "My main function."
  (print-foo))
