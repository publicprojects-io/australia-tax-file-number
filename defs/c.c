// ==== australia-tax-file-number
static E validate_compact(const char *s, size_t n) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    E r = check_digits(s, n, (const size_t[]){9}, 1);
    if (r != E_OK) {
        return r;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    uint32_t d[9];
    digits_of(s, n, d);
    if (weighted_sum(d, 9, (const uint32_t[]){1, 4, 3, 7, 5, 8, 6, 9, 10}, 9) % 11 == 0) {
        return E_OK;
    }
    return E_CHECKSUM;
}
// TESTS
static void test_checks_nine_digit_weights(void) {
    expect("123 456 782", E_OK);
    expect("123 456 78", E_LENGTH);
    expect("123 456 783", E_CHECKSUM);
}
