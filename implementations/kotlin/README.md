# australia-tax-file-number-with-kotlin

Validate the **Tax File Number (TFN)** of **Australia** in Kotlin.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Kotlin twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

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

Gradle (Kotlin DSL):

```kotlin
implementation("io.publicprojects:australia-tax-file-number-with-kotlin:0.1.0")
```

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>australia-tax-file-number-with-kotlin</artifactId>
  <version>0.1.0</version>
</dependency>
```

The package targets the JVM, Java 17 or later, and its only runtime dependency is the Kotlin standard library. Its Kotlin package is `io.publicprojects.australia_tax_file_number`, so it can be used alongside the other identifier packages of this family. It is usable from Java too: the companion functions are `@JvmStatic`.

## Quick start

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber

// A well-formed value passes.
AustraliaTaxFileNumber.validate("123 456 782") // null
AustraliaTaxFileNumber.isValid("123 456 782") // true

// A malformed value fails with the rule it broke.
AustraliaTaxFileNumber.validate("\u00a723 456 782") // ErrorKind.CHARACTERS
```

## Tutorial

### 1. Validate what the user typed

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

val typed = "123 456 782"
if (AustraliaTaxFileNumber.validate(typed) == null) {
    // Accept the value.
}
assertTrue(AustraliaTaxFileNumber.isValid(typed))
```

### 2. Tell the user what is wrong

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

fun message(error: ErrorKind): String = when (error) {
    ErrorKind.CHARACTERS -> "This number contains characters that are not allowed."
    ErrorKind.LENGTH -> "This number has the wrong number of characters."
    ErrorKind.CHECKSUM -> "This number looks mistyped: its check digit does not match."
    ErrorKind.DATE -> "The date of birth in this number is not a real date."
    ErrorKind.STRUCTURE -> "This number does not follow the issuing rules."
}

val error = AustraliaTaxFileNumber.validate("\u00a723 456 782")
assertEquals("This number contains characters that are not allowed.", error?.let { message(it) })
```

### 3. Keep the validated value

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

val id = AustraliaTaxFileNumber.parse("123 456 782")
assertEquals("123456782", id.value)
assertEquals("stored 9 characters", "stored ${id.value.length} characters")
```

### 4. Normalize before storing

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

assertEquals("123456782", AustraliaTaxFileNumber.compact("123 456 782"))
```

### 5. Check many values at once

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

val inputs = listOf("123 456 782", "\u00a723 456 782", "")
val accepted = inputs.filter { AustraliaTaxFileNumber.isValid(it) }
assertEquals(listOf("123 456 782"), accepted)

val problems = inputs.mapNotNull { AustraliaTaxFileNumber.validate(it) }
assertEquals(2, problems.size)
```

### 6. Catch an invalid value

```kotlin
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber
import io.publicprojects.australia_tax_file_number.ErrorKind
import io.publicprojects.australia_tax_file_number.IdentifierException
import kotlin.test.*

val thrown = assertFailsWith<IdentifierException> { AustraliaTaxFileNumber.parse("\u00a723 456 782") }
assertEquals(ErrorKind.CHARACTERS, thrown.kind)
assertNull(AustraliaTaxFileNumber.parseOrNull("\u00a723 456 782"))
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `null` |
| `123 456 783` | `ErrorKind.CHECKSUM` |
| `123 456 78` | `ErrorKind.LENGTH` |
| `123 456 78x` | `ErrorKind.CHARACTERS` |
| `§23 456 782` | `ErrorKind.CHARACTERS` |

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Validation rules

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `ErrorKind.CHARACTERS` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `ErrorKind.LENGTH` | too few or too many characters once separators are removed | `123 456 78` |
| `ErrorKind.CHECKSUM` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AustraliaTaxFileNumber.validate(value: String): ErrorKind?` | Check a value; on failure, name the rule it broke (`null` means valid). |
| `AustraliaTaxFileNumber.isValid(value: String): Boolean` | Check a value when only yes or no matters. |
| `AustraliaTaxFileNumber.compact(value: String): String` | The normalized form that is validated and stored. |
| `AustraliaTaxFileNumber` | A validated value: `parse` (throws), `parseOrNull`, `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind` names the rule. Extends `IllegalArgumentException`. |

Parameters are non-null `String`s; a Java caller passing null gets a `NullPointerException`, a programming error rather than invalid data. Full documentation is in the KDoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the KDoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with all warnings as errors; `AustraliaTaxFileNumber` is a final, immutable class (a plain class rather than a value class, so that Java callers see ordinary, unmangled method names).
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
mvn verify        # compile with all warnings (and -Wextra checks) as errors, then run the tests
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
