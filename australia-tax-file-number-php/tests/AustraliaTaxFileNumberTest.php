<?php

declare(strict_types=1);

namespace PublicProjects\AustraliaTaxFileNumber\Tests;

use PHPUnit\Framework\Attributes\DataProvider;
use PHPUnit\Framework\TestCase;
use PublicProjects\AustraliaTaxFileNumber\ErrorKind;
use PublicProjects\AustraliaTaxFileNumber\IdentifierException;
use PublicProjects\AustraliaTaxFileNumber\AustraliaTaxFileNumber;

final class AustraliaTaxFileNumberTest extends TestCase
{
    /**
     * Every worked example in spec/index.md, with its documented result (null when valid).
     *
     * @return list<array{string, ?ErrorKind}>
     */
    public static function worked(): array
    {
        return [
            ['123 456 782', null],
            ['123 456 783', ErrorKind::Checksum],
            ['123 456 78', ErrorKind::Length],
            ['123 456 78x', ErrorKind::Characters],
            ['§23 456 782', ErrorKind::Characters],
        ];
    }

    /**
     * Asserts the result of validate for one value; a null expected kind means valid.
     */
    private function expect(string $value, ?ErrorKind $expected): void
    {
        self::assertSame($expected, AustraliaTaxFileNumber::validate($value), $value);
    }

    public function testExampleIsValidAndEveryConstructorAgrees(): void
    {
        $this->expect('123 456 782', null);
        self::assertTrue(AustraliaTaxFileNumber::isValid('123 456 782'));
        $id = AustraliaTaxFileNumber::parse('123 456 782');
        self::assertSame(AustraliaTaxFileNumber::compact('123 456 782'), $id->value());
        self::assertSame('123456782', $id->value());
        self::assertSame($id->value(), (string) $id);
        $again = AustraliaTaxFileNumber::tryParse('123 456 782');
        self::assertNotNull($again);
        self::assertTrue($id->equals($again));
        self::assertTrue($id->equals(AustraliaTaxFileNumber::parse(AustraliaTaxFileNumber::compact('123 456 782'))));
        self::assertFalse($id->equals($id->value()));
        self::assertSame('"123456782"', json_encode($id, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
    }

    #[DataProvider('worked')]
    public function testWorkedExamples(string $value, ?ErrorKind $expected): void
    {
        $this->expect($value, $expected);
        self::assertSame($expected === null, AustraliaTaxFileNumber::isValid($value));
        if ($expected === null) {
            self::assertSame(AustraliaTaxFileNumber::compact($value), AustraliaTaxFileNumber::parse($value)->value());
        } else {
            try {
                AustraliaTaxFileNumber::parse($value);
                self::fail('parse accepted an invalid value');
            } catch (IdentifierException $e) {
                self::assertSame($expected, $e->kind());
            }
            self::assertNull(AustraliaTaxFileNumber::tryParse($value));
        }
    }

    #[DataProvider('worked')]
    public function testCompactIsIdempotent(string $value, ?ErrorKind $expected): void
    {
        $once = AustraliaTaxFileNumber::compact($value);
        self::assertSame($once, AustraliaTaxFileNumber::compact($once));
        $this->expect($once, $expected);
    }

    public function testValidationIsTotal(): void
    {
        $chars = preg_split('//u', '123 456 782', -1, PREG_SPLIT_NO_EMPTY);
        self::assertIsArray($chars);
        $n = count($chars);
        $values = [];
        for ($i = 0; $i < $n; $i++) {
            foreach (['é', '€', '𝟘', "\0", 'a', 'Z', '-', ' '] as $replacement) {
                $copy = $chars;
                $copy[$i] = $replacement;
                $values[] = implode('', $copy);
            }
        }
        for ($i = 0; $i + 1 < $n; $i++) {
            foreach (['é', 'ß', 'Ñ', '𝟘'] as $replacement) {
                $values[] = implode('', array_slice($chars, 0, $i)) . $replacement . implode('', array_slice($chars, $i + 2));
            }
        }
        for ($k = 0; $k < 40; $k++) {
            foreach (['0', '9', 'A', 'é', '€', '§'] as $c) {
                $values[] = str_repeat($c, $k);
            }
        }
        // Invalid UTF-8 is a PHP string too.
        $values[] = "\xff\xfe";
        foreach ($values as $value) {
            $result = AustraliaTaxFileNumber::validate($value);
            self::assertSame($result === null, AustraliaTaxFileNumber::isValid($value));
            $once = AustraliaTaxFileNumber::compact($value);
            self::assertSame($once, AustraliaTaxFileNumber::compact($once));
            self::assertSame($result, AustraliaTaxFileNumber::validate($once));
        }
    }

    public function testErrorsNameTheRuleAndNeverEchoTheInput(): void
    {
        $this->expect('§23 456 782', ErrorKind::Characters);
        try {
            AustraliaTaxFileNumber::parse('§23 456 782');
            self::fail('parse accepted an invalid value');
        } catch (IdentifierException $e) {
            self::assertSame(ErrorKind::Characters, $e->kind());
            self::assertSame(ErrorKind::Characters->description(), $e->getMessage());
            self::assertStringNotContainsString('§', $e->getMessage());
        }
        self::assertSame('the check digit or check letter does not match', ErrorKind::Checksum->description());
        self::assertSame(
            [ErrorKind::Characters, ErrorKind::Length, ErrorKind::Checksum, ErrorKind::Date, ErrorKind::Structure],
            ErrorKind::cases(),
        );
        foreach (ErrorKind::cases() as $kind) {
            self::assertSame($kind->name, $kind->value);
        }
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    public function testChecksNineDigitWeights(): void
    {
        $this->expect('123 456 782', null);
        $this->expect('123 456 78', ErrorKind::Length);
        $this->expect('123 456 783', ErrorKind::Checksum);
    }
}
