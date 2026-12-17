# ==== australia-tax-file-number
defp validate_compact(s) do
  # Current TFNs for individuals are nine digits (older eight-digit ones are not accepted).
  with :ok <- check_digits(s, [9]) do
    # The ATO scheme has no separate check-digit formula: each digit is multiplied by its
    # position weight (1 4 3 7 5 8 6 9 10, the last weight covering the check position) and the
    # total must be a multiple of 11. Otherwise the number is reported as Checksum.
    if rem(weighted_sum(digits_of(s), [1, 4, 3, 7, 5, 8, 6, 9, 10]), 11) == 0 do
      :ok
    else
      {:error, :checksum}
    end
  end
end
# TESTS
test "checks nine digit weights" do
  expect("123 456 782", :ok)
  expect("123 456 78", :length)
  expect("123 456 783", :checksum)
end
