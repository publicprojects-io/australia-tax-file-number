// ==== australia-tax-file-number
private fun validateCompact(s: String): ErrorKind? {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    checkDigits(s, 9)?.let { return it }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (weightedSum(digitsOf(s), intArrayOf(1, 4, 3, 7, 5, 8, 6, 9, 10)) % 11 == 0) {
        return null
    }
    return ErrorKind.CHECKSUM
}
// TESTS
@Test
fun checksNineDigitWeights() {
    expect("123 456 782", null)
    expect("123 456 78", ErrorKind.LENGTH)
    expect("123 456 783", ErrorKind.CHECKSUM)
}
