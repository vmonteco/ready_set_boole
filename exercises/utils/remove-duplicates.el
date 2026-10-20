#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; remove-duplicates.el --- Remove duplicate elements from list.

;; Edit load-path to make-dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Requirements:
(require 'ert)
(require 'set-equal)

;;; Code
(defun remove-duplicates (list)
  "Return LIST stripped from its duplicate elements."
  (if list
	  (if (member (car list) (cdr list))
		  (remove-duplicates (cdr list))
		(cons (car list) (remove-duplicates (cdr list))))))

;;; Tests:
(ert-deftest remove-duplicates ()
  (should (set-equal (remove-duplicates ()) ()))
  (should (set-equal (remove-duplicates '(1 2 3)) '(1 2 3)))
  (should (set-equal (remove-duplicates '(1 1)) '(1)))
  (should (set-equal (remove-duplicates '(1 2 2 3)) '(1 2 3)))
  (should (set-equal (remove-duplicates '(1 2 3 1 2 3 4 5 6))
					 '(1 2 3 4 5 6))))

(provide 'remove-duplicates)
;;; remove-duplicates.el ends here

