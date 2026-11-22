#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-set-equal.el --- Set equality (same elements, no order consideration)

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content (utils):
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;;; Commentary

;; Requirements:
(require 'rsb-tools)
(require 'ert)

;;; Code:
(defun rsb-set-equal (set1 set2)
  "Return nil if SET1 and SET2 contain different elements, nil otherwise."
  (and (cl-every #'identity (mapcar (lambda (e) (member e set2)) set1))
	   (cl-every #'identity (mapcar (lambda (e) (member e set1)) set2))
	   (= (length set1)
		  (length set2))))

;;; Tests:
(ert-deftest rsb-set-equal ()
  (let ((cases '((() () t)
				 (() (1) nil)
				 ((1) (1) t)
				 ((1 2) (1 2) t)
				 ((1 2) (2 1) t)
				 ((1 2) (1 2 3) nil)
				 ((1 2 3) (1 2 3) t)
				 ((1 3 2) (3 1 2) t))))
	(dolist (case cases)
	  (let ((set1 (nth 0 case))
			(set2 (nth 1 case))
			(expected (nth 2 case)))
		(should (rsb-logical= (rsb-set-equal set1 set2)
							  expected))))))

(provide 'rsb-set-equal)
;;; rsb-set-equal.el ends here
