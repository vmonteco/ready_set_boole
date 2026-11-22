[<<< Exercise 06 - Conjunctive Normal Form](../ex06) --- [Index](..) --- [Exercise 08 - Powerset >>>](../ex08)

---

# Exercise 07 - SAT:

## Satisfiability:
A logical expression is satisfiable if there are cases where it evals to $true$.

For instance the following expressions are satisfiable :

$$A$$

$$A \lor B$$

$$A \oplus B$$

But the following ones aren't:

$$A \oplus A$$

$$\lnot A \land A$$

## Implementation:
[`rsb-SAT`](./rsb-SAT.el#L35) is a wrapper around [`rsb-satisfiablep`](./rsb-SAT.el#L31) which simply combines the functions [`rsb-check-all-combinations`](../utils/rsb-map-over-binary-lexical.el#L68) and [`rsb-check-falseness-function-generator`](../utils/rsb-check-functions-generators.el#L20).

It basically check that for every case the expresion evals to $false$ and returns the negation of that result.

## Complexity:
That function will loop at most on every possible combination of logical variables and eval the expression for each one of those cases.

The number of those combinations depends on the number of variables.

Therefore following the reasoning already exposed in [Exercise 04 - Truth table](../ex04) the time complexity is $O(2^n)$.

---

[<<< Exercise 06 - Conjunctive Normal Form](../ex06) --- [Index](..) --- [Exercise 08 - Powerset >>>](../ex08)
