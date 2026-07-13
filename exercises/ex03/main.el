#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; main.el --- Demonstrate eval-formula.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'eval-formula)

;;; Code:
(defun eval-formula-example (formula)
  "Demonstrate eval-formula on FORMULA."
  (message
   (format "Formula <%s> evaluates to <%s>."
		   formula
		   (condition-case var
			   (eval-formula formula)
			 ('invalid-formula-error (format "%s: %s" (car var) (cdr var)))))))

(defun main ()
  "Run demo examples."
  (if (length> command-line-args-left 0)
	  (named-let main-rec ((args command-line-args-left))
		(if args
			(let ((head (car args))
				  (tail (cdr args)))
			  (progn (eval-formula-example head)
					 (main-rec tail)))))
	(progn
	  (eval-formula-example "0")
	  (eval-formula-example "1")
	  (eval-formula-example "0!")
	  (eval-formula-example "1!")
	  (eval-formula-example "00|")
	  (eval-formula-example "01|")
	  (eval-formula-example "10|")
	  (eval-formula-example "11|")
	  (eval-formula-example "00&")
	  (eval-formula-example "01&")
	  (eval-formula-example "10&")
	  (eval-formula-example "11&")
	  (eval-formula-example "00^")
	  (eval-formula-example "01^")
	  (eval-formula-example "10^")
	  (eval-formula-example "11^")
	  (eval-formula-example "00>")
	  (eval-formula-example "01>")
	  (eval-formula-example "10>")
	  (eval-formula-example "11>")
	  (eval-formula-example "00=")
	  (eval-formula-example "01=")
	  (eval-formula-example "10=")
	  (eval-formula-example "11=")
	  (eval-formula-example "010&&")
	  (eval-formula-example "010&|")
	  (eval-formula-example "010||")
	  (eval-formula-example "")
	  (eval-formula-example "a")
	  (eval-formula-example "!")
	  (eval-formula-example "00")
	  (eval-formula-example "0^")
	  (eval-formula-example "^")
	  (eval-formula-example "00^00^"))))

(provide 'main)

;;; main.el ends here
