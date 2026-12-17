## Steps

The input `s` is the compact form of the value (see [Normalization](format.md#normalization)).

1. **Characters and length.** `check_digits(s, [9])`: every character of `s` must be an ASCII
   digit (an empty `s` fails too), else report `Characters`; `len(s)` must be 9, else report
   `Length`. Older eight-digit numbers are therefore `Length`.
2. **Weighted sum.** Let `d = digits_of(s)`. The sum
   `weighted_sum(d, [1, 4, 3, 7, 5, 8, 6, 9, 10])` (all nine digits, the last weight covering the
   check position) must be a multiple of 11, else report `Checksum`.
3. Accept.

## Pseudocode

```text
function validate_compact(s):
    check_digits(s, [9])                       # Characters, Length
    d = digits_of(s)
    if weighted_sum(d, [1, 4, 3, 7, 5, 8, 6, 9, 10]) mod 11 != 0:
        report Checksum                        # Checksum
    accept
```

## Notes

- Non-ASCII input: a non-ASCII character is never a digit, so it fails step 1 and is always
  reported as `Characters`.
- There is no separate check-digit formula; the check is only that the total is divisible by 11.
