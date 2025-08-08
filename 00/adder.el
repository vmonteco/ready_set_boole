#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit --script
;;; -*- lexical-binding: t -*-
;;; adder takes two natural fixnums and returns their sum if it is a fixnum,
;;; nil otherwise. Returns nil if any of the parameters isn't a natural fixnum.

;; Emacs-lisp Recursion Testing
(require 'ert)

;; Tool functions:
(defun nonzerop (number)
  "nonzerop is the negation of zerop"
  (not (zerop number)))

(defun carryflagp (bit1t bit2t carryflag)
  "carryflagp computes the next carry-flag when computing the sum of two bits\
 and a previous carryflag. It expects 3 boolean parameters and returns a\
 boolean. It will return t if and only if at least two parameters are t.\
 nil otherwise."
  (or (and bit1t bit2t)
	  (and carryflag (or bit1t bit2t))))

(defun currentbittp (bit1t bit2t carryflag)
  "currentbittp computes the value of the sum of two bits and a carry flag.\
 It expects 3 boolean parameters and returns a boolean. It will return t if\
 and only if the number of t parameters is odd. nil otherwise."
  (xor (xor bit1t bit2t) carryflag))

;; Adder function:
(defun adder (natfixnum-1 natfixnum-2)
  "adder is a simple addition function based on bitwise operations.\
 It expects two natural fixnums as parameters and returns the sum\
 if it's a fixnum or nil if it's a bignum. It also returns nil if one\
 of the parameters isn't a natural fixnum."
  ;; Checking arguments types.
  (if (and (fixnump natfixnum-1)
		   (natnump natfixnum-1)
		   (fixnump natfixnum-2)
		   (natnump natfixnum-2))
	  ;; If neither is zero, we compute.
	  (if (and (nonzerop natfixnum-1) (nonzerop natfixnum-2))
		  ;; We use a named-let for recursion.
		  (named-let adder-rec ((carryflag nil) (mask 1))
			;; We set a few local variables in that let.
			(let* ((currentbit1 (nonzerop (logand mask natfixnum-1)))
				   (currentbit2 (nonzerop (logand mask natfixnum-2)))
				   (nextmask (lsh mask 1))
				   (nextcarryflag (carryflagp currentbit1 currentbit2 carryflag))
				   (currentbit (currentbittp currentbit1 currentbit2 carryflag)))
			  ;; The mask becoming a bignum is the end condition.
			  (if (fixnump nextmask)
				  ;; Still bits to process.
				  (let ((rest (adder-rec nextcarryflag nextmask)))
					(if currentbit (logior rest mask) rest))
				;; Last bit to process.
				(if nextcarryflag nil (if currentbit mask 0)))))
		;; If one of the arguments is zero, return to the other one.
		(if (zerop natfixnum-1)
			natfixnum-2
		  natfixnum-1))
	;; In case of type error, return nil.
	nil))

;; Tests:
;; The current tests can be run by simply executing this script.
;; But it can also be run from the shell with the following command:
;; `emacs -batch -l ert -l adder.el -f ert-run-tests-batch-and-exit`
(ert-deftest nonzerop-test ()
  (should (nonzerop 1))
  (should (not (nonzerop 0))))

(ert-deftest carryflagp-test ()
  (should (not (carryflagp nil nil nil)))
  (should (not (carryflagp nil nil t)))
  (should (not (carryflagp nil t nil)))
  (should (carryflagp nil t t))
  (should (not (carryflagp t nil nil)))
  (should (carryflagp t nil t))
  (should (carryflagp t t nil))
  (should (carryflagp t t t)))

(ert-deftest currentbittp-test ()
  (should (not (currentbittp nil nil nil)))
  (should (currentbittp nil nil t))
  (should (currentbittp nil t nil))
  (should (not (currentbittp nil t t)))
  (should (currentbittp t nil nil))
  (should (not (currentbittp t nil t)))
  (should (not (currentbittp t t nil)))
  (should (currentbittp t t t)))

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
  (should (null (adder 0 -1)))
  (should (null (adder -1 0)))
  (should (null (adder 1 most-positive-fixnum)))
  (should (null (adder most-positive-fixnum 1))))

(provide 'adder)
