/**
 * # Tax File Number (TFN) — Australia
 *
 * Validate the Tax File Number (TFN) of Australia (Tax File Number (TFN)).
 *
 * Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the
 * weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.
 *
 * **Where to find it:** Shown on the Australian Taxation Office notice of assessment, payment
 * summaries and superannuation statements; not printed on a card.
 *
 * | | |
 * |---|---|
 * | Country | Australia (Australia), ISO 3166 code `AU` |
 * | Identifier | Tax File Number (TFN) |
 * | Native name | Tax File Number (TFN) |
 * | Check digit | yes, verified by this package |
 *
 * ## Format
 *
 * Nine digits, written 123 456 782 (older numbers have eight). The digits are multiplied by the
 * weights 1,4,3,7,5,8,6,9,10 and summed, and the sum must be a multiple of 11.
 *
 * ## Validation rules
 *
 * Nine digits, weights 1 4 3 7 5 8 6 9 10, with the weighted sum divisible by 11.
 *
 * The rules are tried in order and the first one broken is reported:
 *
 * - `"Characters"`: a character outside the identifier's alphabet, such as a letter where only digits belong, a lower-case letter, or a symbol.
 * - `"Length"`: too few or too many characters once separators are removed.
 * - `"Checksum"`: the check digit or check letter does not match the rest of the number, which usually means a typing mistake.
 *
 * Nothing is repaired: a value is never trimmed to length, padded, re-cased or guessed. A value
 * that passes is well formed; it does not prove that the identifier was issued.
 *
 * ## Example
 *
 * ```js
 * import { validate, AustraliaTaxFileNumber } from "@publicprojects/australia-tax-file-number-with-javascript";
 *
 * validate("123 456 782"); // { valid: true }
 * AustraliaTaxFileNumber.parse("123 456 782").value; // "123456782"
 * ```
 *
 * This package is the JavaScript twin of the Rust crate `australia-tax-file-number`: same rules,
 * same error
 * kinds, same worked examples. The contract is in `spec/index.md`.
 *
 * @packageDocumentation
 */

/**
 * The rule an identifier broke. The kinds are the same in every identifier package of this
 * family, and match the Rust crates' `Error` variants.
 */
export type ErrorKind = "Characters" | "Length" | "Checksum" | "Date" | "Structure";

/** The result of {@link validate}: valid, or invalid with the first rule broken. */
export type ValidationResult =
    | { readonly valid: true }
    | { readonly valid: false; readonly error: ErrorKind };

/**
 * A short lower-case description of each {@link ErrorKind}, the same text as the Rust crate's
 * `Display`. It never contains any part of the input.
 */
export declare const ERROR_MESSAGES: {
    readonly Characters: "characters that cannot appear in this identifier";
    readonly Length: "the wrong number of characters";
    readonly Checksum: "the check digit or check letter does not match";
    readonly Date: "an embedded date that is not a real calendar date";
    readonly Structure: "a structural rule of the scheme is broken";
};

/**
 * Thrown by {@link AustraliaTaxFileNumber.parse} for a value that {@link validate} rejects. Its `kind` names
 * the rule broken and its `message` is {@link ERROR_MESSAGES}`[kind]`; neither contains any
 * part of the input, so it is safe to log.
 */
export declare class IdentifierError extends Error {
    /** The rule the value broke. */
    readonly kind: ErrorKind;
    /** @param kind - The rule the value broke. */
    constructor(kind: ErrorKind);
}

/**
 * Validates a Tax File Number (TFN) (Australia): `{ valid: true }`, or
 * `{ valid: false, error }` naming the first rule broken.
 *
 * @param value - The identifier as typed or stored, with or without separators.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * validate("123 456 782"); // { valid: true }
 * validate("§23 456 782"); // { valid: false, error: "Characters" }
 * ```
 */
export declare function validate(value: string): ValidationResult;

/**
 * True when {@link validate} accepts the identifier.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 */
export declare function isValid(value: string): boolean;

/**
 * The identifier with its separators (space, dot, dash, slash) removed; nothing else is touched.
 *
 * @param value - The identifier as typed or stored.
 * @throws TypeError when `value` is not a string.
 *
 * @example
 * ```ts
 * compact("123 456 782"); // "123456782"
 * ```
 */
export declare function compact(value: string): string;

/**
 * A Tax File Number (TFN) (Australia) that has passed {@link validate}, held in its
 * {@link compact} form. Make one with {@link AustraliaTaxFileNumber.parse} or {@link AustraliaTaxFileNumber.tryParse}.
 */
export declare class AustraliaTaxFileNumber {
    #private;
    private constructor();
    /**
     * Validates the identifier and keeps its {@link compact} form.
     *
     * @throws {@link IdentifierError} naming the first rule broken.
     * @throws TypeError when `value` is not a string.
     */
    static parse(value: string): AustraliaTaxFileNumber;
    /**
     * Like {@link AustraliaTaxFileNumber.parse}, but returns `undefined` instead of throwing for an
     * invalid value.
     *
     * @throws TypeError when `value` is not a string.
     */
    static tryParse(value: string): AustraliaTaxFileNumber | undefined;
    /** The identifier in its {@link compact} form. */
    get value(): string;
    /** True when both hold the same identifier (compared in {@link compact} form). */
    equals(other: unknown): boolean;
    /** The {@link compact} form, without separators. */
    toString(): string;
    /** The {@link compact} form, so `JSON.stringify` writes the identifier as a string. */
    toJSON(): string;
}
