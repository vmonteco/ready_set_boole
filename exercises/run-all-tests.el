#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; run-all-tests.el --- run all the tests from the project for quick check.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; To grant access to every relevant subdirectory:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex00"))

(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex01"))

(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex02"))

(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex03"))

(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex04"))

(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-truename load-file-name))
			  "ex05"))

;; ex00
(require 'adder)

;; ex01
(require 'multiplier)

;; ex03
(require 'gray-code)

;; ex04
(require 'print-truth-table)

;; ex05
(require 'negation-normal-form)

;;; run-all-tests.el ends here
