[<<< Exercise 07 - SAT](../ex07) --- [Index](../..) --- [Exercise 09 - Exercise 09 - Set evaluation >>>](../ex09)

---

# Exercise 08 - Powerset:

## Building a powerset recursively:
### End recursion level:
The powerset of an empty set is a set containing the empty set $\emptyset$.
This is just returning the empty set `nil` and occurs once.

### Each other recursion level:
There will be one other recursion level per element of the original set ($n$ recursion levels). Each recursion level will return the powerset of a subset of the original set (the tail of the upper level's set).

For each level $i$ from $n$ to $1$ (0 being the end condition), we will retrieve a set of size $2^{i-1}$ from the lower recursion levels, it will be the powerset of the current set's tail.

To have the powerset of the current level, we just have to do a union between that lower level's powerset and the set of unions between the head of the current level's set and each element of the lower level's powerset.

To do so, We will produce a copy of that $2^{i-1}$ long set, and prepend each of the elements of that copy with a new element, before merging that copy with prepended elements with the original lower level's powerset.

## Complexity:
From the above we can calculate the complexity:

### End level complexity:
The end level has a complexity of $C_0 = \Theta(1)$.

### For other recursion levels:
For each step $i$, $i$ is the number of remaining elements to treat.
The lower level's powerset will have a length of $2^{n-1}$.

The `append` call will do one copy of that list (Cost of $\Theta(2^{n-1})$ ) and the `mapcar` call will prepend one of those copies with a new element (Cost of $\Theta(2^{n-1})$ ).

Therefore for one recursion level $i$, the complexity will be:

$$C_i = 2 \times \Theta(2^{i-1}) + C_{i-1} = \Theta(2^i) + C_{i-1}$$

Therefore:

$$C_n = \Theta(2^n) + \Theta(2^{n-1}) + ... + \Theta(4) + \Theta(2) + \Theta(1) = \Theta(2^n + 2^{n-1} + ... + 4 + 2 + 1) = \Theta(2^{n+1} - 1) = \Theta(2 \times 2^n - 1) = O(2^n)$$

---

[<<< Exercise 07 - SAT](../ex07) --- [Index](../..) --- [Exercise 09 - Exercise 09 - Set evaluation >>>](../ex09)
