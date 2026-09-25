#!/usr/bin/env -S emacs -l ert -f foo -Q --script
;;; -*- lexical-binding: t -*-
#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script

;; #!/usr/bin/env nix-shell
;; ;;; -*- lexical-binding: t -*-
;; #! nix-shell -i "emacs -l ert -f ert-run-tests-batch-and-exit -Q --script" --pure
;; #! nix-shell -p emacs
;; #! nix-shell -I nixpkgs=https://github.com/NixOS/nixpkgs/archive/a0374025a863d007d98e3297f6aa46cc3141c2f0.tar.gz

;;; complexity-analysis.el --- A complexity analysis tool.
;; Requirements:
(require 'ert)

;;; Commentary:
;;

;;; Code:
(defun augment-sexp (body time-alist)
  ""
  ;; This body will appear in a context where there will be a local
  ;; `report' variable.
  (if (listp body)
	  (let* ((association (assoc (car body) time-alist))
			 (key (car association))
			 (val (cdr association))
			 (augmented-subbody `(,(car body) ,@(mapcar #'augment-sexp (cdr body)))))
		(if association
			`(let ((global-time (plist-get (plist-get report :time-complexity) :global))
				   (specific-time (cdr (assoc key (plist-get (plist-get report :time-complexity) :specific)))))
			   (setf (plist-get (plist-get report :time-complexity) :global)
					 (+ global-time val))	; Increment global time.
			   (setf (cdr (assoc key (plist-get (plist-get report :time-complexity) :specific)))
					 (1+ specific-time))	; Increment specific func occurences.
			   ,augmented-subbody) ; Insert body with augmented elements.
		  augmented-subbody))))

(defun provided-args-from-arglist (arglist)
  (if arglist
	  (if (member (car arglist) '(&optional &rest))
		  (provided-args-from-arglist arglist)
		(cons (car arglist) (provided-args-from-arglist (cdr arglist))))))

;; This is inspired by defun source code.
(defmacro defun-with-complexity-analysis
	( name
	  arglist
	  input-length-function
	  space-complexity-function
	  time-alist
	  &rest body)
  "An overlay of defun with complexity-analysis tools.
NAME, ARGLIST and BODY will be passed to an inner defun
after modification.
INPUT-LENGTH-FUNCTION will be the body of a lambda expecting
the unmodified ARGLIST.
and returning the input size as ` natnum.
SPACE-COMPLEXITY-FUNCTION .
TIME-TABLE .
The augmented function will return a list with the initial result
as the first element, and the report as the second element."
  `(defun ,name
	   ,arglist
	 ,@(let* ((parse (byte-run--parse-body body t))
			  (docstring (nth 0 parse))
			  (declare-form (nth 1 parse))
			  (interactive-form (nth 2 parse))
			  (body (nth 3 parse))
			  (warnings (nth 4 parse)))  ;; I don't know what to do with this.
		 (list docstring
			   declare-form
			   interactive-form
			   `(let* ((report ( :input-length (funcall input-size-function
														,@(provided-args-from-arglist arglist))
								 :time-complexity ( :global 0
													:specific ,(mapcar (lambda (e) (cons (car e) 0)) time-alist))
								 :space-complexity ()))
					   (result ,(augment-sexp body time-alist)))
				  ;; Elisp doesn't exactly return several values.
				  ;; cl-values is basically an alias to list.
				  (message "Report:\n%s" report)
				  (cl-values result report))))))

;;; Tests:

(defun-with-complexity-analysis foo ()
								(lambda () 0)
								nil
								(list (cons 'message 1))
								(message "foo"))

(foo)

(provide 'complexity-analysis)

;;; complexity-analysis.el ends here
