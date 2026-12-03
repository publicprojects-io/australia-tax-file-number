# Tax File Number (TFN) (Australia)

Validate the **Tax File Number (TFN)** of **Australia** across
15 programming languages, backed by a single language-neutral specification.

## At a glance

| | |
|---|---|
| Country | Australia, ISO 3166 code `AU` |
| Identifier | Tax File Number (TFN) |
| Native name | Tax File Number (TFN) |
| Example | `123 456 782` (compact form `123456782`) |
| Check digit | yes, verified by every package |
| Error kinds reported | `Characters`, `Length`, `Checksum` |

Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

**Where to find it:** Shown on the Australian Taxation Office notice of assessment, payment summaries and superannuation statements; not printed on a card.

## Format and validation rules

**Format:** Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.

**Rules:** Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.

Validation is not verification: a valid value is well formed, not proof that the identifier was
issued or belongs to a particular person.

## Specification

- [Language-neutral specification](../specifications/australia-tax-file-number-with-specifications/spec/index.md)
- [Algorithm (pseudocode)](../specifications/australia-tax-file-number-with-specifications/spec/algorithm.md)
- [Test vectors (JSON)](../specifications/australia-tax-file-number-with-specifications/test-vectors.json)
- [Tax file number](https://en.wikipedia.org/wiki/Tax_file_number)

## Implementations

Every package is standalone, has zero runtime dependencies, and agrees with the Rust reference
crate on every input:

| Language | Package | Documentation | Package spec |
|---|---|---|---|
| C | [`australia-tax-file-number-c`](australia-tax-file-number-c/) | [README](australia-tax-file-number-c/README.md) | [spec](australia-tax-file-number-c/spec/index.md) |
| C++ | [`australia-tax-file-number-cpp`](australia-tax-file-number-cpp/) | [README](australia-tax-file-number-cpp/README.md) | [spec](australia-tax-file-number-cpp/spec/index.md) |
| C# | [`australia-tax-file-number-csharp`](australia-tax-file-number-csharp/) | [README](australia-tax-file-number-csharp/README.md) | [spec](australia-tax-file-number-csharp/spec/index.md) |
| Elixir | [`australia-tax-file-number-elixir`](australia-tax-file-number-elixir/) | [README](australia-tax-file-number-elixir/README.md) | [spec](australia-tax-file-number-elixir/spec/index.md) |
| Go | [`australia-tax-file-number-go`](australia-tax-file-number-go/) | [README](australia-tax-file-number-go/README.md) | [spec](australia-tax-file-number-go/spec/index.md) |
| Java | [`australia-tax-file-number-java`](australia-tax-file-number-java/) | [README](australia-tax-file-number-java/README.md) | [spec](australia-tax-file-number-java/spec/index.md) |
| JavaScript | [`australia-tax-file-number-javascript`](australia-tax-file-number-javascript/) | [README](australia-tax-file-number-javascript/README.md) | [spec](australia-tax-file-number-javascript/spec/index.md) |
| Kotlin | [`australia-tax-file-number-kotlin`](australia-tax-file-number-kotlin/) | [README](australia-tax-file-number-kotlin/README.md) | [spec](australia-tax-file-number-kotlin/spec/index.md) |
| PHP | [`australia-tax-file-number-php`](australia-tax-file-number-php/) | [README](australia-tax-file-number-php/README.md) | [spec](australia-tax-file-number-php/spec/index.md) |
| Python | [`australia-tax-file-number-python`](australia-tax-file-number-python/) | [README](australia-tax-file-number-python/README.md) | [spec](australia-tax-file-number-python/spec/index.md) |
| Ruby | [`australia-tax-file-number-ruby`](australia-tax-file-number-ruby/) | [README](australia-tax-file-number-ruby/README.md) | [spec](australia-tax-file-number-ruby/spec/index.md) |
| Rust | [`australia-tax-file-number-rust`](australia-tax-file-number-rust/) | [README](australia-tax-file-number-rust/README.md) | [spec](australia-tax-file-number-rust/spec/index.md) |
| Swift | [`australia-tax-file-number-swift`](australia-tax-file-number-swift/) | [README](australia-tax-file-number-swift/README.md) | [spec](australia-tax-file-number-swift/spec/index.md) |
| TypeScript | [`australia-tax-file-number-typescript`](australia-tax-file-number-typescript/) | [README](australia-tax-file-number-typescript/README.md) | [spec](australia-tax-file-number-typescript/spec/index.md) |
| Zig | [`australia-tax-file-number-zig`](australia-tax-file-number-zig/) | [README](australia-tax-file-number-zig/README.md) | [spec](australia-tax-file-number-zig/spec/index.md) |

## Privacy and security

A national identifier is personal data. Validate it at the point of entry, store it only where
needed, and keep it out of logs, URLs, analytics, and error messages. None of these packages log,
store, or transmit input, and their errors carry no part of the rejected value.

## License

MIT, Apache-2.0, BSD-3-Clause, GPL-2.0-only, GPL-3.0-only, OGL-UK-3.0, CC-BY-SA-4.0; see [LICENSE.md](../LICENSE.md).
