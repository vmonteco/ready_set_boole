#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el is a test program made to demonstrate that adder works.

;; Edit load-path to make adder.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

(require 'adder)

(defun adder-example (natfixnum-1 natfixnum-2)
  "adder-example is meant to demonstrate adder with the provided parameters"
  (message (format "Calling adder with parameters %s and %s resulted in %s."
				   natfixnum-1 natfixnum-2 (adder natfixnum-1 natfixnum-2))))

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
