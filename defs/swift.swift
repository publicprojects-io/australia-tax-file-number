// ==== australia-tax-file-number
private func validateCompact(_ s: [UInt8]) -> ErrorKind? {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if let e = checkDigits(s, 9) {
        return e
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return weightedSum(digitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0 ? nil : .checksum
}
// TESTS
func testChecksNineDigitWeights() {
    expect("123 456 782", nil)
    expect("123 456 78", .length)
    expect("123 456 783", .checksum)
}
