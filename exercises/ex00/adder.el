#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; adder.el --- Addition function based on bitwise operations.

;;; Commentary:
;; - There's no need to make a distinction between fixnums and bignum
;;   as elisp internals make transition smooth when bit shifting between
;;   both.
;; - Emacs>=30 (named-let)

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

;;; Code:
;; Ripple Carry Adders:
(defun classic-bit-per-bit-ripple-carry-adder (natnum1 natnum2)
  "Return sum of NATNUM1 and NATNUM2."
  ;; Type checking (both numbers must be natural fixnums).
  (unless (and (natnump natnum1) (natnump natnum2))
    (signal 'wrong-type-argument
			(format "Received %s and %s but expecting only natural numbers"
					natnum1 natnum2))) 
  ;; NB: recursion would've been possible with
  ;; adding an optional argument for the carry flag.
  ;; But we only want to check type s once, and the function's
  ;; signature shouldn't have a third optional parameter.
  (named-let adder-rec ((natnum1 natnum1)
						(natnum2 natnum2)
						(cf nil))
    ;; If one of the numbers is 0 (and the carry flag isn't set)
    ;; then we can simply return the other number.
    (if (or (and (nonzerop natnum1) (nonzerop natnum2)) cf)
		;; Computation is still necessary. We set up local variables.
		(let* ((rightshiftednum1 (lsh natnum1 -1))
			   (rightshiftednum2 (lsh natnum2 -1))
			   (bit1 (nonzerop (logand natnum1 1)))
			   (bit2 (nonzerop (logand natnum2 1)))
			   (nextcf (or (and bit1 bit2)
						   (and cf (or bit1 bit2))))
			   (currentresultbit (xor (xor bit1 bit2) cf))
			   (rest (adder-rec rightshiftednum1 rightshiftednum2 nextcf)))
		  ;; Local variable containing left shifting of the rest by 1
		  ;; bit.
		  (let ((leftshiftedrest (lsh rest 1)))
			;; Checking if the current bit is 1.
			(if currentresultbit
				(logior 1 leftshiftedrest)
			  leftshiftedrest)))
      ;; If one is zero and cf is nil, return the non-zero num
      ;; This is the end condition for recursion.
      (if (zerop natnum1) natnum2 natnum1))))

(defun optimized-ripple-carry-adder (natnum1 natnum2)
  "Return sum of NATNUM1 and NATNUM2."
  (unless (and (natnump natnum1)
			   (natnump natnum2))
    (signal 'wrong-type-argument
			(format "Received %s and %s but expecting only natural numbers"
					natnum1 natnum2)))
  (named-let adder-rec
      ((a (max natnum1 natnum2))
       (b (min natnum1 natnum2)))
    (if (zerop b)
		a
      (adder-rec (logxor a b)
				 (lsh (logand a b) 1)))))


(defun carry-lookahead-adder (natnum1 natnum2)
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
	(cl-labels ((compute-generate-and-propagate (shift)
				  ;; This condition is the end condition for recursion.
				  ;; We just check the size of groups against the overall
				  ;; size of operands.
				  (if (> (lsh natnum1-or-natnum2 (- shift)) 0)
					  ;; If we need to go deeper, we do the recursive call and
					  ;; bind its returned values to several local variables.
					  (cl-destructuring-bind ( generate
											   propagate
											   group-width)
						  (compute-generate-and-propagate (lsh shift 1))
						;; This mask is for avoiding the lower bits to get "neutralized".
						(let ((lower-bits-mask (lognot (lsh (lognot 0) group-width))))
						  ;; Return
						  (list (logior (logand (lsh generate group-width)
												propagate)
										generate)
								(logand (logior (lsh propagate group-width) lower-bits-mask)
										propagate)
								(lsh group-width 1))))
					;; Initial (deepest) return
					(list natnum1-and-natnum2 ; Initial generate
						  natnum1-xor-natnum2 ; Initial propagate
						  1))))				  ; Initial shift
	  (cl-destructuring-bind ( generate
							   propagate
							   group-width)
		  (compute-generate-and-propagate 1)
		(logxor natnum1-xor-natnum2 (lsh generate 1))))))


;; Adder function.
(defun adder (natnum1 natnum2)
  "Wrapper around some adder to add NATNUM1 and NATNUM2."
  (carry-lookahead-adder natnum1 natnum2))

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

(make-adder-tests classic-bit-per-bit-ripple-carry-adder)
(make-adder-tests optimized-ripple-carry-adder)
(make-adder-tests carry-lookahead-adder)
(make-adder-tests adder)

;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`

(provide 'adder)

;;; adder.el ends here
