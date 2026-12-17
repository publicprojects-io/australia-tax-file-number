// ==== australia-tax-file-number
/// The longest compact form a valid value can have.
const max_compact_length: usize = 9;

fn validateCompact(s: []const u8) ?ErrorKind {
    // Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
    if (checkDigits(s, &.{9})) |e| return e;
    // The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    // position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    // total must be a multiple of 11. Otherwise the number is reported as Checksum.
    var buf: [9]i64 = undefined;
    if (@mod(weightedSum(digitsOf(s, &buf), &.{ 1, 4, 3, 7, 5, 8, 6, 9, 10 }), 11) == 0) return null;
    return .checksum;
}
// TESTS
test "checks_nine_digit_weights" {
    try expect("123 456 782", null);
    try expect("123 456 78", .length);
    try expect("123 456 783", .checksum);
}
