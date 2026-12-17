// ==== australia-tax-file-number
// EXAMPLE: "123 456 782"
/// Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
fn validate_compact(s: &str) -> Result<(), E> {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    check_digits(s, &[9])?;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if weighted_sum(&digits_of(s), &[1, 4, 3, 7, 5, 8, 6, 9, 10]).is_multiple_of(11) {
        Ok(())
    } else {
        Err(E::Checksum)
    }
}
// TESTS
#[test]
fn checks_nine_digit_weights() {
    assert_eq!(validate("123 456 782"), Ok(()));
    assert_eq!(validate("123 456 78"), Err(E::Length));
    assert_eq!(validate("123 456 783"), Err(E::Checksum));
}
