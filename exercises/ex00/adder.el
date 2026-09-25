#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; adder.el --- Addition function based on bitwise operations.

;;; Commentary:
;; - There's no need to make a distinction between fixnums and bignum
;;   as elisp internals make transition smooth when bit shifting between
;;   both.
;; - The CLA space and time complexity is O(log2(n)).
;; - My implementation is dichotomic (2 adder groups per steps).
;; - Reminder on the logics:
;;   - For any group.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "utils"))

;; Requirements:
(require 'ert)
(require 'cl-macs)
(require 'tools)

(defun adder (natnum1 natnum2)
  "Carry Lookahead Adder (CLA) implementation."
  (unless (and (natnump natnum1)
			   (natnump natnum2))
	(signal 'wrong-type-argument
			(format "Received %s and %s but expecting only natural numbers"
					natnum1 natnum2)))
  ;; These values will be used later, we just compute them once here.
  (let ((natnum1-and-natnum2 (logand natnum1 natnum2))
		(natnum1-or-natnum2 (logior natnum1 natnum2))
		(natnum1-xor-natnum2 (logxor natnum1 natnum2)))
	;; Basically a local recursive function
	(cl-labels ((compute-generate-and-propagate (depth)
				  ;; This condition is the end condition for recursion.
				  ;; We just check the number of steps against the overall
				  ;; size of operands.
				  ;; If 2 ^ depth >= (natnum1 OR nagnum2), then we had
				  ;; enough steps to cover carry propagation and generation.
				  (if (> (lsh natnum1-or-natnum2 (- depth)) 0)
					  ;; If we need to go deeper, we do the recursive call and
					  ;; bind its returned values to several local variables.
					  (cl-destructuring-bind ( generate
											   propagate
											   group-width)
						  (compute-generate-and-propagate (lsh depth 1))
						;; This mask is for avoiding the lower bits to get
						;; "neutralized".
						(let ((lower-bits-mask
							   (lognot (lsh (lognot 0) group-width))))
						  ;; The returned list of values
						  (list
						   ;; Generate
						   (logior (logand (lsh generate group-width)
										   propagate)
								   generate)
						   ;; Propagate
						   (logand (logior (lsh propagate group-width)
										   lower-bits-mask)
								   propagate)
						   ;; Group width
						   (lsh group-width 1))))
					;; Initial (deepest) returned list of values
					(list natnum1-and-natnum2 ; Initial generate
						  natnum1-xor-natnum2 ; Initial propagate
						  1))))				  ; Initial group width
	  (cl-destructuring-bind ( generate
							   propagate
							   group-width)
		  (compute-generate-and-propagate 1)
		(logxor natnum1-xor-natnum2 (lsh generate 1))))))


;;; Tests:
(defmacro make-adder-tests (adder)
  "Generate tests for ADDER."
  `(cl-macrolet ((should-equal (op1 op2)
				   `(should (= (,',adder ,op1 ,op2) ,(+ op1 op2))))
				 (should-signal-wrong-type-argument
				   (op1 op2)
				   `(should-error (,',adder ,op1 ,op2)
								  :type 'wrong-type-argument)))
	 (ert-deftest ,(intern (format "%s-tests" (symbol-name adder))) ()
	   ,(format "Tests for the adder %s." (symbol-name adder))
		 (should-signal-wrong-type-argument -1 0)
		 (should-signal-wrong-type-argument 0 -1)
		 (should-equal 0 0)
		 (should-equal 1 0)
		 (should-equal 0 1)
		 (should-equal 1 1)
		 (should-equal 42 0)
		 (should-equal 0 42)
		 (should-equal 20 22)
		 (should-equal 42 21)
		 (should-equal ,most-positive-fixnum 0)
		 (should-equal 0 ,most-positive-fixnum)
		 (should-equal ,(1- most-positive-fixnum) 1)
		 (should-equal 1 ,(1- most-positive-fixnum))
		 (should-equal ,(1+ most-positive-fixnum) 1)
		 (should-equal 1 ,(1+ most-positive-fixnum))
		 (should-equal ,most-positive-fixnum 1)
		 (should-equal 1 ,most-positive-fixnum)
		 (should-equal ,most-positive-fixnum ,most-positive-fixnum))))

(make-adder-tests adder)

;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`

(provide 'adder)

;;; adder.el ends here
