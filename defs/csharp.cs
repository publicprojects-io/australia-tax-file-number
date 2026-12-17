// ==== australia-tax-file-number
private static E? ValidateCompact(string s)
{
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (CheckDigits(s, 9) is { } shape)
    {
        return shape;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    return WeightedSum(DigitsOf(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 == 0 ? null : E.Checksum;
}
// TESTS
/// <summary>Checks nine digit weights.</summary>
[Fact]
public void ChecksNineDigitWeights()
{
    Assert.Null(Id.Validate("123 456 782"));
    Assert.Equal(E.Length, Id.Validate("123 456 78"));
    Assert.Equal(E.Checksum, Id.Validate("123 456 783"));
}
