#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el --- Demonstrate print-truth-table.

;; Edit load-path to make print-truth-table.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'print-truth-table)

;;; Code:
(defun print-truth-table-example (formula)
  "Demonstrate eval-formula on FORMULA."
  (message "For the formula formula <%s>, print-truth-table output is:\n")
  (condition-case var
	  (print-truth-table formula)
	('invalid-formula-error (message (format "%s: %s" (car var) (cdr var))))))

(defun main ()
  (print-truth-table-example "A")
  (print-truth-table-example "B")
  (print-truth-table-example "A!")
  (print-truth-table-example "AB|")
  (print-truth-table-example "AB&")
  (print-truth-table-example "AB^")
  (print-truth-table-example "AB>")
  (print-truth-table-example "AB=")
  (print-truth-table-example "")
  (print-truth-table-example "AB")
  (print-truth-table-example "!")
  (print-truth-table-example "^")
  (print-truth-table-example "A^")
  (print-truth-table-example "a")
  (print-truth-table-example "."))

(provide 'main)

;;; main.el ends here
