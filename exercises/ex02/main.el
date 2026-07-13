#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; main.el --- A main program to demonstrate gray-code.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "utils"))

;; Requiring gray-code.el:
(require 'gray-code)
(require 'tools)

;;; Code:
(defun gray-code-example (a e)
  "Demonstrate function gray-code.  \
A is the integer to pass to gray-code.  \
E is the expected return value."
  (let* ((a-binstr (natnum-to-binstr a))
		 (a-graycode (gray-code a))
		 (a-graycode-binstr (natnum-to-binstr a-graycode))
		 (e-binstr (natnum-to-binstr e)))
	(message
	 (format "Calling gray-code with %s (%s) results in: %s (%s) (exp: %s (%s))."
			 a
			 a-binstr
			 a-graycode
			 a-graycode-binstr
			 e
			 e-binstr))))

(defun main ()
  "Running demo examples."
  (gray-code-example #b00000 #b00000)
  (gray-code-example #b00001 #b00001)
  (gray-code-example #b00010 #b00011)
  (gray-code-example #b00011 #b00010)
  (gray-code-example #b00100 #b00110)
  (gray-code-example #b00101 #b00111)
  (gray-code-example #b00110 #b00101)
  (gray-code-example #b00111 #b00100)
  (gray-code-example #b01000 #b01100)
  (gray-code-example #b01001 #b01101)
  (gray-code-example #b01010 #b01111)
  (gray-code-example #b01011 #b01110)
  (gray-code-example #b01100 #b01010)
  (gray-code-example #b01101 #b01011)
  (gray-code-example #b01110 #b01001)
  (gray-code-example #b01111 #b01000)
  (gray-code-example #b10000 #b11000)
  (gray-code-example #b10001 #b11001)
  (gray-code-example #b10010 #b11011)
  (gray-code-example #b10011 #b11010)
  (gray-code-example #b10100 #b11110)
  (gray-code-example #b10101 #b11111)
  (gray-code-example #b10110 #b11101)
  (gray-code-example #b10111 #b11100)
  (gray-code-example #b11000 #b10100)
  (gray-code-example #b11001 #b10101)
  (gray-code-example #b11010 #b10111)
  (gray-code-example #b11011 #b10110)
  (gray-code-example #b11100 #b10010)
  (gray-code-example #b11101 #b10011)
  (gray-code-example #b11110 #b10001)
  (gray-code-example #b11111 #b10000))

;;; main.el ends here
