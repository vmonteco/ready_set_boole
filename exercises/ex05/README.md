[<<< Exercise 04 - Truth table](../ex04) --- [Index](../..) --- [Exercise 06 - Conjunctive Normal Form >>>](../ex06)

---

# Exercise 05 - Negation Normal Form

A [_Negation Normal Form_ (NNF)](https://en.wikipedia.org/wiki/Negation_normal_form) is a boolean expression only made of boolean variables, and the $\lnot$, $\land$ and $\lor$ operators, and where the $\lnot$ operators are only applied to a boolean variable.

Turning a boolean expression into its NNF is getting rid of other operators ($\iff$, $\implies$, $\oplus$) into equivalent expressions, as well as propagating the $\lnot$ operators downward at their deepest.

In the below conversions, we need to recursively replace $A$ and $B$ by with their equivalent in the same way if they're not already an NNF.

## Handling of the $\land$ and $\lor$ operators

If one of the operands is a boolean value, we need to take that into account to return either the other operand or directly a boolean value.

Here $T$, $F$, $E_a$ and $E_b$ depict respectively the boolean values _true_ and _false_ as well as the expressions of the $A$ and $B$ operands..

### $\land$ operator

| $A$   | $B$   |   | Returned expression |
|-------|-------|---|---------------------|
| $F$   | $F$   |   | $F$                 |
| $F$   | $T$   |   | $F$                 |
| $F$   | $E_b$ |   | $F$                 |
| $T$   | $F$   |   | $F$                 |
| $T$   | $T$   |   | $T$                 |
| $T$   | $E_b$ |   | $E_b$               |
| $E_a$ | $F$   |   | $F$                 |
| $E_a$ | $T$   |   | $E_a$               |
| $E_a$ | $E_b$ |   | $E_a \land E_b$     |

### $\lor$ operator

| $A$   | $B$   |   | Returned expression |
|-------|-------|---|---------------------|
| $F$   | $F$   |   | $F$                 |
| $F$   | $T$   |   | $T$                 |
| $F$   | $E_b$ |   | $E_b$               |
| $T$   | $F$   |   | $T$                 |
| $T$   | $T$   |   | $T$                 |
| $T$   | $E_b$ |   | $T$                 |
| $E_a$ | $F$   |   | $E_a$               |
| $E_a$ | $T$   |   | $T$                 |
| $E_a$ | $E_b$ |   | $E_a \lor E_b$      |

## Handling of the $\oplus$ operator

$A \oplus B \iff (A \lor B) \land (\lnot A \lor \lnot B)$


| $A$ | $B$ |   | $A \oplus B$ | $(A \lor B) \land (\lnot A \lor \lnot B)$ |
|-----|-----|---|--------------|-------------------------------------------|
| $0$ | $0$ |   | $0$          | $0$                                       |
| $0$ | $1$ |   | $1$          | $1$                                       |
| $1$ | $0$ |   | $1$          | $1$                                       |
| $1$ | $1$ |   | $0$          | $0$                                       |

Its negation is $\lnot (A \oplus B) \iff (A \iff B) \iff (A \lor \lnot B) \land (\lnot A \lor B)$.

| $A$ | $B$ |   | $\lnot (A \oplus B)$ | $(A \lor \lnot B) \land (\lnot A \lor B)$ |
|-----|-----|---|----------------------|-------------------------------------------|
| $0$ | $0$ |   | $1$                  | $1$                                       |
| $0$ | $0$ |   | $0$                  | $0$                                       |
| $1$ | $0$ |   | $0$                  | $0$                                       |
| $1$ | $1$ |   | $1$                  | $1$                                       |

## Handling of the $\implies$ operator

$(A \implies B) \iff \lnot (\lnot B \land A) \iff \lnot A \lor B$

| $A$ | $B$ |   | $A \implies B$ | $\lnot A \lor B$ |
|-----|-----|---|----------------|------------------|
| $0$ | $0$ |   | $1$            | $1$              |
| $0$ | $1$ |   | $1$            | $1$              |
| $1$ | $0$ |   | $0$            | $0$              |
| $1$ | $1$ |   | $1$            | $1$              |

Its negagion is $\lnot (A \implies B) \iff \lnot (\lnot A \lor B) \iff A \land \lnot B$.

| $A$ | $B$ |   | $\lnot(A \implies B)$ | A \land \lnot B$ |
|-----|-----|---|-----------------------|------------------|
| $0$ | $0$ |   | $0$                   | $0$              |
| $0$ | $1$ |   | $0$                   | $0$              |
| $1$ | $0$ |   | $1$                   | $1$              |
| $1$ | $1$ |   | $0$                   | $0$              |


## Handling of the $\iff$ operator

$(A \iff B) \iff (A \lor \lnot B) \land (\lnot A \lor B)$

| $A$ | $B$ |   | $A \implies B$ | $(A \lor \lnot B) \land (\lnot A \lor B)$ |
|-----|-----|---|----------------|-------------------------------------------|
| $0$ | $0$ |   | $1$            | $1$                                       |
| $0$ | $1$ |   | $0$            | $0$                                       |
| $1$ | $0$ |   | $0$            | $0$                                       |
| $1$ | $1$ |   | $1$            | $1$                                       |

Its negation is $\lnot(A \iff B) \iff A \oplus B \iff (A \lor B) \land (\lnot A \lor \lnot B)$.
| $A$ | $B$ |   | $\lnot(A \iff B)$ | $(A \lor B) \land (\lnot A \lor \lnot B)$ |
|-----|-----|---|-------------------|-------------------------------------------|
| $0$ | $0$ |   | $0$               | $0$                                       |
| $0$ | $1$ |   | $1$               | $1$                                       |
| $1$ | $0$ |   | $1$               | $1$                                       |
| $1$ | $1$ |   | $0$               | $0$                                       |


## Handling of $\lnot$ operator

The downward propagation of the \lnot operator will basically depend of its operand:

### If its operand is a boolean variable

No need for any change.

| $\lnot$ expression | Equivalent |
|--------------------|------------|
| $\lnot A$          | $\lnot A$  |

### If its operand is a boolean value (True or False)

We just return the negated boolean value:

| $\lnot$ expression | Equivalent |
|--------------------|------------|
| $\lnot T$          | $F$        |
| $\lnot F$          | $T$        |

### If its operand is an other $\lnot$ expression

We just proceed to the elimination of the double negation:

| $\lnot$ expression | Equivalent |
|--------------------|------------|
| $\lnot\lnot A$     | $A$        |

### If its operand is an $\land$ or $\lor$ expression

We just apply the [_De Morgan's laws_](https://en.wikipedia.org/wiki/De_Morgan%27s_laws).

| $\lnot$ expression | Equivalent             |
|--------------------|------------------------|
| $\lnot(A \land B)$ | $\lnot A \lor \lnot B$ |
| $\lnot(A \lor B)$  | $\lnot A \land \lnot B$ |

### IF its operand is a $\oplus$, $\implies$ or $\iff$ expression:

We replace the $\lnot$ expression with its equivalent:

| $\lnot$ expression    | Equivalent                                |
|-----------------------|-------------------------------------------|
| $\lnot(A \oplus B)$   | $(A \lor \lnot B) \land (\lnot A \lor B)$ |
| $\lnot(A \implies B)$ | $A \land \lnot B$                         |
| $\lnot(A \iff B)$     | $(A \lor B) \land (\lnot A \lor \lnot B)$ |

---

[<<< Exercise 04 - Truth table](../ex04) --- [Index](../..) --- [Exercise 06 - Conjunctive Normal Form >>>](../ex06)
