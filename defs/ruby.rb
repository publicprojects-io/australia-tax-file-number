# ==== australia-tax-file-number
def validate_compact(s)
  # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
  shape = check_digits(s, 9)
  return shape if shape

  # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
  # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
  # total must be a multiple of 11. Otherwise the number is reported as Checksum.
  return nil if (weighted_sum(digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]) % 11).zero?

  :checksum
end
# TESTS
def test_checks_nine_digit_weights
  assert_kind "123 456 782", nil
  assert_kind "123 456 78", :length
  assert_kind "123 456 783", :checksum
end
