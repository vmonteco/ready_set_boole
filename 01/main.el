#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el is a test program made to demonstrate that multiplier works.

;; Edit load-path to make adder.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

(require 'multiplier)

(defun multiplier-example (natfixnum-1 natfixnum-2)
  "multiplier-example is meant to demonstrate adder with the provided\
 parameters"
  (message (format
			"Calling multiplier with parameters %s and %s resulted in %s."
			natfixnum-1 natfixnum-2 (multiplier natfixnum-1 natfixnum-2))))

(defun main ()
  (multiplier-example 0 0)
  (multiplier-example 0 1)
  (multiplier-example 1 0)
  (multiplier-example 1 1)
  (multiplier-example 42 21)
  (multiplier-example most-positive-fixnum 0)
  (multiplier-example 0 most-positive-fixnum)
  (multiplier-example most-positive-fixnum 1)
  (multiplier-example 1 most-positive-fixnum)
  (multiplier-example most-positive-fixnum )
  (multiplier-example 2 most-positive-fixnum)
  (multiplier-example (/ most-positive-fixnum 2) 2)
  (multiplier-example 2 (/ most-positive-fixnum 2))
  (multiplier-example -1 0)
  (multiplier-example 0 -1)
  (multiplier-example t nil)
  (multiplier-example "foo" "bar"))
