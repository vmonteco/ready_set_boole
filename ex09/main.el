#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate rsb-set-evaluation.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "utils"))

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'rsb-boolexp)
(require 'rsb-set-evaluation)

;;; Code:
(defun rsb-set-evaluation-example (formula sets)
  "Demonstrate rsb-set-evaluation for FORMULA and SETS."
  (message "The formula %s associated with the sets %s evaluated to: %s"
		   formula
		   sets
		   (condition-case c 
			   (rsb-set-evaluation formula sets)
			 (rsb-vars-and-sets-cardinals-mismatch
			  (let* ((formula (cadr c))
					 (sets (caddr c))
					 (boolexp (rsb-formula-to-boolexp formula))
					 (vars (rsb-vars-from-boolexp boolexp))
					 (number-of-vars (length vars))
					 (number-of-sets (length sets)))
				(format (concat "Number of variables (%s) and number of sets "
								"(%s) do not match")
						number-of-vars number-of-sets)))
			 ((rsb-invalid-boolexp-error
			   rsb-invalid-formula-error)
			  (format "\n%s: %s" (car c) (cdr c))))))

(defun main ()
  "Demonstrate rsb-set-evaluation."
  (if command-line-args-left
	  (condition-case c
		  (cl-labels ((arg-to-numbers-set (arg)
						(if (length> arg 0)
							(mapcar
							 (lambda (e)
							   (unless (rsb-string-match-natnum-p e)
								 (user-error
								  (format (concat "A formula then a list "
												  "of coma-separated "
												  "natural numbers is "
												  "expected, got %s")
												  command-line-args-left)))
							   (string-to-number e))
							 (string-split arg ",")))))
			(let ((formula (car command-line-args-left))
				  (numbers-sets (mapcar #'arg-to-numbers-set
										(cdr command-line-args-left))))
			  (rsb-set-evaluation-example formula numbers-sets)))
		(user-error (message "%s: %s" (car c) (cadr c))))
	(let ((examples '(("0" ())
					  ("1A!A&|" ((1 2 3)))
					  ("A" ((1 2 3)))
					  ("A!" ((1 2 3)))
					  ("A!B!C&|" ((1 2 3)
								   (2 3 4)
								   (3 4 5)))
					  ("AB|" ((1 2 3) (2 3 4)))
					  ("AB&" ((1 2 3) (2 3 4)))
					  ("AB&" ((1 2 3) (2 3 4)))
					  ("AB=" ((1 2 3) (2 3 4)))
					  ("AB=C!C&|" ((1 2 3) (2 3 4) (0 5)))
					  ("AB>" ((1 2 3) (2 3 4)))
					  ("AB>C!C&|" ((1 2 3) (2 3 4) (0 5))))))
	  (dolist (example examples)
		(apply #'rsb-set-evaluation-example example)))))

;;; main.el ends here
