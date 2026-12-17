---
title: "Format: Tax File Number (TFN) (Australia)"
identifier: australia-tax-file-number
version: 0.1.1
status: accepted
---

# Format: Tax File Number (TFN) (Australia)

## Written format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Rules in brief

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules are defined exactly, and in order, in [algorithm.md](algorithm.md).

## Normalization

`compact(value)` returns the form that is validated and stored.

The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.

Precisely: every space (U+0020), full stop `.`, hyphen-minus `-` and solidus `/` is removed, wherever it appears; every other character, including other whitespace, letters of any case and non-ASCII characters, is kept in order. See [`strip_separators`](algorithm.md#strip_separators).

`compact` is total (it returns for every string and never fails) and idempotent
(`compact(compact(x)) == compact(x)`). It decides nothing: whether the value is acceptable is
decided by `validate`, which reads `compact(value)`.

| Example | Input | `compact(input)` |
|---|---|---|
| [CV-1](test-vectors.md#cv-1) | `123 456 782` | `123456782` |
| [CV-2](test-vectors.md#cv-2) | `123 456 783` | `123456783` |
| [CV-3](test-vectors.md#cv-3) | `123 456 78` | `12345678` |
| [CV-4](test-vectors.md#cv-4) | `123 456 78x` | `12345678x` |

## Example

`123 456 782` is valid; its compact form is `123456782`.
