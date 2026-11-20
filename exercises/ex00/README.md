[Index](../..) --- [Exercise 01 - Multiplier >>>](../ex01)

---

# Exercise 00 - Adder

For this exercise I implemented a [CLA (Carry Lookahead Adder)](https://en.wikipedia.org/wiki/Carry-lookahead_adder).
A CLA has a better efficiency compared to a simpler Ripple Carry Adder :
Where the RCA will propagate the carry progressively in a $O(n)$ fashion, a CLA will "pre-compute" the carry values with a time and space complexity of $O(\log_2(n))$ (Since each steps permits to double the size of the adder).

## Carry Lookahead Adder
A CLA will typically have several inputs and outputs.
Such an adder will either be a 1-bit CLA or a CLA made of several and coaleasced smaller CLA.

In the design I've chosen, each higher order CLA will be twice the size of its directly smaller ones and it will contain two of them. It's basically dichotomic.

### CLA concepts (inputs and outputs):
#### Inputs:
1. The two operands $A$ and $B$.
2. The _Carry In_ $C_i$ (incoming carry from previous adder on the right).

#### Outputs:
1. The _Generate_ value $G := A \land B$.

   True if the adder will carry no matter $C_i$.
2. The _Propagate_ value $P := A \oplus B$ (simplified $A \lor B$, the $A \land B$ case would've been redundant with $G$).

   True if the adder will carry if $C_i$.
3. The _Carry Out_ value $C_o = G \lor P \land C_i$, that will be the $C_i$ for the next adder on the left.
4. The _Sum_ value $S = A \oplus B \oplus (Ci \ll 1)$.

### Formulas:
The $G$ value will be integrated in the computing of $C_o$.
It's an intermediary value we can ignore.

But we need to keep track of $P$ at each step.

#### Initial:
- $C_{i,0} := 0$
- $C_{o,0} := A \land B$
- $P_0 := A \oplus B$

#### Iterations:
- $C_{i,n+1} := C_{o,n}$
- $C_{o,n} := C_{i,n} \lor P_n \land (C_{i,n} \ll 2^n)$
- $P_{n+1} = P_n \land ((P_n \ll 2^n) \lor lower\textunderscore bits\textunderscore mask)$

Where $n$ is a step of computation (not a bit index) and where $lower\textunderscore bits\textunderscore mask$ is $2^n-1$.

The mask is just here to avoid "neutralizing" the lower bits after the shift.


Also, for any adder: $S := A \oplus B \oplus (C_o \ll 1)$.

**At every step, there's enough info in $C_o$ to apply it to its local adder to get the local $S$.**

#### Truth table:
Here's the truth table for an adder of 1 bit:

| $A$ | $B$ | $C_i$ |   | $G$ | $P$ | $C_o$ | $S$ |
|-----|-----|-------|---|-----|-----|-------|-----|
| $0$ | $0$ | $0$   |   | $0$ | $0$ | $0$   | $0$ |
| $0$ | $0$ | $1$   |   | $0$ | $0$ | $0$   | $1$ |
| $0$ | $1$ | $0$   |   | $0$ | $1$ | $0$   | $1$ |
| $0$ | $1$ | $1$   |   | $0$ | $1$ | $1$   | $0$ |
| $1$ | $0$ | $0$   |   | $0$ | $1$ | $0$   | $1$ |
| $1$ | $0$ | $1$   |   | $0$ | $1$ | $1$   | $0$ |
| $1$ | $1$ | $0$   |   | $1$ | $1$ | $1$   | $0$ |
| $1$ | $1$ | $1$   |   | $1$ | $1$ | $1$   | $1$ |

## Example:
Let's add $A := 00101101$ ($45$) and $B := 01001011$ ($75$).

Here's the initial situation:

<table>
	<tr>
		<td>$A$</td>
		<td>$0$ $0$ $1$ $0$ $1$ $1$ $0$ $1$</td>
	</tr>
	<tr>
		<td>$B$</td>
		<td>$0$ $1$ $0$ $0$ $1$ $0$ $1$ $1$</td>
	</tr>
	<tr>
		<td>$C_{i,0}$</td>
		<td>$0$ $0$ $0$ $0$ $0$ $0$ $0$ $0$</td>
	</tr>
</table>

### 1st step - 1-bit adders:

<table>
	<tr>
		<th colspan=9>
			Initial situation
		</th>
	</tr>
	<tr>
		<td>$A$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$1$</td>
	</tr>
	<tr>
		<td>$B$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
	</tr>
	<tr>
		<td>$C_{i,0}$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<th colspan=9>Applying first step</th>
	</tr>
	<tr>
		<td>$P_0 = A \oplus B$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>$C_{o,0} = A \land B$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
	</tr>
	<tr>
		<th colspan=9>Local sum</th>
	</tr>
	<tr>
		<td>$C_{o,0} \ll 1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>Computed $S_0 = A \oplus B \oplus (C_{o,0} \ll 1)$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
	<tr>
		<td>Expected $S_0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
		<td>$0$</td>
		<td>$1$</td>
		<td>$1$</td>
		<td>$0$</td>
	</tr>
<table>

### 2-bits adders:

<table>
	<tr>
		<th colspan=5>Initial situation for step 2</th>
	</tr>
	<tr>
		<td>$A$</td>
		<td>$0$ $0$</td>
		<td>$1$ $0$</td>
		<td>$1$ $1$</td>
		<td>$0$ $1$</td>
	</tr>
	<tr>
		<td>$B$</td>
		<td>$0$ $1$</td>
		<td>$0$ $0$</td>
		<td>$1$ $0$</td>
		<td>$1$ $1$</td>
	</tr>
	<tr>
		<td>$C_{i,1} = C_{o,0}$</td>
		<td>$0$ $0$</td>
		<td>$0$ $0$</td>
		<td>$1$ $0$</td>
		<td>$0$ $1$</td>
	</tr>
	<tr>
		<td>$P_0$</td>
		<td>$0$ $1$</td>
		<td>$1$ $0$</td>
		<td>$0$ $1$</td>
		<td>$1$ $0$</td>
	</tr>
	<tr>
		<th colspan=5>Applying second step</th>
	</tr>
	<tr>
		<td>$P_1 = P_0 \land ((P_0 \ll 1) \lor 00000001)$</td>
		<td>$0$ $1$</td>
		<td>$0$ $0$</td>
		<td>$0$ $1$</td>
		<td>$0$ $0$</td>
	</tr>
	<tr>
		<td>$C_{o,1} = P_0 \land (C_{o,0} \ll 1)$</td>
		<td>$0$ $0$</td>
		<td>$0$ $0$</td>
		<td>$1$ $0$</td>
		<td>$1$ $1$</td>
	</tr>
	<tr>
		<th colspan=5>Local sum</th>
	</tr>
	<tr>
		<td>$C_{o,1} \ll 1$</td>
		<td>$0$ $0$</td>
		<td>$0$ $0$</td>
		<td>$0$ $0$</td>
		<td>$1$ $0$</td>
	</tr>
	<tr>
		<td>$S_1 = A \oplus B \oplus (C_{0,1} \ll 1)$</td>
		<td>$0$ $1$</td>
		<td>$1$ $0$</td>
		<td>$0$ $1$</td>
		<td>$0$ $0$</td>
	</tr>
	<tr>
		<td>Expected $S_1$</td>
		<td>$0$ $1$</td>
		<td>$1$ $0$</td>
		<td>$0$ $1$</td>
		<td>$0$ $0$</td>
	</tr>
</table>

### 4-bits adders:

<table>
	<tr>
		<th colspan=3>Initial situation for step 3</th>
	</tr>
	<tr>
		<td>$A$</td>
		<td>$0$ $0$ $1$ $0$</td>
		<td>$1$ $1$ $0$ $1$</td>
	</tr>
	<tr>
		<td>$B$</td>
		<td>$0$ $1$ $0$ $0$</td>
		<td>$1$ $0$ $1$ $1$</td>
	</tr>
	<tr>
		<td>$C_{i,2} = C_{o,1}$</td>
		<td>$0$ $0$ $0$ $0$</td>
		<td>$1$ $0$ $1$ $1$</td>
	</tr>
	<tr>
		<td>$P_1$</td>
		<td>$0$ $1$ $0$ $0$</td>
		<td>$0$ $1$ $0$ $0$</td>
	</tr>
	<tr>
		<th colspan=3>Applying third step</th>
	</tr>
	<tr>
		<td>$P_2 = P_1 \land ((P_1 \ll 2) \lor 00000011)$</td>
		<td>$0$ $0$ $0$ $0$</td>
		<td>$0$ $0$ $0$ $0$</td>
	</tr>
	<tr>
		<td>$C_{o,2} = C_{o,1} \lor P_1 \land (C_{o,1} \ll 2)$</td>
		<td>$0$ $0$ $0$ $0$</td>
		<td>$1$ $1$ $1$ $1$</td>
	</tr>
	<tr>
		<th colspan=3>Local sum</th>
	</tr>
	<tr>
		<td>$C_{i,2} \ll 1$</td>
		<td>$0$ $0$ $0$ $0$</td>
		<td>$1$ $1$ $1$ $0$</td>
	</tr>
	<tr>
		<td>$S_2 = A \oplus B \oplus (C_{o,2} \ll 1)$</td>
		<td>$0$ $1$ $1$ $0$</td>
		<td>$0$ $0$ $0$ $0$</td>
	</tr>
	<tr>
		<td>Expected $S_2$</td>
		<td>$0$ $1$ $1$ $0$</td>
		<td>$0$ $0$ $0$ $0$</td>
	</tr>
</table>

### 8-bits adder:
<table>
	<tr>
		<td colspan=2>Initial situation for step 4</td>
	</tr>
	<tr>
		<td>$A$</td>
		<td>$0$ $0$ $1$ $0$ $1$ $1$ $0$ $1$</td>
	</tr>
	<tr>
		<td>$B$</td>
		<td>$0$ $1$ $0$ $0$ $1$ $0$ $1$ $1$</td>
	</tr>
	<tr>
		<td>$C_{i,3} = C_{o,2}$</td>
		<td>$0$ $0$ $0$ $0$ $1$ $1$ $1$ $1$</td>
	</tr>
	<tr>
		<td>$P_2$</td>
		<td>$0$ $0$ $0$ $0$ $0$ $0$ $0$ $0$</td>
	</tr>
	<tr>
		<td colspan=2>Applying fourth step</td>
	</tr>
	<tr>
		<td>$P_3 = P_2 \land ((P_2 \ll 4) \lor 00001111)$</td>
		<td>$0$ $0$ $0$ $0$ $0$ $0$ $0$ $0$</td>
	</tr>
	<tr>
		<td>$C_{o,3} = C_{o,2} \lor P_2 \land (C_{o,2} \ll 4)$</td>
		<td>$0$ $0$ $0$ $0$ $1$ $1$ $1$ $1$</td>
	</tr>
	<tr>
		<td colspan=2>Final sum</td>
	</tr>
	<tr>
		<td>$C_{o,3} \ll 1$</td>
		<td>$0$ $0$ $0$ $1$ $1$ $1$ $1$ $0$</td>
	</tr>
	<tr>
		<td>$S_3 = A \oplus B \oplus (C_{o,3} \ll 1)$</td>
		<td>$0$ $1$ $1$ $1$ $1$ $0$ $0$ $0$</td>
	</tr>
	<tr>
		<td>Expected $S_3$</td>
		<td>$0$ $1$ $1$ $1$ $1$ $0$ $0$ $0$</td>
	</tr>
</table>

---

[Index](../..) --- [Exercise 01 - Multiplier >>>](../ex01)
