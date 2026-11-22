#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-adder.el --- Addition function based on bitwise operations.

;;; Commentary:
;; - There's no need to make a distinction between fixnums and bignum
;;   as elisp internals make transition smooth when bit shifting between
;;   both.
;; - The CLA space and time complexity is O(log2(n)).
;; - My implementation is dichotomic (2 adder groups per steps).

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

;; Requirements:
(require 'ert)

(require 'rsb-tools)

(defun rsb-adder (natnum1 natnum2)
  "Carry Lookahead Adder (CLA) implementation."
  (unless (and (natnump natnum1)
			   (natnump natnum2))
	(signal 'wrong-type-argument (list natnum1 natnum2)))
  ;; These values will be used later, we just compute them once here.
  (let ((natnum1-and-natnum2 (logand natnum1 natnum2))
		(natnum1-or-natnum2 (logior natnum1 natnum2))
		(natnum1-xor-natnum2 (logxor natnum1 natnum2)))
	(named-let rec ((carry natnum1-and-natnum2)
					(propagate natnum1-xor-natnum2)
					(group-width 1))
	  ;; End condition: if the group width covers at least both operands.
	  (if (> (lsh natnum1-or-natnum2 (- group-width)) 0)
		  (rec
		   ;; Carry iteration:
		   (logior (logand (lsh carry group-width)
						   propagate)
				   carry)
		   ;; Propagate iterations:
		   (logand (logior (lsh propagate group-width)
						   ;; lower bits mask to avoid lower bits to get
						   ;; "neutralized" by the logand.
						   (lognot (lsh (lognot 0) group-width)))
				   propagate)
		   ;; Group-width iterations:
		   (lsh group-width 1))
		;; Value at the end of recursion:
		(logxor natnum1-xor-natnum2 (lsh carry 1))))))

;;; Tests:
(ert-deftest rsb-adder ()
  (should-error (rsb-adder -1 0) :type 'wrong-type-argument)
  (should-error (rsb-adder 0 -1) :type 'wrong-type-argument)
  (let ((cases `((0 0)
				 (1 0)
				 (0 1)
				 (1 1)
				 (42 0)
				 (0 42)
				 (20 22)
				 (42 21)
				 (,most-positive-fixnum 0)
				 (0 ,most-positive-fixnum)
				 (,(1- most-positive-fixnum) 1)
				 (1 ,(1- most-positive-fixnum))
				 (,(1+ most-positive-fixnum) 1)
				 (1 ,(1+ most-positive-fixnum))
				 (,most-positive-fixnum 1)
				 (1 ,most-positive-fixnum)
				 (,most-positive-fixnum ,most-positive-fixnum))))
	(dolist (case cases)
	  (let ((natnum1 (nth 0 case))
			(natnum2 (nth 1 case)))
		(should (equal (rsb-adder natnum1 natnum2)
					   (+ natnum1 natnum2)))))))

(provide 'rsb-adder)
;;; rsb-adder.el ends here
