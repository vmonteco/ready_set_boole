#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-multiplier.el --- Multiplication function based on bitwise operations.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to ../ex00 content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "ex00"))

;;; Commentary:
;; We just reuse previously made adder for our multiplier.
;; But we need the operands to have a fixed width for constant complexity.

;; Requirements:
(require 'ert)

(require 'rsb-adder)

;;; Code:
;; Multiplier function:
(defun rsb-multiplier (fixnum1 fixnum2)
  "Return product of FIXNUM1 and FIXNUM2."
  ;; Checking arguments types.
  (unless (and (and (fixnump fixnum1) (fixnump fixnum2))
			   (and (natnump fixnum1) (natnump fixnum2)))
	(signal 'wrong-type-argument
			(list fixnum1 fixnum2)))
  ;; We only check FIXNUM1 once because if it's not 0 at the start,
  ;; it never will be after during recursion (it will be left-shifted).
  ;; We will "loop" over FIXNUM2's successive right-shifted values.
  ;; On each step we will (on the relevant cases) add the value of FIXNUM1.
  (if (rsb-nonzerop fixnum1)
	  (named-let rec ((fixnum1 fixnum1)
					  (fixnum2 fixnum2)
					  (product 0))
		(if (zerop fixnum2)
			product
		  (rec (lsh fixnum1 1)
			   (lsh fixnum2 -1)
			   (if (zerop (logand fixnum2 1))
				   product
				 (rsb-adder product fixnum1)))))
	0))

;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l multiplier.el -f ert-run-tests-batch-and-exit`
(ert-deftest rsb-multiplier ()
  (let ((cases `((0 0)
				 (0 1)
				 (1 0)
				 (1 1)
				 (42 0)
				 (0 42)
				 (42 1)
				 (1 42)
				 (,most-positive-fixnum 0)
				 (0 ,most-positive-fixnum)
				 (,most-positive-fixnum 1)
				 (1 ,most-positive-fixnum)
				 (,most-positive-fixnum 2)
				 (2 ,most-positive-fixnum)
				 (,most-positive-fixnum ,most-positive-fixnum)))
		(error-cases '((1 ,(1+ most-positive-fixnum))
					   (,(1+ most-positive-fixnum) 1)
					   (0 -1)
					   (-1 0)
					   (t nil)
					   ("foo" "bar"))))
	(dolist (case cases)
	  (let ((fixnum1 (nth 0 case))
			(fixnum2 (nth 1 case)))
		(should (= (rsb-multiplier fixnum1 fixnum2)
				   (* fixnum1 fixnum2)))))
	(dolist (error-case error-cases)
	  (should-error (apply #'rsb-multiplier error-case)
					:type 'wrong-type-argument))))

(provide 'rsb-multiplier)
;;; rsb-multiplier.el ends here
