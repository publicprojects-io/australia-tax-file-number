// ==== australia-tax-file-number
inline std::optional<error_kind> validate_compact(std::string_view s) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (auto e = check_digits(s, {9})) {
        return e;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weighted_sum(digits_of(s), {1, 4, 3, 7, 5, 8, 6, 9, 10}) % 11 == 0) {
        return std::nullopt;
    }
    return error_kind::checksum;
}
// TESTS
void test_checks_nine_digit_weights() {
    expect("123 456 782", std::nullopt);
    expect("123 456 78", error_kind::length);
    expect("123 456 783", error_kind::checksum);
}
