#!/usr/bin/env -S emacs -f main --script
;;; -*- lexical-binding: t -*-
;;; main.el --- Demonstrate eval-formula.

;; Edit load-path to make eval-formula.el usable from here.
(add-to-list 'load-path (file-name-directory (file-truename load-file-name)))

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
  (eval-formula-example "00^00^"))

(provide 'main)

;;; main.el ends here
