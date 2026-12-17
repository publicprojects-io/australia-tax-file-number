---
title: "Identifier: Tax File Number (TFN) (Australia)"
identifier: australia-tax-file-number
version: 0.1.1
status: accepted
---

# Identifier: Tax File Number (TFN) (Australia)

| | |
|---|---|
| Country | Australia |
| Country (native) | Australia |
| ISO 3166 code | `AU` |
| Identifier | Tax File Number (TFN) |
| Native name | Tax File Number (TFN) |
| Check digit | yes, verified by `validate` |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

## Description

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Where it is found

Shown on the Australian Taxation Office notice of assessment, payment summaries and superannuation statements; not printed on a card.

## Validation is not verification

A value that passes `validate` is well formed. Only the issuing authority can say whether it was
issued, whether it is current, and to whom it belongs.

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator the family follows.
- The reference implementation, the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust).
