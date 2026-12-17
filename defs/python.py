# ==== australia-tax-file-number
def _validate_compact(s: str) -> ErrorKind | None:
    # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    shape = _check_digits(s, 9)
    if shape is not None:
        return shape
    # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    # total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if _weighted_sum(_digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0:
        return None
    return ErrorKind.CHECKSUM
# TESTS
def test_checks_nine_digit_weights() -> None:
    expect("123 456 782", None)
    expect("123 456 78", ErrorKind.LENGTH)
    expect("123 456 783", ErrorKind.CHECKSUM)
