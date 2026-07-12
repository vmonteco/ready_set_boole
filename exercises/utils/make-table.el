#!/usr/bin/env nix-shell
;;; -*- lexical-binding: t -*-
#! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
#! nix-shell -p emacs
#! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; make-table.el --- Print a table

;;; Commentary:
;; Library containing tool functions to create tables.

;; Requirements:
(require 'ert)

;;; Code:
(define-error 'invalid-table-content
			  "Invalid content for creating a table received")

(defun make-cell (cons)
  "Make a string representing a cell containing the car of CONS."
  (let ((content (car cons))
		(padding (cdr cons)))
	(format (if (or (null padding)
					(= padding 0))
				"| %s "
			  (format "| %%%ds " padding))
			content)))

(defun make-line (line)
  "Make a string representing LINE."
  (if line
	  (concat (make-cell (car line)) (make-line (cdr line)))
	"|"))

(defun make-header (header)
  "Make a string representing HEADER."
  (let ((line (make-line header))
		(subline (concat (mapconcat
						  (lambda (e) (format "|-%s-" (make-string (cdr e) ?-)))
						  header)
						 "|")))
	(concat line "\n" subline)))

(defun get-element-repr-size (elem)
  "Return the length of the string representation of ELEM with %s formatting."
  (length (format "%s" elem)))

(defun get-first-column-padding (table)
  "Return padding for first column in TABLE."
  (apply #'max (mapcar (lambda (line) (get-element-repr-size (car line)))
					   table)))

(defun make-paddings (table)
  "Retrieve paddings from TABLE."
  (if (car table)
	  (let ((first-column-padding (get-first-column-padding table))
			(rest-of-table (mapcar #'cdr table)))
		(cons first-column-padding (make-paddings rest-of-table)))))

(defun make-padded-table-data (table)
  "Convert TABLE in a padded table data set."
  (let ((paddings (make-paddings table)))
	(named-let make-padded-table-data-rec ((paddings-head (car paddings))
										   (paddings-tail (cdr paddings))
										   (first-column (mapcar #'car table))
										   (rest-of-table (mapcar #'cdr table)))
	  (let ((padded-first-column (mapcar (lambda (elem)
										   (cons elem paddings-head))
										 first-column)))
		;; End condition for make-padded-data-rec
		(if (car rest-of-table)
			(let ((padded-rest-of-table (make-padded-table-data-rec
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

(defun make-table (table)
  "Make string representing TABLE."
  (unless (and table
			   (length> table 0)
			   (length> (car table) 0))
	(signal 'invalid-table-content table))
  (unless (apply #'= (mapcar #'length table))
	(signal 'invalid-table-content table))
  (let* ((padded-data (make-padded-table-data table))
		 (header (make-header (car padded-data)))
		 (lines (mapcar #'make-line (cdr padded-data))))
	(concat header "\n"
			(apply #'concat (mapcar (lambda (e) (concat e "\n")) lines)))))

;;; Tests:
(ert-deftest make-table-test ()
  (should-error (make-table ())
				:type 'invalid-table-content)
  (should-error (make-table '(()))
				:type 'invalid-table-content)
  (should-error (make-table '(() ()))
				:type 'invalid-table-content)
  (should-error (make-table '((1) (2 3)))
				:type 'invalid-table-content)
  (should (equal (make-table '((1))) "| 1 |\n|---|\n"))
  (should (equal (make-table '((1 2))) "| 1 | 2 |\n|---|---|\n"))
  (should (equal (make-table '((1) (2))) "| 1 |\n|---|\n| 2 |\n"))
  (should (equal (make-table '((1 2) (3 4) (5 6)))
				 "| 1 | 2 |\n|---|---|\n| 3 | 4 |\n| 5 | 6 |\n"))
  (should (equal (make-table '(("apple") ("banana")))
				 "|  apple |\n|--------|\n| banana |\n")))


(provide 'make-table)

;;; make-table.el ends here

