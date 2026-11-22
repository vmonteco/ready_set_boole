[<<< Exercise 09 - Set evaluation](../ex09) --- [Index](../..) --- [exercise 11 - Inverse function](../ex11)

---

# Exercise 10 - Curve + Exercise 11 - Inverse function.

This exercise is about encoding a pair of natural numbers, each between $0$ and $2^{16}-1$ into a single float between $0$ and $1$.

We can do so by "binary concatenating" the two natural numbers and using the result of that concatenation as the float's significand.

## "Binary concatenation":
We just have to left switch natnum1 by 16 bits and applying a logical OR on both natural numbers.

## Using it as the significand:
`ldexp` is an Elisp function that takes a significand as an integer, an exponent, and returns a float.

Since we want the result to be lower than $1$, we just have to use a low enough (negative) exponent to make the result lower than 1.

The significand will be at most 32 bits wide (2 times 16 bits).
We can therefore just provide a -32 float exponent.

---

[<<< Exercise 09 - Set evaluation](../ex09) --- [Index](../..) --- [exercise 11 - Inverse function](../ex11)
