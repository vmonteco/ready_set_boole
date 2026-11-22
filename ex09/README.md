[<<< Exercise 08 - Powerset](../ex08) --- [Index](..) --- [Exercise 10 - Curve / Exercise 11 - Inverse function >>>](../ex10-ex11)

---

# Exercise 09 - Set evaluation:

This exercise consists in converting a Boolean function in set operations.
Where each literal is a set and each operator a set operation.
## Theory
### The Globally Encompassing Set
The Globally Encompassing Set (GES) is the union of all provided sets.

### Literals:
Each literal is associated with a set of elements.

### Boolean variables:
#### True:
$True$ is equivalent to the globally encompassing set.

#### False:
$False$ is equivalent to the empty set.

### Operators
#### Not
$\lnot A$ is equivalent to the set of elements in the GES but not in $A$.
It is the _complement_ of $A$ ($A^c$ ). 

### And
$A \land B$ is equivalent to the set of elements that are in both $A$ and $B$.
It therefore is the intersection of $A$ and $B$ ($A \cap B$ ).

### Or
$A \lor B$ is equivalent to the set of elements that are in $A$ or that are in $B$.
It therefore is the union of $A$ and $B$ ($A \cup B$ ).

### Xor
$A \oplus B$ is equivalent to the set of elements that are in $A$ or that are in $B$, but that aren't in both.
It's the symmetric difference of $A$ and $B$ ($A \triangle B$)

### Implication
Reminder: $A \rightarrow B \iff \lnot A \lor B$.
Therefore, $A \rightarrow B$ is equivalent to the set of elements that are in either the complement of $A$ or that are in $B$.

### Equivalence
$A \iff B$ is equivalent to the set of elements that are in both $A$ and $B$ or neither.
It's the union of the GES and $A \cup B$.

## Approach
Since I already can have boolexps as S-expressions in Lisp that are yet to be evaluated, I can just modify boolexps to replace literals with the relevant sets in the expression, operators by different functions and just evaluate the result.

Turning it into a CNF will make it easier (less operators to handle).

---

[<<< Exercise 08 - Powerset](../ex08) --- [Index](..) --- [Exercise 10 - Curve / Exercise 11 - Inverse function >>>](../ex10-ex11)
