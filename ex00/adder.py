#!/usr/bin/env python3

from typing import Annotated, Tuple

import pytest


def adder(a: int, b: int) -> int:
    "CLA implementation"
    prefix_p = [0 for i in range(7)]
    prefix_c = [0 for i in range(7)]

    p: int = a ^ b
    g: int = a & b
    prefix_p[0] = p
    prefix_c[0] = g

    for stage in range(1, 7):
        distance: int = 1 << (stage - 1)
        lower_bits_mask: int = ~(~0 << distance)

        prefix_c[stage] = prefix_c[stage - 1] | (
            prefix_p[stage - 1] & (prefix_c[stage - 1] << distance)
        )
        prefix_p[stage] = prefix_p[stage - 1] & (
            ((prefix_p[stage - 1] << distance) | lower_bits_mask)
        )

    return (prefix_c[6] << 1) ^ p


def adder_rec(a: int, b: int) -> int:
    "CLA implementation with recursivity"
    a_and_b: int = a & b
    a_or_b: int = a | b
    a_xor_b: int = a ^ b
    carry: int

    def compute_carry_and_propagate(
        shift: int = 1,  # shift is used for recursion end condition.
    ) -> Tuple[
        Annotated[int, "carry"],
        Annotated[int, "propagate"],
        Annotated[int, "group_width"],
    ]:
        # Cases where going deeper is necessary
        if a_or_b >> shift:
            carry: int
            propagate: int
            group_width: int

            carry, propagate, group_width = compute_carry_and_propagate(
                shift << 1,
            )
            lower_bits_mask: int = ~(~0 << group_width)
            return (
                # Carry
                carry | (propagate & (carry << group_width)),
                # Propagate
                propagate & ((propagate << group_width) | lower_bits_mask),
                group_width << 1,
            )
        # End of recursion.
        return (
            a_and_b,  # Initial carry
            a_xor_b,  # Initial propagate
            1,  # Initial group width
        )

    #  The propagate isn't useful without a carry_in.
    #  So we don't keep it.
    carry, _, _ = compute_carry_and_propagate(1)
    return a_xor_b ^ (carry << 1)


def main() -> None:
    print(bin(adder_rec(45, 75)))


if __name__ == "__main__":
    main()


# Tests:
_max = 16
cases = [(i, j) for j in range(_max) for i in range(_max)] + [
    (42, 0),
    (0, 42),
    (42, 24),
    (24, 42),
    (42, 42),
    (2305843009213693951, 1),
    (123123123123, 13123124126743120753123),
]


@pytest.mark.parametrize("a,b", cases)
def test_adder(a, b):
    assert adder(a, b) == a + b


@pytest.mark.parametrize("a,b", cases)
def test_adder_rec(a, b):
    assert adder_rec(a, b) == a + b
