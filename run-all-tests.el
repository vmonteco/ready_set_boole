#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; run-all-tests.el --- run all the tests from the project for quick check.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; To grant access to every relevant subdirectory:
(let ((subdirs '("ex00"
				 "ex01"
				 "ex02"
				 "ex03"
				 "ex04"
				 "ex05"
				 "ex06"
				 "ex07"
				 "ex08"
				 "ex09"
				 "ex10-ex11"
				 "utils"))
	  (current-dir
	   (file-name-parent-directory
		(file-truename load-file-name))))
  (dolist (subdir subdirs)
	(add-to-list 'load-path (file-name-concat current-dir subdir))))

;; ex00
(require 'rsb-adder)

;; ex01
(require 'rsb-multiplier)

;; ex03
(require 'rsb-gray-code)

;; ex04
(require 'rsb-print-truth-table)

;; ex05
(require 'rsb-negation-normal-form)

;; ex06
(require 'rsb-conjunctive-normal-form)

;; ex07
(require 'rsb-SAT)

;; ex08
(require 'rsb-powerset)

;; ex09
(require 'rsb-set-evaluation)

;; ex10
(require 'rsb-map-unmap)

;; utils
(require 'rsb-boolexp)
(require 'rsb-check-functions-generators)
(require 'rsb-equivalent-boolexps-p)
(require 'rsb-make-table)
(require 'rsb-map-over-binary-lexical)
(require 'rsb-remove-duplicates)
(require 'rsb-set-equal)
(require 'rsb-tautological-boolexp-p)
(require 'rsb-tools)
(require 'rsb-vars-from-boolexps)

;;; run-all-tests.el ends here
