#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; set-equal.el --- Equality between two sets without ordering consideration.

;;; Commentary

;; Requirements:
(require 'ert)

;;; Code:
(defun set-equal (set1 set2)
  "Return nil if SET1 and SET2 contain different elements, nil otherwise."
  (and (cl-every #'identity (mapcar (lambda (e) (member e set2)) set1))
	   (cl-every #'identity (mapcar (lambda (e) (member e set1)) set2))
	   (= (length set1)
		  (length set2))))

;;; Tests:
(ert-deftest set-equal ()
  (should (set-equal () ()))
  (should-not (set-equal () '(1)))
  (should-not (set-equal '(1) ()))
  (should (set-equal '(1) '(1)))
  (should (set-equal '(1 2) '(1 2)))
  (should (set-equal '(1 2) '(2 1)))
  (should-not (set-equal '(1 2) '(1 2 3)))
  (should-not (set-equal '(1 2 3) '(1 2)))
  (should (set-equal '(1 2 3) '(1 2 3))))

(provide 'set-equal)
;;; set-equal.el ends here
