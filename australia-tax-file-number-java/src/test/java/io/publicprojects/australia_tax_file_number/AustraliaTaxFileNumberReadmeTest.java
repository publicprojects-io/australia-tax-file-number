// The README's code examples, run as tests so that the README cannot drift from the code.
// Generated from the same snippets as the README.
package io.publicprojects.australia_tax_file_number;

import static org.junit.jupiter.api.Assertions.*;

import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class AustraliaTaxFileNumberReadmeTest {
    /** README: 1. Validate what the user typed */
    @Test
    void tutorial1() {
        String typed = "123 456 782";
        if (AustraliaTaxFileNumber.validate(typed).isEmpty()) {
            // Accept the value.
        }
        assertTrue(AustraliaTaxFileNumber.isValid(typed));
    }

    /** README: 2. Tell the user what is wrong */
    @Test
    void tutorial2() {
        java.util.function.Function<ErrorKind, String> message = error -> switch (error) {
                case CHARACTERS -> "This number contains characters that are not allowed.";
                case LENGTH -> "This number has the wrong number of characters.";
                case CHECKSUM -> "This number looks mistyped: its check digit does not match.";
                case DATE -> "The date of birth in this number is not a real date.";
                case STRUCTURE -> "This number does not follow the issuing rules.";
        };

        Optional<ErrorKind> error = AustraliaTaxFileNumber.validate("\u00a723 456 782");
        assertEquals("This number contains characters that are not allowed.", error.map(message).orElse(""));
    }

    /** README: 3. Keep the validated value */
    @Test
    void tutorial3() {
        AustraliaTaxFileNumber id = AustraliaTaxFileNumber.parse("123 456 782");
        assertEquals("123456782", id.value());
        assertEquals("stored 9 characters", "stored " + id.value().length() + " characters");
    }

    /** README: 4. Normalize before storing */
    @Test
    void tutorial4() {
        assertEquals("123456782", AustraliaTaxFileNumber.compact("123 456 782"));
    }

    /** README: 5. Check many values at once */
    @Test
    void tutorial5() {
        List<String> inputs = List.of("123 456 782", "\u00a723 456 782", "");
        List<String> accepted = inputs.stream().filter(AustraliaTaxFileNumber::isValid).toList();
        assertEquals(List.of("123 456 782"), accepted);

        long problems = inputs.stream().map(AustraliaTaxFileNumber::validate).filter(Optional::isPresent).count();
        assertEquals(2, problems);
    }

    /** README: 6. Catch an invalid value */
    @Test
    void tutorial6() {
        IdentifierException thrown = assertThrows(IdentifierException.class, () -> AustraliaTaxFileNumber.parse("\u00a723 456 782"));
        assertEquals(ErrorKind.CHARACTERS, thrown.kind());
        assertTrue(AustraliaTaxFileNumber.tryParse("\u00a723 456 782").isEmpty());
    }
}
