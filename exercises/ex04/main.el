#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -f main -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; main.el --- Demonstrate print-truth-table.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'print-truth-table)

;;; Code:
(defun print-truth-table-example (formula)
  "Demonstrate eval-formula on FORMULA."
  (message (format "For the formula %s, print-truth-table output is:\n"
				   formula))
  (condition-case var
	  (print-truth-table formula)
	('invalid-formula-error (message (format "%s: %s" (car var) (cdr var))))))

(defun main ()
  "Without argument, main will provide some examples.  \
With arguments it will loop over argument and successively treat them."
  (if (length> command-line-args-left 0)
	  (named-let main-rec ((args command-line-args-left))
		(if args
			(let ((head (car args))
				  (tail (cdr args)))
			  (progn (print-truth-table-example head)
					 (main-rec tail)))))
	(progn
	  (print-truth-table-example "0")
	  (print-truth-table-example "1")
	  (print-truth-table-example "A")
	  (print-truth-table-example "B")
	  (print-truth-table-example "A!")
	  (print-truth-table-example "AB|")
	  (print-truth-table-example "AB&")
	  (print-truth-table-example "AB^")
	  (print-truth-table-example "AB>")
	  (print-truth-table-example "AB=")
	  (print-truth-table-example "AB=C|")
	  (print-truth-table-example "")
	  (print-truth-table-example "AB")
	  (print-truth-table-example "!")
	  (print-truth-table-example "^")
	  (print-truth-table-example "A^")
	  (print-truth-table-example "a")
	  (print-truth-table-example "."))))

(provide 'main)

;;; main.el ends here
