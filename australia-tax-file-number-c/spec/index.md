# Spec: Tax File Number (TFN) (Australia) — C

- **Package**: `australia-tax-file-number-with-c`
- **Source**: [`src/australia_tax_file_number.c`](../src/australia_tax_file_number.c)
- **Status**: implemented
- **Twin**: the Rust crate `australia-tax-file-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `australia-tax-file-number` components and validator; [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)

This file is the contract for the package and the source of truth. Where the code, the
Doxygen comments, the README or the tests disagree with it, this file wins: fix the other file, or
change this spec on purpose and bring the others, and the Rust twin, into line in the same change.

## Identifier

| | |
|---|---|
| Country | Australia |
| ISO 3166 code | `AU` |
| Identifier | Tax File Number (TFN) |
| Native name | Tax File Number (TFN) |
| Check digit | yes |

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

Where a person finds it: Shown on the Australian Taxation Office notice of assessment, payment summaries and superannuation statements; not printed on a card.

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Normalization

### `size_t australia_tax_file_number_compact(const char *value, char *out, size_t out_size)`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; `NULL` compacts to the empty string; returns the full length and writes at most `out_size` bytes, NUL included.
- Idempotent: `compact(compact(x)) == compact(x)`.

| Input | `compact` |
|---|---|
| `123 456 782` | `123456782` |
| `123 456 783` | `123456783` |
| `123 456 78` | `12345678` |
| `123 456 78x` | `12345678x` |

## Contract

### `australia_tax_file_number_result australia_tax_file_number_validate(const char *value)`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
- The rules are tried in this order and the first broken is returned:

1. `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `AUSTRALIA_TAX_FILE_NUMBER_LENGTH`: too few or too many characters once separators are removed.
3. `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `AUSTRALIA_TAX_FILE_NUMBER_OK` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `AUSTRALIA_TAX_FILE_NUMBER_OK`, `Err(Error::K)` ↔ `AUSTRALIA_TAX_FILE_NUMBER_K`).

- `australia_tax_file_number_validate` returns `AUSTRALIA_TAX_FILE_NUMBER_OK` (zero) or exactly one of the five error kinds; `NULL` gives `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS`.
- `australia_tax_file_number_is_valid(x)` is true exactly when `australia_tax_file_number_validate(x)` is `AUSTRALIA_TAX_FILE_NUMBER_OK`.
- `australia_tax_file_number_compact(x, out, size)` returns the length of the compact form and, when `out` is not `NULL` and `size` is not zero, writes as much of it as fits followed by a NUL (as `snprintf` does); `out` may be `NULL` (then nothing is written).
- `australia_tax_file_number_parse(x, &v)` returns what `australia_tax_file_number_validate(x)` returns; on `AUSTRALIA_TAX_FILE_NUMBER_OK`, `v.compact` holds the compact form, otherwise the empty string.
- `australia_tax_file_number_describe(k)` returns the fixed description of `k`, the same text as the Rust crate's `Display`.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` | `characters that cannot appear in this identifier` | yes |
| `AUSTRALIA_TAX_FILE_NUMBER_LENGTH` | `the wrong number of characters` | yes |
| `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM` | `the check digit or check letter does not match` | yes |
| `AUSTRALIA_TAX_FILE_NUMBER_DATE` | `an embedded date that is not a real calendar date` | no |
| `AUSTRALIA_TAX_FILE_NUMBER_STRUCTURE` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123 456 782` | `AUSTRALIA_TAX_FILE_NUMBER_OK` |
| `123 456 783` | `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM` |
| `123 456 78` | `AUSTRALIA_TAX_FILE_NUMBER_LENGTH` |
| `123 456 78x` | `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` |
| `§23 456 782` | `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` |

## Invariants

- Pure: no I/O, no global state, no locale; the same input always gives the same result.
- Total: no string makes validation fail with anything other than an error kind, including empty
  strings, multi-byte characters at any position and strings of any length.
- No runtime dependencies, no code shared with other packages.
- Errors never echo the input.

## Out of scope

- Whether the identifier was issued, is current, or belongs to a particular person.
- Formatting an identifier for display with separators.
- Other identifiers issued by the same authority with a different shape.

## Change workflow

A change to a rule, a signature or an error condition updates, together and in the same change:

1. this file, and the Rust twin's spec;
2. the code in `src/australia_tax_file_number.c`, and the Rust twin's;
3. the Doxygen comments and the README;
4. the tests, including the worked examples table above.

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` component documentation.
