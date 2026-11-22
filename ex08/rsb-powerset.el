#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-powerset.el --- Generate powerset of elements set.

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

;;; Commentary:
;; A powerset B of set A has by itself a size of 2^n where n is the size of A.

;; Requirements:
(require 'ert)

(require 'rsb-set-equal)

(defun rsb-powerset (set)
  "Return powerset of SET."
  (named-let rec ((set-head (car set))
				  (set-tail (cdr set)))
	(if set-head
		(let* ((set-tail-powerset (rec (car set-tail)
									   (cdr set-tail))))
		  (append (mapcar (lambda (e) (cons set-head e))
						  set-tail-powerset)
				  set-tail-powerset))
	  '(()))))

;;; Tests:
(ert-deftest powerset-test ()
  (let ((cases '((() (()))
				 ((A) (() (A)))
				 ((A B) ((A B) (A) (B) ()))
				 ((A B C) ((A B C)
						   (A B) (A C) (B C)
						   (A) (B) (C)
						   ())))))
	(dolist (case cases)
	  (let ((set (car case))
			(exp (cadr case)))
		(should (rsb-set-equal (rsb-powerset set) exp))))))

(provide 'rsb-powerset)
;;; rsb-powerset.el ends here
