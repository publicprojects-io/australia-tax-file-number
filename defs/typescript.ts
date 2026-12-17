// ==== australia-tax-file-number
function validateCompact(s: string): ErrorKind | null {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    const e = checkDigits(s, [9]);
    if (e) return e;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return weightedSum(digitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 === 0 ? null : "Checksum";
}
// TESTS
test("checks nine digit weights", () => {
    expect(validate("123 456 782")).toEqual({ valid: true });
    expect(validate("123 456 78")).toEqual({ valid: false, error: "Length" });
    expect(validate("123 456 783")).toEqual({ valid: false, error: "Checksum" });
});
