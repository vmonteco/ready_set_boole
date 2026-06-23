#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; main.el --- A main program to demonstrate gray-code.

;; Edit load-path to make gray-code.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

;; Requiring gray-code.el:
(require 'gray-code)

;;; Code:
(defun gray-code-example (a e)
  "Demonstrate function gray-code.  \
A is the integer to pass to gray-code.  \
E is the expected return value."
  (message
   (format "Calling gray-code with %s results in: %s (exp: %s)."
		   a
		   (gray-code a)
		   e)))

(defun main ()
  (gray-code-example 0 0)
  (gray-code-example 1 1)
  (gray-code-example 2 3)
  (gray-code-example 3 2)
  (gray-code-example 4 6)
  (gray-code-example 5 7)
  (gray-code-example 6 5)
  (gray-code-example 7 4)
  (gray-code-example 8 12)
  (gray-code-example 9 13)
  (gray-code-example 10 15)
  (gray-code-example 11 14)
  (gray-code-example 12 10)
  (gray-code-example 13 11)
  (gray-code-example 14 9)
  (gray-code-example 15 8))

;;; main.el ends here
