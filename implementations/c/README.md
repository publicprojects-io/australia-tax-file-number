# australia-tax-file-number-with-c

Validate the **Tax File Number (TFN)** of **Australia** in C.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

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

Copy `include/australia_tax_file_number.h` and `src/australia_tax_file_number.c` into your project, or build the static library:

```sh
make            # build/libaustralia_tax_file_number.a
make test       # unit tests, worked examples, README examples, and a sanitizer run
```

or with CMake:

```sh
cmake -S . -B build/cmake && cmake --build build/cmake && ctest --test-dir build/cmake
```

The library needs a C11 compiler and nothing else: no allocation in the common case, no global state, no locale. Include it as `#include "australia_tax_file_number.h"`.

## Quick start

```c
#include "australia_tax_file_number.h"

/* A well-formed value passes. */
australia_tax_file_number_validate("123 456 782"); /* AUSTRALIA_TAX_FILE_NUMBER_OK */
australia_tax_file_number_is_valid("123 456 782"); /* true */

/* A malformed value fails with the rule it broke. */
australia_tax_file_number_validate("§23 456 782"); /* AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS */
```

## Tutorial

### 1. Validate what the user typed

```c
#include <assert.h>
#include "australia_tax_file_number.h"

void example_validate(void) {
    const char *typed = "123 456 782";
    if (australia_tax_file_number_validate(typed) == AUSTRALIA_TAX_FILE_NUMBER_OK) {
        /* Accept the value. */
    }
    assert(australia_tax_file_number_is_valid(typed));
}
```

### 2. Tell the user what is wrong

```c
#include <assert.h>
#include <string.h>
#include "australia_tax_file_number.h"

static const char *message(australia_tax_file_number_result result) {
    switch (result) {
    case AUSTRALIA_TAX_FILE_NUMBER_OK:
        return "";
    case AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS:
        return "This number contains characters that are not allowed.";
    case AUSTRALIA_TAX_FILE_NUMBER_LENGTH:
        return "This number has the wrong number of characters.";
    case AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM:
        return "This number looks mistyped: its check digit does not match.";
    case AUSTRALIA_TAX_FILE_NUMBER_DATE:
        return "The date of birth in this number is not a real date.";
    case AUSTRALIA_TAX_FILE_NUMBER_STRUCTURE:
        return "This number does not follow the issuing rules.";
    }
    return "This number is not valid.";
}

void example_message(void) {
    assert(strcmp(message(australia_tax_file_number_validate("§23 456 782")), "This number contains characters that are not allowed.") == 0);
}
```

### 3. Keep the validated value

```c
#include <assert.h>
#include <string.h>
#include "australia_tax_file_number.h"

void example_parse(void) {
    australia_tax_file_number_value id;
    if (australia_tax_file_number_parse("123 456 782", &id) == AUSTRALIA_TAX_FILE_NUMBER_OK) {
        /* id.compact holds the compact form, ready to store. */
        assert(strcmp(id.compact, "123456782") == 0);
    }
}
```

### 4. Normalize before storing

```c
#include <assert.h>
#include <string.h>
#include "australia_tax_file_number.h"

void example_compact(void) {
    char out[64];
    /* Returns the length the compact form needs, like snprintf. */
    size_t needed = australia_tax_file_number_compact("123 456 782", out, sizeof out);
    assert(needed < sizeof out);
    assert(strcmp(out, "123456782") == 0);
}
```

### 5. Check many values at once

```c
#include <assert.h>
#include "australia_tax_file_number.h"

void example_many(void) {
    const char *inputs[] = {"123 456 782", "§23 456 782", ""};
    size_t accepted = 0;
    size_t problems = 0;
    for (size_t i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        if (australia_tax_file_number_is_valid(inputs[i])) {
            accepted++;
        } else {
            problems++;
        }
    }
    assert(accepted == 1 && problems == 2);
}
```

### 6. Describe an invalid value

```c
#include <assert.h>
#include <string.h>
#include "australia_tax_file_number.h"

void example_describe(void) {
    australia_tax_file_number_result result = australia_tax_file_number_validate("§23 456 782");
    assert(result == AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS);
    /* The description names the rule; it never contains any part of the input. */
    assert(strcmp(australia_tax_file_number_describe(result), "characters that cannot appear in this identifier") == 0);
}
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `AUSTRALIA_TAX_FILE_NUMBER_OK` |
| `123 456 783` | `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM` |
| `123 456 78` | `AUSTRALIA_TAX_FILE_NUMBER_LENGTH` |
| `123 456 78x` | `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` |
| `§23 456 782` | `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` |

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Validation rules

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `AUSTRALIA_TAX_FILE_NUMBER_LENGTH` | too few or too many characters once separators are removed | `123 456 78` |
| `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `australia_tax_file_number_result australia_tax_file_number_validate(const char *value)` | Check a value: `AUSTRALIA_TAX_FILE_NUMBER_OK`, or the kind of the first rule it broke. |
| `bool australia_tax_file_number_is_valid(const char *value)` | Check a value when only yes or no matters. |
| `size_t australia_tax_file_number_compact(const char *value, char *out, size_t out_size)` | Write the normalized form that is validated and stored; returns the length it needs, like `snprintf`. |
| `australia_tax_file_number_validate_n`, `australia_tax_file_number_is_valid_n`, `australia_tax_file_number_compact_n` | The same, for a string given by pointer and length (which may hold NUL bytes). |
| `australia_tax_file_number_result australia_tax_file_number_parse(const char *value, australia_tax_file_number_value *out)` | Validate and keep the compact form in a `australia_tax_file_number_value`. |
| `const char *australia_tax_file_number_describe(australia_tax_file_number_result result)` | A short description of the rule, which never contains any part of the input. |
| `australia_tax_file_number_result` | `AUSTRALIA_TAX_FILE_NUMBER_OK` (0), `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS`, `AUSTRALIA_TAX_FILE_NUMBER_LENGTH`, `AUSTRALIA_TAX_FILE_NUMBER_CHECKSUM`, `AUSTRALIA_TAX_FILE_NUMBER_DATE`, `AUSTRALIA_TAX_FILE_NUMBER_STRUCTURE`. |

Every function is total over NUL-terminated strings, of any length and any bytes, and never reads or writes out of bounds. A `NULL` value is rejected as `AUSTRALIA_TAX_FILE_NUMBER_CHARACTERS` (and compacts to the empty string). Every public symbol starts with `australia_tax_file_number_` or `AUSTRALIA_TAX_FILE_NUMBER_`, so this library links together with the other libraries of its family. Full documentation is in the Doxygen comments of `include/australia_tax_file_number.h`.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Doxygen comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Built with `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion`, and tested under AddressSanitizer and UndefinedBehaviorSanitizer; byte-level ASCII tests, as the Rust crate's.
- **No allocation in the common case.** The compact form is built in a 256-byte stack buffer; only a compact form longer than that (far beyond any identifier) is built on the heap, so even a very long string gets exactly the Rust crate's answer.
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
make test    # unit tests, worked examples, README examples, sanitizer run
make clean
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
