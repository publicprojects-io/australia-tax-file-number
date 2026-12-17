---
title: "Test vectors: Tax File Number (TFN) (Australia)"
identifier: australia-tax-file-number
version: 0.1.1
status: accepted
---

# Test vectors: Tax File Number (TFN) (Australia)

Every row is a test that an implementation MUST pass ([REQ-30](requirements.md#req-30),
[REQ-31](requirements.md#req-31)). The same vectors are in
[test-vectors.json](../test-vectors.json). Each comes from the reference implementation's
documentation and tests and is checked against it. Inputs are shown in backticks;
"(empty string)" is the empty string, and `\|` stands for a vertical bar.

## Worked examples

`Expected` is `Ok` (valid) or the error kind `validate(input)` reports. `Compact form` is
`compact(input)`.

| ID | Input | Expected | Compact form |
|---|---|---|---|
| <a id="tv-1"></a>TV-1 | `123 456 782` | `Ok` | `123456782` |
| <a id="tv-2"></a>TV-2 | `123 456 783` | `Checksum` | `123456783` |
| <a id="tv-3"></a>TV-3 | `123 456 78` | `Length` | `12345678` |
| <a id="tv-4"></a>TV-4 | `123 456 78x` | `Characters` | `12345678x` |
| <a id="tv-5"></a>TV-5 | `§23 456 782` | `Characters` | `§23456782` |

## Compact examples

| ID | Input | `compact(input)` |
|---|---|---|
| <a id="cv-1"></a>CV-1 | `123 456 782` | `123456782` |
| <a id="cv-2"></a>CV-2 | `123 456 783` | `123456783` |
| <a id="cv-3"></a>CV-3 | `123 456 78` | `12345678` |
| <a id="cv-4"></a>CV-4 | `123 456 78x` | `12345678x` |
