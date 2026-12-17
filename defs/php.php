// ==== australia-tax-file-number
private static function validateCompact(string $s): ?ErrorKind
{
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    $e = self::checkDigits($s, [9]);
    if ($e !== null) {
        return $e;
    }
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if (self::weightedSum(self::digitsOf($s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11 === 0) {
        return null;
    }
    return ErrorKind::Checksum;
}
// TESTS
public function testChecksNineDigitWeights(): void
{
    $this->expect('123 456 782', null);
    $this->expect('123 456 78', ErrorKind::Length);
    $this->expect('123 456 783', ErrorKind::Checksum);
}
