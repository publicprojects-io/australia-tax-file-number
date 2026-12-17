# australia-tax-file-number-with-go

Validate the **Tax File Number (TFN)** of **Australia** in Go.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Go twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

## Introduction

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

**Where to find it:** Shown on the Australian Taxation Office notice of assessment, payment summaries and superannuation statements; not printed on a card.

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Tax File Number (TFN) |
| Native name | Tax File Number (TFN) |
| Check digit | yes, verified by this package |

People mistype identifiers. A check digit, where the scheme has one, catches most single-digit
mistakes and swapped neighbours; format and date rules catch much of the rest. Validating at
the point of entry turns a silent data-quality problem into an immediate, specific message.

Validation is not verification. A valid value is well formed; only the issuing authority can say
whether it was issued, and to whom.

## Installation

```sh
go get github.com/publicprojects-io/australia-tax-file-number/implementations/go
```

The module needs Go 1.22 or later. Import it as `australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"`.

## Quick start

```go
// A well-formed value passes.
australia_tax_file_number.Validate("123 456 782") // nil
australia_tax_file_number.IsValid("123 456 782") // true

// A malformed value fails with the rule it broke.
errors.Is(australia_tax_file_number.Validate("§23 456 782"), australia_tax_file_number.Characters) // true
```

## Tutorial

### 1. Validate what the user typed

```go
package main

import (
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	typed := "123 456 782"
	if err := australia_tax_file_number.Validate(typed); err == nil {
		// Accept the value.
		fmt.Println("accepted")
	}
	// Output:
	// accepted
}
```

### 2. Tell the user what is wrong

```go
package main

import (
	"errors"
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	message := func(err error) string {
		switch {
		case errors.Is(err, australia_tax_file_number.Characters):
			return "This number contains characters that are not allowed."
		case errors.Is(err, australia_tax_file_number.Length):
			return "This number has the wrong number of characters."
		case errors.Is(err, australia_tax_file_number.Checksum):
			return "This number looks mistyped: its check digit does not match."
		case errors.Is(err, australia_tax_file_number.Date):
			return "The date of birth in this number is not a real date."
		case errors.Is(err, australia_tax_file_number.Structure):
			return "This number does not follow the issuing rules."
		}
		return "This number is not valid."
	}

	fmt.Println(message(australia_tax_file_number.Validate("§23 456 782")))
	// Output:
	// This number contains characters that are not allowed.
}
```

### 3. Keep the validated value

```go
package main

import (
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	id, err := australia_tax_file_number.Parse("123 456 782")
	if err != nil {
		panic(err)
	}
	fmt.Println(id)
	fmt.Printf("stored %d characters\n", len(id.String()))
	// Output:
	// 123456782
	// stored 9 characters
}
```

### 4. Normalize before storing

```go
package main

import (
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	fmt.Println(australia_tax_file_number.Compact("123 456 782"))
	// Output:
	// 123456782
}
```

### 5. Check many values at once

```go
package main

import (
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	inputs := []string{"123 456 782", "§23 456 782", ""}
	var accepted []string
	problems := 0
	for _, value := range inputs {
		if australia_tax_file_number.IsValid(value) {
			accepted = append(accepted, value)
		} else {
			problems++
		}
	}
	fmt.Println(len(accepted), problems)
	// Output:
	// 1 2
}
```

### 6. Catch an invalid value

```go
package main

import (
	"errors"
	"fmt"

	australia_tax_file_number "github.com/publicprojects-io/australia-tax-file-number/implementations/go"
)

func main() {
	_, err := australia_tax_file_number.Parse("§23 456 782")
	var kind australia_tax_file_number.ErrorKind
	fmt.Println(errors.As(err, &kind), kind == australia_tax_file_number.Characters)
	fmt.Println(err)
	// Output:
	// true true
	// characters that cannot appear in this identifier
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `nil` |
| `123 456 783` | `australia_tax_file_number.Checksum` |
| `123 456 78` | `australia_tax_file_number.Length` |
| `123 456 78x` | `australia_tax_file_number.Characters` |
| `§23 456 782` | `australia_tax_file_number.Characters` |

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Validation rules

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `Length` | too few or too many characters once separators are removed | `123 456 78` |
| `Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `Validate(value string) error` | Check a value; on failure, return the `ErrorKind` of the rule it broke. |
| `IsValid(value string) bool` | Check a value when only yes or no matters. |
| `Compact(value string) string` | The normalized form that is validated and stored. |
| `AustraliaTaxFileNumber` | A validated value: `Parse` (returns an error), `String`, `MarshalText`, `UnmarshalText`; comparable with `==`. |
| `ErrorKind` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`; implements `error`, so `errors.Is` and `errors.As` work. |

Every exported function is total over strings: none panics. Full documentation is in the Go doc comments (`go doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Go doc comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** `go vet` clean; byte-level ASCII tests, as the Rust crate's.
- **Same as Rust.** Results match the Rust crate `australia-tax-file-number` for every input.

## Privacy and security

A national identifier is personal data, and in many countries a sensitive one. Validate it where
it is entered; store it only where it is needed; keep it out of logs, URLs, analytics and error
messages. This package never logs, stores or transmits anything, and its errors carry no part
of the input.

## Limitations

- A valid value is well formed, not necessarily issued, current or belonging to the person who
  presents it. Only the issuing authority can confirm that.
- Only published rules are applied. The check digit is verified.
- Rules follow the scheme as documented in the references below; issuing practice can change.

## Development

```sh
go test ./...   # unit tests, worked examples and the README examples
go vet ./...
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
