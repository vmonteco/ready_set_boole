#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; map.el --- Map two naturals into one float.

;; Requirements:
(require 'ert)

;;; Constants:
(defconst input-natnum-width 16
  "The width of input natural numbers in number of bits")

;;; Code:
(defun map (natnum1 natnum2)
  "Map NATNUM1 and NATNUM2 in a single output float."
  (ldexp
   ;; This logior call will return a natnum encoded on 2*INPUT-NATNUM-WIDTH
   (logior (lsh natnum1 input-natnum-width) natnum2)
   (- (* 2 input-natnum-width))))

(defun unmap (float)
  "Map FLOAT into two natural numbers."
  (let* ((sig-exp (frexp float))
		 (sig (car sig-exp))
		 (exp (cdr sig-exp))
		 (initial-exp (- (* 2 input-natnum-width)))
		 (exponent-to-unmap (- exp initial-exp))
		 (sig-as-natnum (truncate (* sig (expt 2 exponent-to-unmap))))
		 (mask (lognot (lsh (lognot 0) input-natnum-width)))
		 (natnum1 (lsh sig-as-natnum (- input-natnum-width)))
		 (natnum2 (logand sig-as-natnum mask)))
	(list natnum1 natnum2)))

;;; Tests:
(ert-deftest map ()
  (let ((cases `((0 0)
				 (1 1)
				 (42 21)
				 (,(1- (expt 2 input-natnum-width))
				  ,(1- (expt 2 input-natnum-width))))))
	(dolist (case cases)
	  (let ((natnum1 (car case))
			(natnum2 (cadr case)))
		(let ((f (map natnum1 natnum2)))
		  (should (<= 0 f 1))
		  (let ((unmapped (unmap f)))
			(should (equal unmapped
						   (list natnum1 natnum2)))))))))

(ert-deftest unmap ()
  (let ((cases `((0 0)
				 (1 1)
				 (42 21)
				 (,(1- (expt 2 input-natnum-width))
				  ,(1- (expt 2 input-natnum-width))))))
	(dolist (case cases)
	  (let ((f (apply #'map case)))
		(should (equal (unmap f)
					   case))))))

(ert-deftest check-bijection ()
  (should (named-let rec ((natnum1 0)
						  (natnum2 0))
			(if (let ((f (map natnum1 natnum2)))
				  (or (not (<= 0 f 1))
					  (not (equal (list natnum1 natnum2)
								  (unmap f)))))
				nil
			  (if (< natnum1 (1- (expt 2 input-natnum-width)))
				  (if (< natnum2 (1- (expt 2 input-natnum-width)))
					  (rec natnum1 (1+ natnum2))
					(rec (1+ natnum1) 0))
				t)))))

(provide 'map)
;;; map.el ends here

