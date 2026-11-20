[<<< Exercise 02 - Gray code](../ex02) --- [Index](../..) --- [Exercise 04 - Truth table >>>](../ex04)

---

# Exercise 03 - Boolean evaluation

Here, no need for a tree structure thanks to the Reverse Polish Notation:
I just recursively go through the string.

If its head is 0 or 1, I prepend the relevant boolean to a list that will be passed to the next iteration with the tail of the string.

If its head is an operator, I pop the relevant number of booleans from the list, compute and prepend the operation's result to the new list.

At the end I check there's only one boolean in the list and return it.

The complexity is $O(n)$ (one iteration per character of the string).

## Example:
```
s = "0!1|"
l = []
```

Initially, the stored booleans list is empty.

1. `'0'` represents a boolean, so we store `false` and iterate on the string's head:

   `s = "!1|"; l = [false];`
2. `'!'` represents an unary operator, so we pop 1 boolean from `l`, compute a new one, store it, and iterate:

   `s = "1|"; l = [true];`
3. `'1'` represents a boolean, we store it.

   `s = "|"; l = [true true];`
4. `'|'` represents a binary operator, we pop 2 booleans, compute and store the result.

   `s = ""; l = [true];`
5. `s` is now an empty string, there's 1 boolean in `l` so we return it.

   => `true`.

---

[<<< Exercise 02 - Gray code](../ex02) --- [Index](../..) --- [Exercise 04 - Truth table >>>](../ex04)
