#!/usr/bin/env -S emacs -l ert -f ert-run-tests-batch-and-exit -Q --script
;;; -*- lexical-binding: t -*-

;;; rsb-simplify-boolexp.el --- Simplification methods implementation.

;; Edit load-path to make dependencies usable from here.
;; This is necessary for using 'require on libraries that
;; aren't in a 'load-path member.

;; Grant access to current directory content:
(add-to-list 'load-path
			 (file-name-directory
			  (file-truename load-file-name)))

;; Grant access to ../utils content:
(add-to-list 'load-path
			 (file-name-concat
			  (file-name-parent-directory
			   (file-name-directory
				(file-truename load-file-name)))
			  "utils"))

;; Requirements:
(require 'ert)

(require 'rsb-conjunctive-normal-form)
(require 'rsb-disjunctive-normal-form)

;;; Constants:
(defconst +rsb-QMC-number-of-boolvar-limit+ 15
  "Toggles QMC simplification off beyond a certain number of boolvars.

The Quine McCluskey method complexity grows exponentially and can get
really expensive.")

;;; Code
;; Tools:
(defun rsb-insert-literal-in-literals (literal literals)
  "Return t or LITERALS completed with the insertion of LITERAL.

LITERALS remains ordered by LITERAL's symbol name.
LITERAL can be a boolvar or a notexp.
If the complement of LITERAL is already in LITERALS, t is returned."
  (let ((complement (if (rsb-notexpp literal)
						(cadr literal)
					  (list 'not literal)))
		(literal-name (symbol-name (if (rsb-notexpp literal)
									   (cadr literal)
									 literal))))
	(named-let rec ((literals-head (car literals))
					(literals-tail (cdr literals)))
	  (if literals-head
		  ;; This prunes redundant literals in a clause.
		  (if (equal literals-head literal)
			  (cons literals-head literals-tail)
			;; This prunes clauses that have both a literal and its complement.
			(if (equal literals-head complement)
				t
			  (let ((literals-head-name (symbol-name (if (rsb-notexpp literals-head)
														 (cadr literals-head)
													   literals-head))))
				(if (string< literal-name literals-head-name)
					(cons literal
						  (cons literals-head
								literals-tail))
				  (let ((rec-result (rec (car literals-tail)
										 (cdr literals-tail))))
					(if (equal rec-result t)
						t
					  (cons literals-head rec-result)))))))
		(list literal)))))

(defun rsb-merge-literal-lists (&rest lists-to-merge)
  "Return merged elements of LISTS-TO-MERGE.

If both a literal and its complement are present in the result, return t."
  (if (member t lists-to-merge)
	  t
	(named-let loop-on-lists ((lists-head (car lists-to-merge))
							  (lists-tail (cdr lists-to-merge))
							  (result ()))
	  (if (equal result t)
		  t
		(if lists-head
			(loop-on-lists (car lists-tail)
						   (cdr lists-tail)						   
						   (named-let loop-on-lists-head
							   ((lists-head-head (car lists-head))
								(lists-head-tail (cdr lists-head))
								(result result))
							 (if lists-head-head
								 (let ((new-result (rsb-insert-literal-in-literals
													lists-head-head
													result)))
								   (if (equal new-result t)
									   t
									 (loop-on-lists-head (car lists-head-tail)
														 (cdr lists-head-tail)
														 new-result)))
							   result)))
		  result)))))

(defun rsb-prune-duplicates (list)
  "Prune duplicate elements of LIST."
  (named-let rec ((head (car list))
				  (tail (cdr list))
				  (result ()))
	(if head
		(rec (car tail)
			 (cdr tail)
			 (if (member head result)
				 result
			   (append result
					   (list head))))
	  result)))

;; Reminder:
;; A DNF is a sum (OR) of products (AND)
;; A CNF is a product of sums.
;; In both cases, if a inner clause (AND for DNF, OR for CNF) contains
;; Both a literal and its complement, it can be ignored.
(defun rsb-CNF-to-list-of-literal-lists (CNFexp)
  "Return the list of literal lists CNFEXP is made of.

If it's neither t or nil, it should return a non-empty list.
If CNFEXP is the boolval t, we return nil (the corresponding list of literals
lists).
If CNFEXP is the boolval nil, we return t."
  (if (rsb-boolvalp CNFexp)
	  (not CNFexp)
	(cl-labels ((orexp-to-literal-list (orexp)
				  (if (rsb-orexpp orexp)
					  (rsb-merge-literal-lists (orexp-to-literal-list (cadr orexp))
											   (orexp-to-literal-list (caddr orexp)))
					;; If orexp isn't an orexp, it's a literal (complemented or not)
					(list orexp)))
				(andexp-to-list-of-literal-lists (andexp)
				  (if (rsb-andexpp andexp)
					  ;; This filters out tautologies.
					  (seq-filter
					   (lambda (literal-list) (not (equal literal-list t)))
					   (append (andexp-to-list-of-literal-lists (cadr andexp))
							   (andexp-to-list-of-literal-lists (caddr andexp))))
					(list (orexp-to-literal-list andexp)))))
	  ;; This will filter out duplicate sums.
	  (rsb-prune-duplicates (andexp-to-list-of-literal-lists CNFexp)))))

(defun rsb-DNF-to-list-of-literal-lists (DNFexp)
  "Return the list of literals lists DNFEXP is made of.

If DNFEXP is a boolval (t or nil), it's returned directly.
If it's neither t or nil, it should return a non-empty list."
  (if (rsb-boolvalp DNFexp)
	  DNFexp
	(cl-labels ((andexp-to-literal-list (andexp)
				  (if (rsb-andexpp andexp)
					  (rsb-merge-literal-lists (andexp-to-literal-list (cadr andexp))
											   (andexp-to-literal-list (caddr andexp)))
					;; If andexp isn't an andexp, it's a literal (complemented or not)
					(list andexp)))
				(orexp-to-list-of-literal-lists (orexp)
				  (if (rsb-orexpp orexp)
					  ;; This filters out contradictions.
					  (seq-filter
					   (lambda (literal-list) (not (equal literal-list t)))
					   (append (orexp-to-list-of-literal-lists (cadr orexp))
							   (orexp-to-list-of-literal-lists (caddr orexp))))
					(list (andexp-to-literal-list orexp)))))
	  ;; This will filter out duplicate products.
	  (rsb-prune-duplicates (orexp-to-list-of-literal-lists DNFexp)))))

(defun rsb-is-subsumed-by-p (list1 list2)
  "Return non-nil if LIST1 is subsumed by LIST2, nil otherwise."
  (not (seq-filter (lambda (e) (not (member e list1)))
				   list2)))

(defun rsb-prune-subsumptions (literal-lists)
  "Filter out subsumptions in LITERAL-LISTS."
  (named-let rec ((literal-lists-head (car literal-lists))
				  (literal-lists-tail (cdr literal-lists))
				  (result ()))
	(if literal-lists-head
		(rec (car literal-lists-tail)
			 (cdr literal-lists-tail)
			 (if (seq-filter (lambda (l) (rsb-is-subsumed-by-p literal-lists-head l)))
				 result
			   (append result (list literal-lists-head))))
	  result)))

(defun apply-unit-propagation (literal-lists)
  ""
  (cl-labels ((unit-clause-p (clause)
				(length= clause 1))
			  (filter-unit-clauses (literal-lists)
				(seq-filter #'unit-clause-p literal-lists))
			  (prune-empty (literal-lists)
				(seq-filter #'identity literal-lists))
			  (make-complement (literal)
				(if (rsb-notexpp literal)
					(cadr literal)
				  (list 'not literal)))
			  (make-complements (unit-clauses)
				(mapcar #'make-complement unit-clauses))
			  (prune-complements-from-clause (clause complements)
				(seq-filter (lambda (e) (not (member e complements)))
							clause))
			  (prune-complements (literal-lists complements)
				(mapcar
				 (lambda (c) (prune-complements-from-clause c complements))
				 literal-lists))
			  (prune-subsumed (literal-lists unit-clauses)
				(seq-filter (lambda (clause)
							  (or (length= 1 clause)
								  (null (seq-filter
										 (lambda (unit)
										   (rsb-is-subsumed-by-p clause unit))
										 unit-clauses))))
							literal-lists)))
	(named-let rec ((literal-lists literal-lists))
	  (let* ((unit-clauses (filter-unit-clauses literal-lists))
			 (complements (make-complements unit-clauses))
			 (new-literal-lists
			  (prune-empty
			   (prune-complements
				(prune-subsumed literal-lists
								unit-clauses)
				complements))))
		(if (equal new-literal-lists
				   literal-lists)
			literal-lists
		  (rec new-literal-lists))))))

(defun rsb-prune-clauses-entailed-by-rest (literal-lists)
  ""
  )
  
(defun rsb-simplify-list-of-literal-lists-from-CNF (literal-lists)
  ""
  (if (or (equal literal-lists t)
		  (equal literal-lists nil))
	  literal-lists
	(rsb-prune-subsumption
	 literal-lists)))


(defun rsb-simplify-list-of-literal-lists-from-DNF (literal-lists)
  ""
  (if (or (equal literal-lists t)
		  (equal literal-lists nil))
	  literal-lists
	literal-lists))

;; An empty list of literal lists should result:
;; - in t for a CNF.
;; - in nil for a DNF.
(defun rsb-list-of-literal-lists-to-CNF (literal-lists)
  "Convert LITERAL-LIST back to a CNF."
  (if (equal literal-lists t)
	  nil
	(if (equal literal-lists nil)
		t
	  (cl-labels ((literal-list-to-orexp (literals)
					(named-let rec ((literals-head (car literals))
									(literals-tail (cdr literals)))
					  (if literals-tail
						  (list 'or
								literals-head
								(rec (car literals-tail)
									 (cdr literals-tail)))
						literals-head))))
		(named-let rec ((literal-lists-head (car literal-lists))
						(literal-lists-tail (cdr literal-lists)))
		  (if literal-lists-tail
			  (list 'and
					(literal-list-to-orexp literal-lists-head)
					(rec (car literal-lists-tail)
						 (cdr literal-lists-tail)))
			(literal-list-to-orexp literal-lists-head)))))))

(defun rsb-list-of-literal-lists-to-DNF (literal-lists)
  "Convert LITERAL-LISTS back to a DNF."
  (if literal-lists
	  (if (equal literal-lists t)
		  t
		(cl-labels ((literal-list-to-andexp (literals)
					  (named-let rec ((literals-head (car literals))
									  (literals-tail (cdr literals)))
						(if literals-tail
							(list 'and
								  literals-head
								  (rec (car literals-tail)
									   (cdr literals-tail)))
						  literals-head))))
		  (named-let rec ((literal-lists-head (car literal-lists))
						  (literal-lists-tail (cdr literal-lists)))
			(if literal-lists-tail
				(list 'or
					  (literal-list-to-andexp literal-lists-head)
					  (rec (car literal-lists-tail)
						   (cdr literal-lists-tail)))
			  (literal-list-to-andexp literal-lists-head)) )))))

(defun rsb-simply-simplified-CNFexp (boolexp)
  "Apply simple simplification strategies to BOOLEXP under its CNF form."
  (rsb-list-of-literal-lists-to-CNF
   (rsb-simplify-list-of-literal-lists-from-CNF
	(rsb-CNF-to-list-of-literal-lists (CNFexp boolexp)))))

(defun rsb-simply-simplified-DNFexp (boolexp)
  "Apply simple simplification strategies to BOOLEXP under its DNF form."
  (rsb-list-of-literal-lists-to-DNF
   (rsb-simplify-list-of-literal-lists-from-DNF
	(rsb-DNF-to-list-of-literal-lists (DNFexp boolexp)))))

;; Quine McCluskey implementation
(defun rsb-QMC-simplified-CNFexp (boolexp)
  "Apply QMC on BOOLEXP. Return it as a minimum CNF boolexp.

It therefore applies the QMC through maxterms and returns a product of sums."
  boolexp)

(defun rsb-QMC-simplified-DNFexp (boolexp)
  "Apply QMC on BOOLEXP. Return it as a minimum DNF boolexp.

It therefore applies the QMC through minterms and returns a sum of products."
  boolexp)

;; Wrap all the above up
(defun rsb-simplified-CNFexp (boolexp)
  "Return a simplified equivalent CNF of BOOLEXP."
  (let ((simply-simplified-CNFexp boolexp))
	(if (length> (rsb-vars-from-boolexp simply-simplified-CNFexp)
				 +rsb-QMC-number-of-boolvar-limit+)
		simply-simplified-boolexp
	  (rsb-QMC-simplified-CNFexp simply-simplified-boolexp))))

(defun rsb-simplified-DNFexp (boolexp)
  "Return a simplified equivalent DNF of BOOLEXP."
  (let ((simply-simplified-DNFexp boolexp))
	(if (length> (rsb-vars-from-boolexp simply-simplified-DNFexp)
				 +rsb-QMC-number-of-boolvar-limit+)
		simply-simplified-boolexp
	  (rsb-QMC-simplified-DNFexp simply-simplified-boolexp))))

(defun rsb-simplified-conjunctive-normal-form (formula)
  "Return simplified CNF equivalent to FORMULA."
  (rsb-boolexp-to-formula (rsb-simplified-CNFexp (rsb-formula-to-boolexp boolexp))))

(defun rsb-simplified-disjunctive-normal-form (formula)
  "Return simplified DNF equivalent to FORMULA."
  (rsb-boolexp-to-formula (rsb-simplified-DNFexp (rsb-formula-to-boolexp boolexp))))

;;; Tests:
;; Tools:
(ert-deftest rsb-insert-literal-in-literals ()
  (let ((cases '(((A ()) (A))
				 ((A (A)) (A))
				 ((A (B)) (A B))
				 ((B (A)) (A B))
				 ((A ((not A))) t)
				 (((not A) (A)) t)
				 ((B ((not A) (not C))) ((not A) B (not C)))
				 ((B ((not A) (not B) (not C))) t))))
	(dolist (case cases)
	  (let ((args (nth 0 case))
			(exp (nth 1 case)))
		(should (equal (apply #'rsb-insert-literal-in-literals args)
					   exp))))))

(ert-deftest rsb-merge-literal-lists ()
  (let ((cases '(((() ()) nil)
				 (((A) ()) (A))
				 (((A) (A)) (A))
				 (((A) (B)) (A B))
				 (((A B) (C D)) (A B C D))
				 ((((not A) ())) ((not A)))
				 ((((not A) A) ()) t)
				 ((((not A) (not B)) ()) ((not A) (not B))))))
	(dolist (case cases)
	  (let ((args (nth 0 case))
			(exp (nth 1 case)))
		(should (equal (apply #'rsb-merge-literal-lists args)
					   exp))))))

;; Simple simplification tests:
(ert-deftest rsb-CNF-to-list-of-literal-lists ()
  (let ((cases '(("0" t)
				 ("1" nil)
				 ("A" ((A)))
				 ("A!" (((not A))))
				 ("AB|" ((A B)))
				 ("AB&" ((A) (B)))
				 ("AA|" ((A)))
				 ("AA&" ((A)))
				 ("AB|AB|&" ((A B)))
				 ("AB!|C!D|EF|&&" ((A (not B))
								   ((not C) D)
								   (E F))))))
	(dolist (case cases)
	  (let ((boolexp (rsb-formula-to-boolexp (nth 0 case)))
			(exp (nth 1 case)))
		(let ((result (rsb-CNF-to-list-of-literal-lists boolexp)))
		  (should (equal (rsb-CNF-to-list-of-literal-lists boolexp)
						 exp)))))))

(ert-deftest rsb-DNF-to-list-of-literal-lists ()
  (let ((cases '(("0" nil)
				 ("1" t)
				 ("A" ((A)))
				 ("A!" (((not A))))
				 ("AB|" ((A) (B)))
				 ("AB&" ((A B)))
				 ("AA|" ((A)))
				 ("AA&" ((A)))
				 ("AB&AB&|" ((A B)))
				 ("AB!&C!D&EF&||" ((A (not B))
								   ((not C) D)
								   (E F))))))
	(dolist (case cases)
	  (let ((boolexp (rsb-formula-to-boolexp (nth 0 case)))
			(exp (nth 1 case)))
		(should (equal (rsb-DNF-to-list-of-literal-lists boolexp)
					   exp))))))

(ert-deftest rsb-simply-simplified-CNFexp ()
  (let ((cases
		 '(
		   ;; Checking that boolvals are handled
		   ("0" "0")
		   ("1" "1")
		   ;; Simple cases
		   ("A" "A")
		   ("A!" "A!")
		   ("AB|" "AB|")
		   ("AB&" "AB&")
		   ("AB^" "AB|A!B!|&")
		   ("AB>" "A!B|")
		   ("AB=" "AB!|A!B|&")
		   ;; Redundant literals simplification
		   ("AA|" "A")
		   ("A!A!|" "A!")
		   ("AA|B&" "AB&")
		   ("A!A!|B&" "A!B&")
		   ("AA|A|" "A")
		   ("AA|B|" "AB|")
		   ;; Redundantt product terms simplification
		   ("AA&" "A")
		   ("A!A!&" "A!")
		   ("AA&B&" "AB&")
		   ("A!A!&B&" "A!B&")
		   ("AA&A&" "A")
		   ("AA&B&" "AB&")
		   ;; Eliminating tautological clauses
		   ("AA!|" "1")
		   ("A!A|" "1")
		   ("AA!|B|" "1")
		   ("AA!|B|CD|&" "CD|")
		   ;; Handle subsumption
		   ("ABC||AB|&" "AB")
		   ;; Handling Unit propagation
		   ("AB|A&" "A")		   		; Also subsumption.
		   ("AA!B|&" "AB&")
		   ("AAB|A!C|C!D|&&&" "ACC!D|&&")
		   ;; Removing clause entailed by the other clauses (by the rest of the formula)
		   ;; aka Consensus theorem ?
		   ("AC|BC!|AB|&&" "AC|BC!|&")
		   ;; Constant simplification (already handled by NNFexp)
		   ;; Eliminate Redundant clauses using resolution (the same than removing clause entailed by the other clauses/the rest of the formula)?zy
		   )))
	(dolist (case cases)
	  (let ((formula (nth 0 case))
			(exp (nth 1 case)))
		(should (string= (rsb-boolexp-to-formula
						  (rsb-simply-simplified-CNFexp
						   (rsb-CNFexp
							(rsb-formula-to-boolexp formula))))
						 exp))))))

(ert-deftest rsb-simply-simplified-DNFexp ()
  )

;; QMC implementation tests:
(ert-deftest rsb=QMC-simplified-CNF ()
  )

(ert-deftest rsb-QMC-simplified-DNF ()
  )

;; "Wrap all the above" section tests:
(let ((formulas '( "0"
				   "1"
				   "A"

				   ;; NOT operator.
				   "0!"
				   "1!"
				   "0!!"
				   "1!!"
				   "A!"
				   "A!!"
				   
				   ;; OR operator.
				   "00|"
				   "01|"
				   "10|"
				   "11|"
				   "00|!"
				   "01|!"
				   "10|!"
				   "11|!"
				   "00|!!"
				   "01|!!"
				   "10|!!"
				   "11|!!"
				   "AA|"
				   "AA|!"
				   "AA|!!"
				   "AB|"
				   "AB|!"
				   "AB|!!"
				   "A!B|"
				   "A!B|!"
				   "A!B|!!"
				   "A!!B|"
				   "A!!B|!"
				   "A!!B|!!"
				   "A!B!|"
				   "A!B!|!"
				   "A!B!|!!"
				   "A!!B!|"
				   "A!!B!|!"
				   "A!!B!|!!"
				   "A!B!!|"
				   "A!B!!|!"
				   "A!B!!|!!"
				   "A!!B!!|"
				   "A!!B!!|!"
				   "A!!B!!|!!"

				   ;; AND operator
				   "00&"
				   "01&"
				   "10&"
				   "11&"
				   "00&!"
				   "01&!"
				   "10&!"
				   "11&!"
				   "00&!!"
				   "01&!!"
				   "10&!!"
				   "11&!!"
				   "AA&"
				   "AA&!"
				   "AA&!!"
				   "AB&"
				   "AB&!"
				   "AB&!!"
				   "A!B&"
				   "A!B&!"
				   "A!B&!!"
				   "A!!B&"
				   "A!!B&!"
				   "A!!B&!!"
				   "A!B!&"
				   "A!B!&!"
				   "A!B!&!!"
				   "A!!B!&"
				   "A!!B!&!"
				   "A!!B!&!!"
				   "A!B!!&"
				   "A!B!!&!"
				   "A!B!!&!!"
				   "A!!B!!&"
				   "A!!B!!&!"
				   "A!!B!!&!!"

				   ;; XOR operator
				   "00^"
				   "01^"
				   "10^"
				   "11^"
				   "00^!"
				   "01^!"
				   "10^!"
				   "11^!"
				   "00^!!"
				   "01^!!"
				   "10^!!"
				   "11^!!"
				   "AA^"
				   "AA^!"
				   "AA^!!"
				   "AB^"
				   "AB^!"
				   "AB^!!"
				   "A!B^"
				   "A!B^!"
				   "A!B^!!"
				   "A!!B^"
				   "A!!B^!"
				   "A!!B^!!"
				   "A!B!^"
				   "A!B!^!"
				   "A!B!^!!"
				   "A!!B!^"
				   "A!!B!^!"
				   "A!!B!^!!"
				   "A!B!!^"
				   "A!B!!^!"
				   "A!B!!^!!"
				   "A!!B!!^"
				   "A!!B!!^!"
				   "A!!B!!^!!"

				   ;; IMPLIES operator
				   "00>"
				   "01>"
				   "10>"
				   "11>"
				   "00>!"
				   "01>!"
				   "10>!"
				   "11>!"
				   "00>!!"
				   "01>!!"
				   "10>!!"
				   "11>!!"
				   "AA>"
				   "AA>!"
				   "AA>!!"
				   "AB>"
				   "AB>!"
				   "AB>!!"
				   "A!B>"
				   "A!B>!"
				   "A!B>!!"
				   "A!!B>"
				   "A!!B>!"
				   "A!!B>!!"
				   "A!B!>"
				   "A!B!>!"
				   "A!B!>!!"
				   "A!!B!>"
				   "A!!B!>!"
				   "A!!B!>!!"
				   "A!B!!>"
				   "A!B!!>!"
				   "A!B!!>!!"
				   "A!!B!!>"
				   "A!!B!!>!"
				   "A!!B!!>!!"

				   ;; EQUIVALENT operator
				   "00="
				   "01="
				   "10="
				   "11="
				   "00=!"
				   "01=!"
				   "10=!"
				   "11=!"
				   "00=!!"
				   "01=!!"
				   "10=!!"
				   "11=!!"
				   "AA="
				   "AA=!"
				   "AA=!!"
				   "AB="
				   "AB=!"
				   "AB=!!"
				   "A!B="
				   "A!B=!"
				   "A!B=!!"
				   "A!!B="
				   "A!!B=!"
				   "A!!B=!!"
				   "A!B!="
				   "A!B!=!"
				   "A!B!=!!"
				   "A!!B!="
				   "A!!B!=!"
				   "A!!B!=!!"
				   "A!B!!="
				   "A!B!!=!"
				   "A!B!!=!!"
				   "A!!B!!="
				   "A!!B!!=!"
				   "A!!B!!=!!"

				   ;; More complex examples:
				   "AB!C|&0="
				   "AB!C|&!D&"
				   "AB!!|!C!D&EF^GH>I!J!=&!&|!|")))
  (ert-deftest rsb-simply-simplified-CNFexp-check-CNFexpp-result-and-equivalence ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (result (rsb-simply-simplified-CNF formula)))
		(should (rsb-CNFexpp result))
		(should (rsb-equivalentp result boolexp)))))
  
  (ert-deftest rsn-simply-simplified-DNFexp-check-DNFexpp-result-and-equivalence ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (result (rsb-simply-simplified-DNF boolexp)))
		(should (rsb-DNFexpp result))
		(should (rsb-equivalentp result boolexp)))))

  (ert-deftest rsb-QMC-simplified-CNF-check-CNFexpp-result-and-equivalence ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (result (rsb-QMC-simplified-CNF boolexp)))
		(should (rsb-CNFexpp result))
		(should (rsb-equivalentp result boolexp)))))
  
  (ert-deftest rsb-QMC-simplified-DNF-check-DNFexpp-result-and-equivalence ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (result (rsb-QMC-simplified-DNF boolexp)))
		(should (rsb-DNFexpp result))
		(should (rsb-equivalentp result boolexp)))))
  
  (ert-deftest rsb-simplified-CNFexp ()
	(dolist (formula formulas)
	  (let* ((boolexp (rsb-formula-to-boolexp formula))
			 (result (rsb-simplified-CNFexp boolexp)))
		(should (rsb-CNFexpp result))
		(should (rsb-equivalentp result boolexp)))))

  (ert-deftest rsb-simplified-DNFexp ()
	(dolist (formula formulas)
	  (let ((boolexp (rsb-formula-to-boolexp formula))
			(result (rsb-simplified-DNFexp boolexp)))
		(should (rsb-DNFexpp result))
		(should (rsb-equivalentp result boolexp)))))

  (ert-deftest rsb-simplified-conjunctive-normal-form ()
	(dolist (formula formulas)
	  (let* ((formula-as-boolexp (rsb-formula-to-boolexp formula))
			 (result-formula (rsb-simplified-conjunctive-normal-form formula))
			 (result-as-boolexp (rsb-formula-to-boolexp result-formula)))
		(should (rsb-CNFexpp result-as-boolexp))
		(should (rsb-equivalentp formula-as-boolexp result-as-boolexp)))))
  
  (ert-deftest rsb-simplified-disjunctive-normal-form ()
	(dolist (formula formulas)
	  (let* ((formula-as-boolexp (rsb-formula-to-boolexp formula))
			 (result-formula (rsb-simplified-disjunctive-normal-form formula))
			 (result-as-boolexp (rsb-formula-to-boolexp result-formula)))
		(should (rsb-DNFexpp result-as-boolexp))
		(should (rsb-equivalentp formula-as-boolexp result-as-boolexp))))))

(provide 'rsb-simplify-boolexp)
;;; rsb-simplify-boolexp.el ends here
