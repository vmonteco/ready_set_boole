[<<< Exercise 01 - Multiplier](../ex01) --- [Index](../..) --- [Exercise 03 - Boolean evaluation >>>](../ex03)

---

# Exercise 02 - Gray code
This exercise is about writing a function taking a natural integer n, and returning its associated Gray code value.

## Gray code table for 32 first integers:
| Decimal | Binary | Gray code (Decimal) | Gray code (Binary) |
|---------|--------|---------------------|--------------------|
| 0       | 00000  | 00000               | 0                  |
| 1       | 00001  | 00001               | 1                  |
| 2       | 00010  | 00011               | 3                  |
| 3       | 00011  | 00010               | 2                  |
| 4       | 00100  | 00110               | 6                  |
| 5       | 00101  | 00111               | 7                  |
| 6       | 00110  | 00101               | 5                  |
| 7       | 00111  | 00100               | 4                  |
| 8       | 01000  | 01100               | 12                 |
| 9       | 01001  | 01101               | 13                 |
| 10      | 01010  | 01111               | 15                 |
| 11      | 01011  | 01110               | 14                 |
| 12      | 01100  | 01010               | 10                 |
| 13      | 01101  | 01011               | 11                 |
| 14      | 01110  | 01001               | 9                  |
| 15      | 01111  | 01000               | 8                  |
| 16      | 10000  | 11000               | 24                 |
| 17      | 10001  | 11001               | 25                 |
| 18      | 10010  | 11011               | 27                 |
| 19      | 10011  | 11010               | 26                 |
| 20      | 10100  | 11110               | 30                 |
| 21      | 10101  | 11111               | 31                 |
| 22      | 10110  | 11101               | 29                 |
| 23      | 10111  | 11100               | 28                 |
| 24      | 11000  | 10100               | 20                 |
| 25      | 11001  | 10101               | 21                 |
| 26      | 11010  | 10111               | 23                 |
| 27      | 11011  | 10110               | 22                 |
| 28      | 11100  | 10010               | 18                 |
| 29      | 11101  | 10011               | 19                 |
| 30      | 11110  | 10001               | 17                 |
| 31      | 11111  | 10000               | 16                 |

## Method:
We can note that for a natural NATNUM, every nth bit of NATNUM's gray code is the result of the application of a XOR to the nth and (n+1)th bit of NATNUM.

- Example with 26 (11010)

| n | (n+1)th bit | nth bit | XOR(nth, (n+1)th) | Gray code  |
|---|-------------|---------|-------------------|------------|
| 5 | 0           | 1       | 1                 | 1          |
| 4 | 1           | 1       | 0                 | 0          |
| 3 | 1           | 0       | 1                 | 1          |
| 2 | 0           | 1       | 1                 | 1          |
| 1 | 1           | 0       | 1                 | 1          |

- Example with 22 (10110)

| n | (n+1)th bit | nth bit | XOR(nth, (n+1)th) | Gray code  |
|---|-------------|---------|-------------------|------------|
| 5 | 0           | 1       | 1                 | 1          |
| 4 | 1           | 0       | 1                 | 1          |
| 3 | 0           | 1       | 1                 | 1          |
| 2 | 1           | 1       | 0                 | 0          |
| 1 | 1           | 0       | 1                 | 1          |

This can be done recursively (this was my old implementation, see commit 80c66ed0de8d7cb902b0bcdcd6a0ea7b656334f7).

But something like:
```elisp
(defun gray-code ((natnum natnum))
	(logxor (lsh natnum -1) natnum))
```
also works and is even simpler.

---

[<<< Exercise 01 - Multiplier](../ex01) --- [Index](../..) --- [Exercise 03 - Boolean evaluation >>>](../ex03)
