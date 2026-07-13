#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; main.el --- A main program to demonstrate multiplier.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requiring multiplier.el:
(require 'multiplier)

;;; Code:
;;; Commentary:
;; multiplier is supposed to signal a wrong-type-argument error if it doesn't
;; receive a natural number.

(defun multiplier-example (a b)
  "Demonstrate mutliplier with operands A and B."
  (message
   (format "Calling multiplier with parameters %s and %s resulted in: %s."
		   a
		   b
		   (condition-case var
			   (multiplier a b)
			 (wrong-type-argument (format "%s: %s" (car var) (cdr var)))))))

(defun main ()
  "Run all the examples for the defense."
  (multiplier-example 0 0)
  (multiplier-example 0 1)
  (multiplier-example 1 0)
  (multiplier-example 1 1)
  (multiplier-example 42 0)
  (multiplier-example 0 42)
  (multiplier-example 42 21)
  (multiplier-example most-positive-fixnum 0)
  (multiplier-example 0 most-positive-fixnum)
  (multiplier-example most-positive-fixnum 1)
  (multiplier-example 1 most-positive-fixnum)
  (multiplier-example 2 most-positive-fixnum)
  (multiplier-example most-positive-fixnum 2)
  (multiplier-example most-positive-fixnum most-positive-fixnum)
  (multiplier-example -1 0)
  (multiplier-example 0 -1)
  (multiplier-example t nil)
  (multiplier-example "foo" "bar"))

;;; main.el ends here
