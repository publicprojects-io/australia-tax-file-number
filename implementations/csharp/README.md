# PublicProjects.AustraliaTaxFileNumber

Validate the **Tax File Number (TFN)** of **Australia** in C#.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The C# twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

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
dotnet add package PublicProjects.AustraliaTaxFileNumber
```

The package targets .NET 8 or later. Everything is in the `PublicProjects` namespace, under names unique to this identifier, so it can be used alongside the other identifier packages of this family.

## Quick start

```csharp
using PublicProjects;

// A well-formed value passes.
AustraliaTaxFileNumber.Validate("123 456 782"); // null
AustraliaTaxFileNumber.IsValid("123 456 782"); // true

// A malformed value fails with the rule it broke.
AustraliaTaxFileNumber.Validate("\u00a723 456 782"); // AustraliaTaxFileNumberError.Characters
```

## Tutorial

### 1. Validate what the user typed

```csharp
using PublicProjects;
using Xunit;

var typed = "123 456 782";
if (AustraliaTaxFileNumber.Validate(typed) is null)
{
    // Accept the value.
}
Assert.True(AustraliaTaxFileNumber.IsValid(typed));
```

### 2. Tell the user what is wrong

```csharp
using PublicProjects;
using Xunit;

static string Message(AustraliaTaxFileNumberError error) => error switch
{
        AustraliaTaxFileNumberError.Characters => "This number contains characters that are not allowed.",
        AustraliaTaxFileNumberError.Length => "This number has the wrong number of characters.",
        AustraliaTaxFileNumberError.Checksum => "This number looks mistyped: its check digit does not match.",
        AustraliaTaxFileNumberError.Date => "The date of birth in this number is not a real date.",
        AustraliaTaxFileNumberError.Structure => "This number does not follow the issuing rules.",
    _ => "This number is not valid.",
};

var error = AustraliaTaxFileNumber.Validate("\u00a723 456 782");
Assert.Equal("This number contains characters that are not allowed.", error is { } e ? Message(e) : "");
```

### 3. Keep the validated value

```csharp
using PublicProjects;
using Xunit;

static string Record(AustraliaTaxFileNumber id) => $"stored {id.Value.Length} characters";

var id = AustraliaTaxFileNumber.Parse("123 456 782");
Assert.Equal("123456782", id.Value);
Assert.Equal("stored 9 characters", Record(id));
```

### 4. Normalize before storing

```csharp
using PublicProjects;
using Xunit;

Assert.Equal("123456782", AustraliaTaxFileNumber.Compact("123 456 782"));
```

### 5. Check many values at once

```csharp
using PublicProjects;
using Xunit;

string[] inputs = ["123 456 782", "\u00a723 456 782", ""];
var accepted = inputs.Where(AustraliaTaxFileNumber.IsValid).ToArray();
Assert.Equal(new[] { "123 456 782" }, accepted);

var problems = inputs.Select(AustraliaTaxFileNumber.Validate).Where(error => error is not null).ToArray();
Assert.Equal(2, problems.Length);
```

### 6. Catch an invalid value

```csharp
using PublicProjects;
using Xunit;

var thrown = Assert.Throws<AustraliaTaxFileNumberException>(() => AustraliaTaxFileNumber.Parse("\u00a723 456 782"));
Assert.Equal(AustraliaTaxFileNumberError.Characters, thrown.Error);
Assert.False(AustraliaTaxFileNumber.TryParse("\u00a723 456 782", out _));
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `null` |
| `123 456 783` | `AustraliaTaxFileNumberError.Checksum` |
| `123 456 78` | `AustraliaTaxFileNumberError.Length` |
| `123 456 78x` | `AustraliaTaxFileNumberError.Characters` |
| `§23 456 782` | `AustraliaTaxFileNumberError.Characters` |

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Validation rules

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `AustraliaTaxFileNumberError.Characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `AustraliaTaxFileNumberError.Length` | too few or too many characters once separators are removed | `123 456 78` |
| `AustraliaTaxFileNumberError.Checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `AustraliaTaxFileNumber.Validate(string) : AustraliaTaxFileNumberError?` | Check a value; on failure, name the rule it broke. |
| `AustraliaTaxFileNumber.IsValid(string?) : bool` | Check a value when only yes or no matters. |
| `AustraliaTaxFileNumber.Compact(string) : string` | The normalized form that is validated and stored. |
| `AustraliaTaxFileNumber` | A validated value: `Parse` (throws), `TryParse`, `Value`, `ToString`, equality; implements `IParsable`. |
| `AustraliaTaxFileNumberError` | `Characters`, `Length`, `Checksum`, `Date`, `Structure`. |
| `AustraliaTaxFileNumber.Describe(AustraliaTaxFileNumberError) : string` | A fixed description of each error kind. |
| `AustraliaTaxFileNumberException` | Thrown by `Parse`; `Error` names the rule. Extends `FormatException`. |

A null string is a programming error, not invalid data: `Validate`, `Compact` and `Parse` throw `ArgumentNullException`, while `IsValid` and `TryParse` return false. Full documentation is in the XML documentation comments.

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the XML documentation and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Nullable reference types, warnings as errors, and the recommended .NET analyzers; trimming- and AOT-compatible.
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
dotnet test     # unit tests, worked examples and the README examples
dotnet pack -c Release
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
