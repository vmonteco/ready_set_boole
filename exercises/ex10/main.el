#!/usr/bin/env -S emacs -f main -Q --script
;;; -*- lexical-binding: t -*-

;;; main.el --- Demonstrate map function.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory (file-truename load-file-name)))

;; Requirements:
(require 'map)

;;; Code
(defun map-example (natnum1 natnum2)
  "Demonstrate map for NATNUM1 and NATNUM2."
  (let ((f (map natnum1 natnum2)))
	(message "(map %s %s) resulted in %s."
			 natnum1 natnum2 f)
	(let* ((sig-exp (frexp f))
		   (sig (car sig-exp))
		   (exp (car sig-exp)))
	  (message (concvat "Map's result is a float with a significant of %s and "
						"a binary exponent of %s.")
			   sig
			   exp)
	  (message (concat "To turn that significant back into the natural number "
					   "we initially fed to map, we can left shift it by "
					   "the difference between the exponent returned by frexp "
					   "(%s) and the initial exponent that natnum was shifted "
					   "by at the float creation (%s), which is %s.")
			   exp
			   (- (* 2 input-natnum-width))
			   (- exp (- (* 2 input-natnum-width))))
	  (message (concat "We therefore should multiply the significant by 2**%s, "
					   "and then turn it back into a natural number (as lsh "
					   "doesn't accept floats). The result is %s.")
			   (- exp (- (* 2 input-natnum-width)))
			   (truncate (* sig (expt 2 (- exp (- (* 2 input-natnum-width)))))))
	  (let* ((n (truncate (* sig (expt 2 (- exp (- (* 2 input-natnum-width)))))))
			 (num1 (lsh n (- input-natnum-width)))
			 (num2 (logand n (lognot (lsh (lognot 0) input-natnum-width)))))
		(message (concat "From there, we can retrieve our previously encoded "
						 "natural numbers by \"splitting\" the binary "
						 "representation of that natural number in half, and "
						 "right shifting the left halft by %s bits, and "
						 "retrieving the right one by applying a logical and "
						 "with a mask of %s bits. The resulting natural "
						 "numbers are %s and %s.")
				 num1 num2)))))

(defun main ()
  ""
  (if (length> command-line-args-left 0)
	  (progn
		(unless (length= command-line-args-left 2)
		  (error "Expecting 2 arguments."))
		(let ((natnum1 (string-to-number (nth 0 command-line-args-left)))
			  (natnum2 (string-to-number (nth 1 command-line-args-left))))
		  (map-example natnum1 natnum2)))
	(map-example 42 21)))

;;; main.el ends here
