#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz


;; #! nix-shell --quiet

;;; main.el --- A main program to demonstrate adder.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Add current directory (grants access to content of current directory):
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requiring adder.el:
(require 'adder)

;;; Code:
;;; Commentary:
;; Adder is supposed to signal a wrong-type-argument error if it doesn't
;; receive a natural number.

(defun adder-example (a b)
  "Demonstrate adder with parameters A and B."
  (message
   (format "Calling adder with parameters %s and %s resulted in: %s."
	   a
	   b
	   (condition-case var
	       (adder a b)
	     (wrong-type-argument (format "%s: %s" (car var) (cdr var)))))))

(defun main ()
  "Run all the adder examples."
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
