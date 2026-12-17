# australia-tax-file-number-with-java

Validate the **Tax File Number (TFN)** of **Australia** in Java.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Java twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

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

Maven:

```xml
<dependency>
  <groupId>io.publicprojects</groupId>
  <artifactId>australia-tax-file-number-with-java</artifactId>
  <version>0.1.0</version>
</dependency>
```

Gradle:

```kotlin
implementation("io.publicprojects:australia-tax-file-number-with-java:0.1.0")
```

The package needs Java 17 or later. Its Java package is `io.publicprojects.australia_tax_file_number` (the JPMS module has the same name), so it can be used alongside the other identifier packages of this family.

## Quick start

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;

// A well-formed value passes.
AustraliaTaxFileNumber.validate("123 456 782"); // Optional.empty
AustraliaTaxFileNumber.isValid("123 456 782"); // true

// A malformed value fails with the rule it broke.
AustraliaTaxFileNumber.validate("\u00a723 456 782"); // Optional[CHARACTERS]
```

## Tutorial

### 1. Validate what the user typed

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

String typed = "123 456 782";
if (AustraliaTaxFileNumber.validate(typed).isEmpty()) {
    // Accept the value.
}
assertTrue(AustraliaTaxFileNumber.isValid(typed));
```

### 2. Tell the user what is wrong

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
        case CHARACTERS -> "This number contains characters that are not allowed.";
        case LENGTH -> "This number has the wrong number of characters.";
        case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
        case DATE -> "The date of birth in this number is not a real date.";
        case STRUCTURE -> "This number does not follow the issuing rules.";
};

Optional<ErrorKind> error = AustraliaTaxFileNumber.validate("\u00a723 456 782");
assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
```

### 3. Keep the validated value

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

AustraliaTaxFileNumber id = AustraliaTaxFileNumber.parse("123 456 782");
assertEquals("123456782", id.value());
assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
```

### 4. Normalize before storing

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

assertEquals("123456782", AustraliaTaxFileNumber.compact("123 456 782"));
```

### 5. Check many values at once

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

List<String> inputs = List.of("123 456 782", "\u00a723 456 782", "");
List<String> accepted = inputs.stream().filter(AustraliaTaxFileNumber::isValid).toList();
assertEquals(List.of("123 456 782"), accepted);

long problems = inputs.stream().map(AustraliaTaxFileNumber::validate).filter(Optional::isPresent).count();
assertEquals(2, problems);
```

### 6. Catch an invalid value

```java
import io.publicprojects.australia_tax_file_number.AustraliaTaxFileNumber;
import io.publicprojects.australia_tax_file_number.ErrorKind;
import io.publicprojects.australia_tax_file_number.IdentifierException;
import java.util.List;
import java.util.Optional;
import static org.junit.jupiter.api.Assertions.*;

IdentifierException thrown = assertThrows(IdentifierException.class, () -> AustraliaTaxFileNumber.parse("\u00a723 456 782"));
assertEquals(ErrorKind.CHARACTERS, thrown.kind());
assertTrue(AustraliaTaxFileNumber.tryParse("\u00a723 456 782").isEmpty());
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `Optional.empty()` |
| `123 456 783` | `Optional.of(ErrorKind.CHECKSUM)` |
| `123 456 78` | `Optional.of(ErrorKind.LENGTH)` |
| `123 456 78x` | `Optional.of(ErrorKind.CHARACTERS)` |
| `§23 456 782` | `Optional.of(ErrorKind.CHARACTERS)` |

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
| `AustraliaTaxFileNumber.validate(String) : Optional<ErrorKind>` | Check a value; on failure, name the rule it broke. |
| `AustraliaTaxFileNumber.isValid(String) : boolean` | Check a value when only yes or no matters. |
| `AustraliaTaxFileNumber.compact(String) : String` | The normalized form that is validated and stored. |
| `AustraliaTaxFileNumber` | A validated value: `parse` (throws), `tryParse` (returns `Optional`), `value`, `toString`, `equals`, `hashCode`, `compareTo`. |
| `ErrorKind` | `CHARACTERS`, `LENGTH`, `CHECKSUM`, `DATE`, `STRUCTURE`; `description()` gives a fixed description. |
| `IdentifierException` | Thrown by `parse`; `kind()` names the rule. Extends `IllegalArgumentException`. |

A null string is a programming error, not invalid data: every method throws `NullPointerException` for it. Full documentation is in the Javadoc.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the Javadoc and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Compiled with `-Xlint:all -Werror`; the class is final and immutable.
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
mvn verify        # compile with all lint warnings as errors, then run the tests
mvn javadoc:javadoc
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
