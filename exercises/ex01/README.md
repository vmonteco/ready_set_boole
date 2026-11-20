[<<< Exercise 00 - Adder](../ex00) --- [Index](../..) --- [Exercise 02 - Gray code >>>](../ex02)

---

# Exercise 01 - Multiplier

## Principle:
This is the simple application of the way a multiplication is done on paper, for a given base $b$ :

With $A$ and $B$ such as:
- $A = A_0 \times b^0 + A_1 \times b^1 + ... + A_n \times b^n$
- and $B = B_0 \times b^0 + B_1 \times b^1 + ... + B_m \times b^m$

Then the multiplication of A and B is done as such:
```
                  A_n ... A_1 A_0
                * B_m ... B_1 B_0
                -----------------
    (A_n ... A_1 A_0) * B_0 * b^0
  + (A_n ... A_1 A_0) * B_1 * b^1
                              ...
  + (A_n ... A_1 A_0) * B_m * b^m
  -------------------------------
          B_0 * (A_n ... A_1 A_0)
 +      B_1 * (A_n ... A_1 A_0 0)
                              ...
 + B_m * (A_n ... A_1 <m zeroes>)
 --------------------------------
                           Result
```

The only way to make the complexity constant ( $O(1)$ ) is to make the parameters fixed-width.
The $O(...)$ notation is for the majoration (worst case scenario) of the complexity for a given size.

So it's admissible that for a given input size to have different computation time and memory use.

## Example:
Let's multiply 1101 and 101:

```
         1101
       * 1011
-------------
     1 * 1101
+   1 * 11010
+  0 * 110100
+ 1 * 1101000
-------------
         1101
+       11010
+     1101000
-------------
     10001111
```

---

[<<< Exercise 00 - Adder](../ex00) --- [Index](../..) --- [Exercise 02 - Gray code >>>](../ex02)
