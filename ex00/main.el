#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el --- A main program to demonstrate adder.

;; Edit load-path to make adder.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

;; Requiring adder.el:
(require 'adder)

;;; Code:
;;; Commentary:
;; Adder is supposed to signal a wrong-type-argument error if it doesn't
;; receive a natural number.

(defun adder-example (natfixnum-1 natfixnum-2)
  "Demonstrate adder with the provided parameters."
  (message
   (format "Calling adder with parameters %s and %s resulted in: %s."
		   natfixnum-1
		   natfixnum-2
		   (condition-case var
			   (adder natfixnum-1 natfixnum-2)
			 (wrong-type-argument (format "%s: %s" (car var) (cdr var)))))))

(defun main ()
  (adder-example 0 0)
  (adder-example 0 1)
  (adder-example 1 0)
  (adder-example 1 1)
  (adder-example 42 21)
  (adder-example most-positive-fixnum 0)
  (adder-example 0 most-positive-fixnum)
  (adder-example most-positive-fixnum 1)
  (adder-example 1 most-positive-fixnum)
  (adder-example (- most-positive-fixnum 1) 1)
  (adder-example 1 (- most-positive-fixnum 1))
  (adder-example -1 0)
  (adder-example 0 -1)
  (adder-example t nil)
  (adder-example "foo" "bar"))

;;; main.el ends here
