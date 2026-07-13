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

;; Grant access to ../utils/ content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory (file-truename load-file-name)))
			  "utils"))

;; Requirements:
(require 'ert)							; tests framework
(require 'tools)

;;; Code:
(defun getcf (bit1 bit2 cf)
  "Get new carry flag after binary sum of BIT1 and BIT2 given CF."
  (or (and bit1 bit2)
	  (and cf (or bit1 bit2))))

(defun getresbit (bit1 bit2 cf)
  "Get state of bit after binary sum of BIT1 and BIT2 given CF."
  (xor (xor bit1 bit2) cf))

;; Adder function.
(defun adder (natnum1 natnum2)
  "Return sum of NATNUM1 and NATNUM2."
  ;; Type checking (both numbers must be natural fixnums).
  (unless (and (natnump natnum1) (natnump natnum2))
	(signal 'wrong-type-argument
			(format "Received %s and %s but expecting only natural numbers"
					natnum1 natnum2)))
  ;; NB: recursion would've been possible with
  ;; adding an optional argument for the carry flag.
  ;; But we only want to check types once, and the function's
  ;; signature shouldn't have a third optional parameter.
  (named-let adder-rec ((natnum1 natnum1)
						(natnum2 natnum2)
						(cf nil))
	;; Checking if computing can be done in a simpler way:
	;; If one of the numbers is 0 (and the carry flag isn't set)
	;; then we can simply return the other number.
	(if (or (and (nonzerop natnum1) (nonzerop natnum2)) cf)
	    ;; Computation is still necessary. We set up local variables.
	    (let* ((rightshiftednum1 (lsh natnum1 -1))
			   (rightshiftednum2 (lsh natnum2 -1))
			   (bit1 (nonzerop (logand natnum1 1)))
			   (bit2 (nonzerop (logand natnum2 1)))
			   (nextcf (getcf bit1 bit2 cf))
			   (currentresultbit (getresbit bit1 bit2 cf))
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

;;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`
(ert-deftest getcf-test ()
  (should-not (getcf nil nil nil))
  (should-not (getcf nil nil t))
  (should-not (getcf nil t nil))
  (should (getcf nil t t))
  (should-not (getcf t nil nil))
  (should (getcf t nil t))
  (should (getcf t t nil))
  (should (getcf t t t)))

(ert-deftest getresbit-test ()
  (should-not (getresbit nil nil nil))
  (should (getresbit nil nil t))
  (should (getresbit nil t nil))
  (should-not (getresbit nil t t))
  (should (getresbit t nil nil))
  (should-not (getresbit t nil t))
  (should-not (getresbit t t nil))
  (should (getresbit t t t)))

(ert-deftest adder-test ()
  (should (= (adder 0 0) 0))
  (should (= (adder 1 0) 1))
  (should (= (adder 0 1) 1))
  (should (= (adder 1 1) 2))
  (should (= (adder 42 0) 42))
  (should (= (adder 0 42) 42))
  (should (= (adder 42 21) 63))
  (should (= (adder most-positive-fixnum 0) most-positive-fixnum))
  (should (= (adder 0 most-positive-fixnum) most-positive-fixnum))
  (should (= (adder (- most-positive-fixnum 1) 1) most-positive-fixnum))
  (should (= (adder 1 (- most-positive-fixnum 1)) most-positive-fixnum))
  (should (= (adder 1 most-positive-fixnum) (+ most-positive-fixnum 1)))
  (should (= (adder most-positive-fixnum 1) (+ most-positive-fixnum 1)))
  (should (= (adder most-positive-fixnum 123456789)
			 (+ most-positive-fixnum 123456789)))
  (should-error (adder 0 -1) :type 'wrong-type-argument)
  (should-error (adder -1 0) :type 'wrong-type-argument))

(provide 'adder)

;;; adder.el ends here
