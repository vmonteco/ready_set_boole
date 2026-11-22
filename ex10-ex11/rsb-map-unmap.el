#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-map-unmap.el --- Map two naturals into one float and vice-versa.

;; Requirements:
(require 'ert)

;;; Constants:
(defconst +rsb-input-natnum-width+ 16
  "The width of input natural numbers in number of bits")

;;; Code:
(defun rsb-fit-natnum-p (n)
  "Return nil if N isn't a natnum in the right range, non-nil otherwise."
  (and (natnump n)
	   (< n (expt 2 +rsb-input-natnum-width+))))

(defun rsb-map (natnum1 natnum2)
  "Map NATNUM1 and NATNUM2 in a single output float."
  (unless (and (rsb-fit-natnum-p natnum1)
			   (rsb-fit-natnum-p natnum2))
	(signal 'range-error
			(format "Expecting 2 natnums between 0 and %s, got %s and %s."
					(1- (expt 2 +rsb-input-natnum-width+))
					natnum1
					natnum2)))
  (ldexp
   ;; This logior call will return a natnum encoded on 2*INPUT-NATNUM-WIDTH
   (logior (lsh natnum1 +rsb-input-natnum-width+) natnum2)
   (- (* 2 +rsb-input-natnum-width+))))

(defun rsb-unmap (float)
  "Map FLOAT into two natural numbers."
  (unless (and (<= 0 float)
			   (< float 1))
	(signal 'range-error
			(format "rsb-unmap expects a float in [0; 1[ (got %s)."
					float)))
  (let* ((sig-exp (frexp float))
		 (sig (car sig-exp))
		 (exp (cdr sig-exp))
		 (initial-exp (- (* 2 +rsb-input-natnum-width+)))
		 (exponent-to-unmap (- exp initial-exp))
		 (sig-as-f (* sig (expt 2 exponent-to-unmap)))
		 (sig-as-natnum (truncate sig-as-f)))
	(unless (and (zerop (- sig-as-f sig-as-natnum))
				 (<= sig-as-f (expt 2 (* 2 +rsb-input-natnum-width+))))
	  (signal 'range-error
			  (format (concat "rsb-unmap expects a float with a mantissa "
							  "not larger than %s bits, got %s.")
					  (* 2 +rsb-input-natnum-width+)
					  float)))
	(let* ((mask (lognot (lsh (lognot 0) +rsb-input-natnum-width+)))
		   (natnum1 (lsh sig-as-natnum (- +rsb-input-natnum-width+)))
		   (natnum2 (logand sig-as-natnum mask)))
	  (list natnum1 natnum2))))

;;; Tests:
(ert-deftest rsb-map ()
  (let ((cases `((0 0)
				 (1 1)
				 (42 21)
				 (,(1- (expt 2 +rsb-input-natnum-width+))
				  ,(1- (expt 2 +rsb-input-natnum-width+))))))
	(dolist (case cases)
	  (let ((natnum1 (car case))
			(natnum2 (cadr case)))
		(let ((f (rsb-map natnum1 natnum2)))
		  (should (<= 0 f 1))
		  (let ((unmapped (rsb-unmap f)))
			(should (equal unmapped
						   (list natnum1 natnum2))))))))
  (should-error (rsb-map (expt 2 +rsb-input-natnum-width+) 0)
				:type 'range-error) 
  (should-error (rsb-map 0 (expt 2 +rsb-input-natnum-width+))
				:type 'range-error))

(ert-deftest rsb-unmap ()
  (let ((cases `((0 0)
				 (1 1)
				 (42 21)
				 (,(1- (expt 2 +rsb-input-natnum-width+))
				  ,(1- (expt 2 +rsb-input-natnum-width+))))))
	(dolist (case cases)
	  (let ((f (apply #'rsb-map case)))
		(should (equal (rsb-unmap f)
					   case)))))
  (should-error (rsb-unmap (ldexp
							(expt 2 (* 2 +rsb-input-natnum-width+))
							(- (* 2 +rsb-input-natnum-width+))))
				:type 'range-error)
  (should-error (rsb-unmap (ldexp
							(expt 2 (* 2 +rsb-input-natnum-width+))
							0))
				:type 'range-error)
  (should-error (rsb-unmap (ldexp
							(1- (expt 2 (1+ (* 2 +rsb-input-natnum-width+))))
							(- (* 2 +rsb-input-natnum-width+))))
				:type 'range-error)
  (should-error (rsb-unmap (ldexp
							(1- (expt 2 (1+ (* 2 +rsb-input-natnum-width+))))
							0))
				:type 'range-error)
  (should-error (rsb-unmap (ldexp
							(1- (expt 2 (1+ (* 2 +rsb-input-natnum-width+))))
							(- (* 2 +rsb-input-natnum-width+))))
				:type 'range-error)
  (should-error (rsb-unmap (ldexp
							(1- (expt 2 (1+ (* 2 +rsb-input-natnum-width+))))
							(- (1+ (* 2 +rsb-input-natnum-width+)))))
				:type 'range-error)
  (should-error (rsb-unmap -0.00001) :type 'range-error))

(ert-deftest check-bijection ()
  (should (named-let rec ((natnum1 0)
						  (natnum2 0))
			(if (let ((f (rsb-map natnum1 natnum2)))
				  (or (not (<= 0 f 1))
					  (not (equal (list natnum1 natnum2)
								  (rsb-unmap f)))
					  (not (equal (rsb-map natnum1 natnum2)
								  f))))
				nil
			  (if (< natnum1 (1- (expt 2 +rsb-input-natnum-width+)))
				  (if (< natnum2 (1- (expt 2 +rsb-input-natnum-width+)))
					  (rec natnum1 (1+ natnum2))
					(rec (1+ natnum1) 0))
				t)))))

(provide 'rsb-map-unmap)
;;; rsb-map-unmap.el ends here
