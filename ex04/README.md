[<<< Exercise 03 - Boolean evaluation](../ex03) --- [Index](..) --- [Exercise 05 - Negation Normal Form >>>](../ex05)

---

# Exercise 04 - Truth table

A truth table will look like this:

| $A$ | $B$ | $C$ | $=$ |
|---|---|---|---|
| $0$ | $0$ | $0$ | $0$ |
| $0$ | $0$ | $1$ | $1$ |
| $0$ | $1$ | $0$ | $1$ |
| $0$ | $1$ | $1$ | $1$ |
| $1$ | $0$ | $0$ | $0$ |
| $1$ | $0$ | $1$ | $0$ |
| $1$ | $1$ | $0$ | $0$ |
| $1$ | $1$ | $1$ | $0$ |

## Complexity
### Mathematical requirements
#### The number of boolean variables with respect to the size of the expression

A $n$-long logical expression can be represented as a binary tree.
In such case, a boolean variable will be a leaf in the tree.

Such tree wouldn't necessarily be full (some nodes will possibly have 1 children, for instance with the _unary_ operator `!`), complete (not every non-last level will be completely filled).

But such a tree would still have at most $v=\frac{n+1}{2}$ leaves. This means that even in a case where we wouldn't be limited at 26 boolean variables, their number would still be at most $\frac{n}{2}$.

Therefore, to the infinite, the limit of the number of boolean variables $v$ can be expressed this way:

$$\lim_{n\to+\infty} \frac{n+1}{2} = \frac{n}{2}$$

Which leads to:

$$\lim_{n\to+\infty} v \le \frac{n}{2}$$

#### Relationship between $2^n$ and $n2^v$

We can demonstrate that $2^n$ dominates $n2^v$ by estimating the limit of their quotient:

$$\lim_{n\to+\infty} \frac{n2^v}{2^n} = \lim_{n\to+\infty} \frac{n2^\frac{n}{2}}{2^n}
	= \lim_{n\to+\infty} \frac{n2^\frac{n}{2}}{2^{\frac{n}{2}+\frac{n}{2}}}
	= \lim_{n\to+\infty} \frac{n2^\frac{n}{2}}{2^\frac{n}{2}\times2^\frac{n}{2}}
	= \lim_{n\to+\infty} \frac{n}{2^\frac{n}{2}}
	= 0
$$

Therefore, to the infinite, $2^n$ dominates $n2^v$.

We can also use the same reasoning to easily de monstrate that it dominates $\frac{n}{2}\times2^v$ and $v\times2^v$ as well.

### 1. Expression parsing:
The building of the structure holding the boolean expression is handled by [`rsb-formula-to-boolexp` from `rsb-boolexp.el`](../utils/rsb-boolexp.el#L165).

Its time complexity is $O(n)$ (directly proportionate to the length of the boolean expression, one step per character).

### 2. Boolean variables extraction:
The extraction of boolean variables will be handled by [`rsb-vars-from-boolexps` from `rsb-vars-from-boolexps.el`](../utils/rsb-vars-from-boolexps.el#L66).

It will consist in going through the boolean expression (of $n$ elements), and for each boolean variables (at most $v=\frac{n}{2}$ cases), we will push the boolean variable to its right place in the list of boolean variables being built (at most $i$ step, where $i$ is the current size of the list).

Such building has a complexity of $O(\frac{v^2}{2})$.
Therefore dominated by $n^2$.

### 3. Generation of every combination of boolean variables:
The generation of every combination of boolean variables is handled by [`rsb-make-lexical-combinations` from `rsb-map-over-binary-lexical.el`](../utils/rsb-map-over-binary-lexical.el#L58).

It starts at a combination where every boolean variable is set to $FALSE$ in a lexical (mapping). Then the combination is repeatedly incremented to successively get every next combination.

The incrementation is done in a "ripple carry propagation" way.
So for each step, the computation of the next one will have a complexity of $O(v)$ (since the propagation will at most happen $v$ time, which is the size of the lexical).

And $v$ boolean variables implies $2^v$ combinations.

So, the complexity of this step is $O(v\times2^v)$.

Therefore the complexity of the generation of every combination is $O(2^n)$.

### 4. Generation of the result for each combination:

The generation of the results of every combination is handled by [`rsb-make-truth-table-lines-data`](./rsb-print-truth-table.el#L56) which relies on both [`rsb-map-over-binary-lexical` from `rsb-map-over-binary-lexical.el`](../utils/rsb-map-over-binary-lexical.el#L79) and the evaluation of an expression.

The evaluation of an expression has a time complexity of $O(n)$ and the mapping depends on the number of combination ($2^v$).

So the time complexity of the generation of results is $O(n\times2^v)$.

Therefore, the complexity of this step is $O(2^n)$.

### 5. Formatting and displaying of the result

The formatting of the truth table directly depends on the number of cells.

The number of cells $N_{cells}$ directly depends on $v$:

$$N_{cells}=v\times2^v+2^v+v+1$$

So, the complexity of that step is $O(v\times2^v)$.

Therefore, the complexity of the formatting (and printing) is also $O(2^n)$. 

### Overall complexity:

The overall complexity is the sum of the complexities of its steps.

Which is a sum of complexities that are dominated by $2^n$ to the infinite.

Therefore, the overall complexity is $O(2^n)$.

---

[<<< Exercise 03 - Boolean evaluation](../ex03) --- [Index](..) --- [Exercise 05 - Negation Normal Form >>>](../ex05)
