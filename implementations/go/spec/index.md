# Spec: Tax File Number (TFN) (Australia) — Go

- **Package**: `github.com/publicprojects-io/australia-tax-file-number/implementations/go`
- **Source**: [`australia_tax_file_number.go`](../australia_tax_file_number.go)
- **Status**: implemented
- **Twin**: the Rust crate `australia-tax-file-number`, whose spec has the same rules and worked examples
- **Rules source**: Lily Design System `australia-tax-file-number` components and validator; [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)

This file is the contract for the package and the source of truth. Where the code, the
Go doc comments, the README or the tests disagree with it, this file wins: fix the other file, or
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

### `Compact(value string) string`

- The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
- Total over strings; never panics.
- Idempotent: `Compact(Compact(x)) == Compact(x)`.

| Input | `compact` |
|---|---|
| `123 456 782` | `123456782` |
| `123 456 783` | `123456783` |
| `123 456 78` | `12345678` |
| `123 456 78x` | `12345678x` |

## Contract

### `Validate(value string) error`

- Validates the compact form; therefore validating `x` and validating `compact(x)` agree.
- Rules: Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
- The rules are tried in this order and the first broken is returned:

1. `Characters`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
2. `Length`: too few or too many characters once separators are removed.
3. `Checksum`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.

- Nothing is repaired: no trimming to length, padding, re-casing or guessing.
- `nil` means well formed, not issued.
- For every string, the result is the same as the Rust crate's `validate`
  (`Ok(())` ↔ `nil`, `Err(Error::K)` ↔ the `ErrorKind` constant `K`).

- `Validate` returns either `nil` or an `ErrorKind` value.
- `IsValid(x)` is true exactly when `Validate(x)` is nil.
- `Parse(x)` returns the error `e` exactly when `Validate(x)` returns `e`; otherwise a `AustraliaTaxFileNumber` holding `Compact(x)`.
- `AustraliaTaxFileNumber.String()` and `MarshalText` give the compact form; `UnmarshalText` validates as `Parse` does; two values are `==` when their compact forms are equal.
- The zero `AustraliaTaxFileNumber` holds an empty string and was never validated.

### Error kinds

| Kind | Description | Reachable in this package |
|---|---|---|
| `Characters` | `characters that cannot appear in this identifier` | yes |
| `Length` | `the wrong number of characters` | yes |
| `Checksum` | `the check digit or check letter does not match` | yes |
| `Date` | `an embedded date that is not a real calendar date` | no |
| `Structure` | `a structural rule of the scheme is broken` | no |

No error carries any part of the input.

## Worked examples

Each row is asserted by the package's tests, and by the Rust twin's.

| Input | Result |
|---|---|
| `123 456 782` | `nil` |
| `123 456 783` | `australia_tax_file_number.Checksum` |
| `123 456 78` | `australia_tax_file_number.Length` |
| `123 456 78x` | `australia_tax_file_number.Characters` |
| `§23 456 782` | `australia_tax_file_number.Characters` |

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
2. the code in `australia_tax_file_number.go`, and the Rust twin's;
3. the Go doc comments and the README;
4. the tests, including the worked examples table above.

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` component documentation.
