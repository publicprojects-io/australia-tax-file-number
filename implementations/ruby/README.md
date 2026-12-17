# australia-tax-file-number-with-ruby

Validate the **Tax File Number (TFN)** of **Australia** in Ruby.

- No runtime dependencies.
- One function to check a value, one type to carry a checked value.
- Every error names the rule that failed.
- Rules and worked examples are written down in a [specification](spec/index.md).
- The Ruby twin of the Rust crate [`australia-tax-file-number`](https://github.com/publicprojects-io/australia-tax-file-number/tree/main/implementations/rust): same rules, same results.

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
gem install publicprojects-australia-tax-file-number
```

Or in a Gemfile:

```ruby
gem "publicprojects-australia-tax-file-number"
```

The gem needs Ruby 3.0 or later and has no dependencies. Load it with `require "publicprojects/australia_tax_file_number"`; everything lives in the module `PublicProjects::AustraliaTaxFileNumber`, so gems of this family can be loaded together.

## Quick start

```ruby
require "publicprojects/australia_tax_file_number"

# A well-formed value passes.
PublicProjects::AustraliaTaxFileNumber.validate("123 456 782") # => nil
PublicProjects::AustraliaTaxFileNumber.valid?("123 456 782") # => true

# A malformed value fails with the rule it broke.
PublicProjects::AustraliaTaxFileNumber.validate("§23 456 782") # => :characters
```

## Tutorial

### 1. Validate what the user typed

```ruby
require "publicprojects/australia_tax_file_number"

typed = "123 456 782"
PublicProjects::AustraliaTaxFileNumber.validate(typed) # => nil
PublicProjects::AustraliaTaxFileNumber.valid?(typed) # => true
```

### 2. Tell the user what is wrong

```ruby
require "publicprojects/australia_tax_file_number"

messages = {
  characters: "This number contains characters that are not allowed.",
  length: "This number has the wrong number of characters.",
  checksum: "This number looks mistyped: its check digit does not match.",
  date: "The date of birth in this number is not a real date.",
  structure: "This number does not follow the issuing rules."
}

error = PublicProjects::AustraliaTaxFileNumber.validate("§23 456 782")
error # => :characters
messages.fetch(error) # => "This number contains characters that are not allowed."
```

### 3. Keep the validated value

```ruby
require "publicprojects/australia_tax_file_number"

number = PublicProjects::AustraliaTaxFileNumber::Identifier.parse("123 456 782")
number.value # => "123456782"
number.to_s # => "123456782"
"stored #{number.value.length} characters" # => "stored 9 characters"
```

### 4. Normalize before storing

```ruby
require "publicprojects/australia_tax_file_number"

PublicProjects::AustraliaTaxFileNumber.compact("123 456 782") # => "123456782"
```

### 5. Check many values at once

```ruby
require "publicprojects/australia_tax_file_number"

inputs = ["123 456 782", "§23 456 782", ""]
inputs.select { |value| PublicProjects::AustraliaTaxFileNumber.valid?(value) } # => ["123 456 782"]
inputs.count { |value| PublicProjects::AustraliaTaxFileNumber.validate(value) } # => 2
```

### 6. Catch an invalid value

```ruby
require "publicprojects/australia_tax_file_number"

error =
  begin
    PublicProjects::AustraliaTaxFileNumber::Identifier.parse("§23 456 782")
  rescue PublicProjects::AustraliaTaxFileNumber::Error => e
    e
  end
error.kind # => :characters
error.message # => "characters that cannot appear in this identifier"
PublicProjects::AustraliaTaxFileNumber.describe(:characters) # => "characters that cannot appear in this identifier"

PublicProjects::AustraliaTaxFileNumber::Identifier.try_parse("§23 456 782") # => nil
```

## Examples

Every row below is a test in this package.

| Input | Result |
|---|---|
| `123 456 782` | `nil` |
| `123 456 783` | `:checksum` |
| `123 456 78` | `:length` |
| `123 456 78x` | `:characters` |
| `§23 456 782` | `:characters` |

## Format

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

## Validation rules

Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

The rules run in order, and the first one broken is reported:

| Kind | Meaning for this identifier | Example input |
|---|---|---|
| `:characters` | a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol | `123 456 78x` |
| `:length` | too few or too many characters once separators are removed | `123 456 78` |
| `:checksum` | the check digit or check letter does not match the rest of the number, which usually means a typing mistake | `123 456 783` |

Nothing is repaired: a value is never trimmed, padded, re-cased or guessed. A value that breaks a
rule is reported, so the person who typed it can correct it.

## API

| Item | Purpose |
|---|---|
| `PublicProjects::AustraliaTaxFileNumber.validate(value) -> Symbol or nil` | Check a value; on failure, name the rule it broke. |
| `PublicProjects::AustraliaTaxFileNumber.valid?(value) -> true or false` | Check a value when only yes or no matters. |
| `PublicProjects::AustraliaTaxFileNumber.compact(value) -> String` | The normalized form that is validated and stored. |
| `PublicProjects::AustraliaTaxFileNumber.describe(kind) -> String` | A fixed description of an error kind. |
| `PublicProjects::AustraliaTaxFileNumber::Identifier` | A validated, frozen value: `.parse(value)` or `.new(value)` (raise `Error`), `.try_parse(value)` (returns `nil`), `#value`, `#to_s`; `==`, `eql?`, `hash` and `<=>` use the compact form. |
| `PublicProjects::AustraliaTaxFileNumber::Error` | Raised by `parse`; `#kind` names the rule (`:characters`, `:length`, `:checksum`, `:date`, `:structure`). Subclass of `ArgumentError`. |
| `PublicProjects::AustraliaTaxFileNumber::KINDS` | The five error kinds, in order. |

A value that is not a `String` is a programming error, not invalid data: every function raises `TypeError` for it. Input is read as UTF-8: a string in another encoding is converted, and invalid bytes never raise (they are reported as `:characters` like any other character outside the scheme). Full documentation is in the YARD comments (`yard doc`).

## Design

- **Specification first.** [spec/index.md](spec/index.md) is the contract. A change to a rule
  changes the spec, the code, the YARD documentation comments and the tests together.
- **Report, never repair.** Invalid input is reported, not corrected.
- **Total.** Validation returns for every string, including empty strings and any Unicode. A
  test feeds it multi-byte characters at every position.
- **Standalone.** No runtime dependencies, and no code shared with the other identifier
  packages in its family: it carries its own copy of every helper it uses.
- **Strict.** Warning-free under `ruby -w`; frozen string literals; ASCII-only character tests (explicit ranges such as `[0-9]`, never `[[:digit:]]`, which accepts other scripts), as the Rust crate's byte tests.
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
rake test               # unit tests, worked examples and the README examples
ruby -wc lib/**/*.rb     # syntax and warnings
gem build *.gemspec
```

## References

- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)
- [Specification](spec/index.md)
- Lily Design System `australia-tax-file-number-input` and `australia-tax-file-number-view` components, whose documented format
  and validator this package follows.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](LICENSE.md).
