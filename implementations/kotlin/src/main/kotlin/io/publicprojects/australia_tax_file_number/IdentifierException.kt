package io.publicprojects.australia_tax_file_number

/**
 * Thrown by [AustraliaTaxFileNumber.parse] for a value that [AustraliaTaxFileNumber.validate] rejects. Its [kind] names the rule
 * broken and its message is that rule's [ErrorKind.description]; neither contains any part of the
 * input, so it is safe to log.
 *
 * @property kind The rule the value broke.
 */
class IdentifierException(val kind: ErrorKind) : IllegalArgumentException(kind.description)
