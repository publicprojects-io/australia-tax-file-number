// ==== australia-tax-file-number
func validateCompact(s string) ErrorKind {
	// Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
	if e := checkDigits(s, 9); e != none {
		return e
	}
	// The ATO scheme has no separate check-digit formula: each digit is multiplied by its
	// position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
	// total must be a multiple of 11. Otherwise the number is reported as Checksum.
	if weightedSum(digitsOf(s), []int{1, 4, 3, 7, 5, 8, 6, 9, 10})%11 == 0 {
		return none
	}
	return Checksum
}
// TESTS
func TestChecksNineDigitWeights(t *testing.T) {
	expect(t, "123 456 782", none)
	expect(t, "123 456 78", Length)
	expect(t, "123 456 783", Checksum)
}
