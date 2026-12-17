import Foundation
import XCTest
import PublicProjectsAustraliaTaxFileNumber

final class AustraliaTaxFileNumberTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("123 456 782", nil),
        ("123 456 783", .checksum),
        ("123 456 78", .length),
        ("123 456 78x", .characters),
        ("§23 456 782", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(AustraliaTaxFileNumber.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("123 456 782", nil)
        XCTAssertTrue(AustraliaTaxFileNumber.isValid("123 456 782"))
        let id = try AustraliaTaxFileNumber.parse("123 456 782")
        sameBytes(id.value, AustraliaTaxFileNumber.compact("123 456 782"))
        sameBytes(id.value, "123456782")
        sameBytes(id.description, id.value)
        XCTAssertEqual(AustraliaTaxFileNumber("123 456 782"), id)
        XCTAssertEqual(AustraliaTaxFileNumber(id.description), id)
        XCTAssertEqual(try AustraliaTaxFileNumber.parse(AustraliaTaxFileNumber.compact("123 456 782")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try AustraliaTaxFileNumber.parse(AustraliaTaxFileNumber.compact("123 456 782"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"123456782\"]")
        XCTAssertEqual(try JSONDecoder().decode([AustraliaTaxFileNumber].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([AustraliaTaxFileNumber].self, from: Data("[\"§23 456 782\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(AustraliaTaxFileNumber.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(AustraliaTaxFileNumber(value) == nil, want != nil)
            do {
                let id = try AustraliaTaxFileNumber.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, AustraliaTaxFileNumber.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = AustraliaTaxFileNumber.compact(value)
            sameBytes(AustraliaTaxFileNumber.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("123 456 782".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = AustraliaTaxFileNumber.validate(value)
                _ = AustraliaTaxFileNumber.compact(value)
                _ = AustraliaTaxFileNumber(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = AustraliaTaxFileNumber.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = AustraliaTaxFileNumber.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = AustraliaTaxFileNumber.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = AustraliaTaxFileNumber.validate("§23 456 782")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testChecksNineDigitWeights() {
        expect("123 456 782", nil)
        expect("123 456 78", .length)
        expect("123 456 783", .checksum)
    }
}
