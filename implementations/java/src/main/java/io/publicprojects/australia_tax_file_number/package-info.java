/**
 * Validate the Tax File Number (TFN) of Australia (Tax File Number (TFN)).
 *
 * <p>Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the
 * weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.
 *
 * <p>Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
 *
 * <p>The rules are tried in order and the first one broken is reported:
 *
 * <ul>
 *   <li>{@link ErrorKind#CHARACTERS}: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.</li>
 *   <li>{@link ErrorKind#LENGTH}: too few or too many characters once separators are removed.</li>
 *   <li>{@link ErrorKind#CHECKSUM}: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.</li>
 * </ul>
 *
 * <p>Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A
 * value that passes is well formed; it does not prove that the identifier was issued.
 *
 * <p>This package is the Java twin of the Rust crate {@code australia-tax-file-number}: same rules, same error
 * kinds, same worked examples. The contract is in {@code spec/index.md}.
 */
package io.publicprojects.australia_tax_file_number;
