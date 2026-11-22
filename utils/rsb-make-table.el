#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-make-table.el --- Print a table

;;; Commentary:
;; Library containing tool functions to create tables.

;; Requirements:
(require 'ert)

;;; Code:
(define-error 'rsb-invalid-table-content
			  "Invalid content for creating a table received")

(defun rsb-make-cell (cons)
  "Make a string representing a cell containing the car of CONS."
  (let ((content (car cons))
		(padding (cdr cons)))
	(format (if (or (null padding)
					(= padding 0))
				"| %s "
			  (format "| %%%ds " padding))
			content)))

(defun rsb-make-line (line)
  "Make a string representing LINE."
  (if line
	  (concat (rsb-make-cell (car line)) (rsb-make-line (cdr line)))
	"|"))

(defun rsb-make-header (header)
  "Make a string representing HEADER."
  (let ((line (rsb-make-line header))
		(subline (concat (mapconcat
						  (lambda (e)
							(format "|-%s-" (make-string (cdr e) ?-)))
						  header)
						 "|")))
	(concat line "\n" subline)))

(defun rsb-get-element-repr-size (elem)
  "Return the length of the string representation of ELEM with %s formatting."
  (length (format "%s" elem)))

(defun rsb-get-first-column-padding (table)
  "Return padding for first column in TABLE."
  (apply #'max (mapcar (lambda (line) (rsb-get-element-repr-size (car line)))
					   table)))

(defun rsb-make-paddings (table)
  "Retrieve paddings from TABLE."
  (if (car table)
	  (let ((first-column-padding (rsb-get-first-column-padding table))
			(rest-of-table (mapcar #'cdr table)))
		(cons first-column-padding (rsb-make-paddings rest-of-table)))))

(defun rsb-make-padded-table-data (table)
  "Convert TABLE in a padded table data set."
  (let ((paddings (rsb-make-paddings table)))
	(named-let rec ((paddings-head (car paddings))
					(paddings-tail (cdr paddings))
					(first-column (mapcar #'car table))
					(rest-of-table (mapcar #'cdr table)))
	  (let ((padded-first-column (mapcar (lambda (elem)
										   (cons elem paddings-head))
										 first-column)))
		;; End condition for make-padded-data-rec
		(if (car rest-of-table)
			(let ((padded-rest-of-table (rec
										 (car paddings-tail)
										 (cdr paddings-tail)
										 (mapcar #'car rest-of-table)
										 (mapcar #'cdr rest-of-table))))
			  ;; Merge here
			  (named-let merge-rec
				  ((first-line-head (car padded-first-column))
				   (first-line-tail (car padded-rest-of-table))
				   (rest-of-lines-heads (cdr padded-first-column))
				   (rest-of-lines-tails (cdr padded-rest-of-table)))
				(if rest-of-lines-heads
					(cons (cons first-line-head first-line-tail)
						  (merge-rec (car rest-of-lines-heads)
									 (car rest-of-lines-tails)
									 (cdr rest-of-lines-heads)
									 (cdr rest-of-lines-tails)))
				  (list (cons first-line-head first-line-tail)))))
		  ;; Else, just return the padded first column.
		  (mapcar #'list padded-first-column))))))

(defun rsb-make-table (table)
  "Make string representing TABLE."
  (unless (and table
			   (length> table 0)
			   (length> (car table) 0))
	(signal 'rsb-invalid-table-content table))
  (unless (apply #'= (mapcar #'length table))
	(signal 'rsb-invalid-table-content table))
  (let* ((padded-data (rsb-make-padded-table-data table))
		 (header (rsb-make-header (car padded-data)))
		 (lines (mapcar #'rsb-make-line (cdr padded-data))))
	(concat header "\n"
			(apply #'concat (mapcar (lambda (e) (concat e "\n")) lines)))))

;;; Tests:
(ert-deftest rsb-make-table-test ()
  (should-error (rsb-make-table ())
				:type 'rsb-invalid-table-content)
  (should-error (rsb-make-table '(()))
				:type 'rsb-invalid-table-content)
  (should-error (rsb-make-table '(() ()))
				:type 'rsb-invalid-table-content)
  (should-error (rsb-make-table '((1) (2 3)))
				:type 'rsb-invalid-table-content)
  (should (equal (rsb-make-table '((1)))
				 (concat "| 1 |\n"
						 "|---|\n")))
  (should (equal (rsb-make-table '((1 2)))
				 (concat "| 1 | 2 |\n"
						 "|---|---|\n")))
  (should (equal (rsb-make-table '((1) (2)))
				 (concat "| 1 |\n"
						 "|---|\n"
						 "| 2 |\n")))
  (should (equal (rsb-make-table '((1 2) (3 4) (5 6)))
				 (concat "| 1 | 2 |\n"
						 "|---|---|\n"
						 "| 3 | 4 |\n"
						 "| 5 | 6 |\n")))
  (should (equal (rsb-make-table '(("apple")
								   ("banana")))
				 (concat "|  apple |\n"
						 "|--------|\n"
						 "| banana |\n"))))

(provide 'rsb-make-table)
;;; rsb-make-table.el ends here
