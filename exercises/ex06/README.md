[<<< Exercise 05 - Negation Normal Form](../ex05) --- [Exercise 07 - SAT >>>](../ex07)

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
Karnaugh tables are a nice visual tools to manually simplify boolean expressions.

But they have two main limitations:
- As said, they're a _visual_ tool. Unadapted for systematic use.
- THey're limited to a certain number of variables.

### Other solutions

---

[<<< Exercise 05 - Negation Normal Form](../ex05) --- [Exercise 07 - SAT >>>](../ex07)
