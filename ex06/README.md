[<<< Exercise 05 - Negation Normal Form](../ex05) --- [Index](..) --- [Exercise 07 - SAT >>>](../ex07)

---

# Exercise 06 - Conjunctive Normal Form:

A boolean expresion under its [_Conjunctive Normal Form_ (CNF)](https://en.wikipedia.org/wiki/Conjunctive_normal_form) is a NNF (Only $\lnot$, $\lor$ and $\land$ operators, and in which a $\lnot$ operator can only apply to a boolean variable, see [the previous exercise](../ex05)) in which no $\lor$ contains a $\land$ expression as one of its operands.

For instance, this is a CNF:

$$(A \lor B) \land (C \lor D)$$

And this isn't:

$$(A \land B) \lor (C \land D)$$

Converting a boolean expression to one of its CNF is basically converting it to an NNF first, and then distributing all it's disjunctions ($\lor$) downward through its conjunctions ($\land$).

## Distributivity of $\lor$

$$(A \land B) \lor (C \land D) \iff (A \lor (C \land D)) \land (B \lor (C \land D)) \iff (A \lor C) \land (A \lor D) \land (B \lor C) \land (B \lor D)$$

## Simplification
### Karnaugh tables and their limitations
[Karnaugh tables](https://en.wikipedia.org/wiki/Karnaugh_map) are a nice visual tool to manually simplify boolean expressions and check simplified expressions.

But they have two main limitations:
- As said, they're a _visual_ tool. Unadapted for automated use.
- They're limited to a certain number of variables (for more than 4 variable, you need to use several Karnaugh tables).

### Two main approaches still remain for this implementation:
#### Applying "simple" simplification strategies
**NB:** This isn't an exhaustive list.

**NB2:** For this part, simplification is easier when turning the CNF in a list of literal lists (the outer list is the conjonction, the inner lists are the disjunctions).

##### 1- Pruning duplicate literals in a sum
###### Examples:
$$A \lor A \iff A$$
$$(A \lor A \lor B) \land C \iff (A \lor B) \land C$$

This part is handled in [the function `insert-literal-in-literals` from `simplify-boolexp.el`](./rsb-simplify-boolexp.el#L52).

##### 2- Pruning tautological sums
$$True \land (A \lor B) \iff A \lor B$$

In a CNF, a tautological sum is a sum that contains the complement of at least one of its own literals.

Therefore it can be applied this way:

$$(A \lor \lnot A \lor B) \land (C \lor D) \iff C \lor D$$

Because a product of sums is equivalent to the product of this product with $True$, if no product term remains after the application of this simplification method, the result is equivalent to $True$:

$$(A \lor \lnot A \lor B) \land (C \lor D) \iff True \land (A \lor \lnot A \lor B) \land (C \lor D) \iff True$$

This is done in [the function `insert-literal-in-literals` from `simplify-boolexp.el`](./rsb-simplify-boolexp.el#L55).

##### 3 - Pruning redundant sums
$$(A \lor B) \land (B \lor A) \land (C \lor D) \iff (A \lor B) \land (C \lor D)$$

This is done by [`prune-duplicates`](./simplify-boolexp.el#L101) in [`CNF-to-list-of-literal-lists`, both from `simplify-boolexp.el`](./rsb-simplify-boolexp.el#L144).

##### 4 - Subsumption elimination
In a product of sums, if a sum Q contains all the literals of another sum P, then Q can be dismissed without losing equivalence.

Let $P$ and $Q$ be two non-overlapping sums (without common literals), $P$ subsumes $P \lor Q$, which means that:

$$P \implies P \lor Q$$

$$(P \lor Q) \land P \iff P$$

If $P \implies Q$, then $P \land Q \iff P$ ($Q$ is redundant and can be eliminated).

This is done by [`prune-duplicates` in `simplify-boolexp.el`](./rsb-simplify-boolexp.el).

##### 5 - Unit propagation
If one of the clauses in a CNF is a _unit clause_ (clause with a single literal), then:
- Any other clause containing this literal can be ignored.
- The complement of this literal can be removed from any other clause where he is present.

Thus:
$$A \land (A \lor B) \land (\lnot A \lor C) \iff A \land C$$

##### 6 - Removing of clauses entailed by the rest of the formula.

If $P \implies Q$, then $P \land Q \iff P$.

##### 7 - Detect contradictions (if two unit clauses complement each other).

$$A \land \lnot A \iff False$$

Note that two non-unit clauses can't complement each other (the complement of a non-unit orexp is an andexp).

###### Example:

$$(A \lor C) \land (B \lor \lnot C) \land (A \lor B) \iff (A \lor C) \land (B \lor C)$

#### The Quine-McCluskey method
##### QMC limitations

---

#### 3 - Subsumption elimination
In a product of sums, if a sum Q contains all the literals of another sum P, then Q can be dismissed without losing equivalence.

Let $P$ and $Q$ be two non-overlapping sums (without common literals), $P$ subsumes $P \lor Q$, which means that:
$$P \implies P \lor Q$$
$$(P \lor Q) \land P \iff P$$
$$(P \lor Q) \land \lnot \iff 
This means that:

If $P \implies Q$, then $P \land Q \iff P$.
If $P \implies Q$, then $P \land \lnot Q \iff P - Q$.

#### 4 - Unit propagation
In a product of sums, if one sum is only a literal, then any sum containing this same literal can be dismissed completely, and the complement of that literal can be dismissed from any other clause. Parts of unit propagation is redundant with subsumption elimination.

$$A \land (A \lor B) \land (\lnot A \lor C) \iff A \land C$$

#### 5 - Quine-McCluskey method
The [Quine-McCluskey method (QMC)](https://en.wikipedia.org/wiki/Quine%E2%80%93McCluskey_algorithm) is an alternative to Karnaugh tables more suitable for programs.

##### Prime implicants
###### Implicant

##### Hasse diagrams

##### Complexity
The QMC is expensive (it grows exponentially with the number of variables


## Glossary
### Disjunction
A _Disjunction_ is simply a logical OR.

### Conjunction
A _Conjunction_ is simply a logical AND.

### K-map
Short for "Karnaugh map".

### Implicants
> $P$ is an _implicant_ of a Boolean function $F$, denoted $P \leq F$, if $P$ implies $F$.

--- [Wikipedia](https://en.wikipedia.org/wiki/Implicant)

In a K-map, any case (coord) where the output is $True$ is an implicant of the function described.

### Prime implicant
A prime implicant is a "minimal" implicant, i.e. an implicant that can't be expanded (reduced, stripped from one or more literals) and still be an implicant.

In a K-map, the largest group of adjacent $True$ cells are associated with a prime implicant.

For the Boolean expression $A \lor B$, $A$ and $B$ are both prime implicants, and $A \land B$ is only a simple implicant.

In the following example, all $A\overline{C}$, $A\overline{B}$ and $\overline{B}C$ are prime implicants.

<table>
	<tr>
		<td></td>
		<td>$AB$</td>
		<td>$A\overline{B}$</td>
		<td>$\overline{AB}$</td>
		<td>$\overline{A}B$</td>
	</tr>
	<tr>
		<td>$\overline{C}$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>$C$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
</table>

#### Essential prime implicant (EPI)
An essential prime implicant (aka. "core" prime implicant) is a prime implicant that covers inputs that aren't covered by other prime implicants.
It's required in the final simplified expression.

In the following example, all $A\overline{C}$, $A\overline{B}$ and $\overline{B}C$ are prime implicants, but only $A\overline{C}$ and $\overline{B}C$ are prime implicants because only them handle respectively $AB\overline{C}$ and $\overline{AB}C$ respectively.


<table>
	<tr>
		<td></td>
		<td>$AB$</td>
		<td>$A\overline{B}$</td>
		<td>$\overline{AB}$</td>
		<td>$\overline{A}B$</td>
	</tr>
	<tr>
		<td>$\overline{C}$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>$C$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
</table>

#### Redundant Prime Implicants (RPI)
A _Redundant Prime Implicant_ (RPI) is a prime implicant whose every minterms are already covered by essential prime implicants.
It's not required in a final simplified expression.

In the following example, all $A\overline{C}$, $A\overline{B}$ and $\overline{B}C$ are prime implicants, but only $A\overline{B}$ is a redundant prime implicant, because all his minterms, $A\overline{BC}$ and $\overline{A}B\overline{C}$ are all already covered by essential prime implicants, respectively $A\overline{C}$ and $\overline{B}C$.

<table>
	<tr>
		<td></td>
		<td>$AB$</td>
		<td>$A\overline{B}$</td>
		<td>$\overline{AB}$</td>
		<td>$\overline{A}B$</td>
	</tr>
	<tr>
		<td>$\overline{C}$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>$C$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
</table>

### Selective Prime Implicants (SPI)

A _Selective Prime Implicant_ (SPI) is a non-essential prime implicant that may be selected to cover the remaining uncovered minterms after choosing all essential prime implicants.

In the following example, all $A\overline{C}$, $A\overline{B}$, $\overline{B}C$ and $\overline{A}C$ are prime implicants.

$A\overline{C}$ and $\overline{A}C$ are essential prime implicants.

But none of the essential prime implicants cover $A\overline{B}C$. Both $A\overline{B}$ and $\overline{A}C$ can cover it but only one is needed.

Therefore, $A\overline{B}$ and $\overline{A}C$ are selective prime implicants.

<table>
	<tr>
		<td></td>
		<td>$AB$</td>
		<td>$A\overline{B}$</td>
		<td>$\overline{AB}$</td>
		<td>$\overline{A}B$</td>
	</tr>
	<tr>
		<td>$\overline{C}$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>$C$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$1$</td>
	</tr>
</table>

---


### NP-completeness

### Minterm
A minterm is a Boolean product (AND) of literals or negated literals (where each literal occurs exactly once).

Example:
$$AB\overline{C}$$

In a truth table, each line output is a minterm and they're indexable.
For instance, in a 3 variables ($A$, $B$ and $C$) truth table, $\overline{ABC}$ is $m_0$, $\overline{AB}C$ is $m_1$, $\overline{A}B\overline{C}$ is $m_2$, and so on.

### Maxterm
A maxterm is a Boolean sum (OR) of literals or negated literals (where each literal occurs exactly once).

Example:
$$A+\overline{B}+C$$

### Product term

### Product of Sums (PoS)
Conjunction of disjunctions.
Is also a product of maxterms.

Example:
$$(A+B).(B+C)$$

### Sum of Products (SoP)
Disjunction of conjunctions. 
Is also a sum of minterms.

Example:

$$AB+BC+AC$$

## Sources and resources:
- [Larger 4-variable Karnaugh Maps](https://www.circuitbread.com/textbooks/lessons-in-electric-circuits-volume-iv-digital/karnaugh-mapping/larger-4-variable-karnaugh-maps)
- [5 Variable K-Map in Digital Logic](https://www.geeksforgeeks.org/digital-logic/5-variable-k-map-in-digital-logic/)
- [Various Implicants in K-Map](https://www.geeksforgeeks.org/engineering-mathematics/various-implicants-in-k-map/)
- [Clause Elimination Procedures for CNF Formulas](https://cca.informatik.uni-freiburg.de/papers/HeuleJarvisaloBiere-LPAR10.pdf)
- [Quine-McCluskey Method](https://nati-123.github.io/intelligent-textbook-ee2301/unit6-quine-mccluskey/)

---

[<<< Exercise 05 - Negation Normal Form](../ex05) --- [Index](..) --- [Exercise 07 - SAT >>>](../ex07)
