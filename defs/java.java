// ==== australia-tax-file-number
private static ErrorKind validateCompact(String s) {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    ErrorKind shape = checkDigits(s, 9);
    if (shape != null) {
        return shape;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weightedSum(digitsOf(s), new int[] {1, 4, 3, 7, 5, 8, 6, 9, 10}) % 11 == 0) {
        return null;
    }
    return ErrorKind.CHECKSUM;
}
// TESTS
@Test
void checksNineDigitWeights() {
    expect("123 456 782", null);
    expect("123 456 78", ErrorKind.LENGTH);
    expect("123 456 783", ErrorKind.CHECKSUM);
}
