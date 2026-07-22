#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; powerset.el --- Generate powerset of elements set.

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
(require 'set-equal)

(defun powerset (set)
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
  (should (set-equal (powerset ()) '(())))
  (should (set-equal (powerset '(A)) '(() (A))))
  (should (set-equal (powerset '(A B))
					 '(() (B) (A) (A B))))
  (should (set-equal (powerset '(A B C))
					 '(() (C) (B) (B C) (A) (A C) (A B) (A B C)))))

(provide 'powerset)
;;; powerset.el ends here
