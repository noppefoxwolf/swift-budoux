import Foundation
import Testing
import BudouXFoundation
@testable import BudouX

@Suite
struct BudouXTests {
    @Test func parseSeparatesWhenStrongFeatureSupportsBoundary() {
        let parser = Parser(model: [
            "UW4": [
                "a": 10_000,
            ],
        ])

        #expect(parser.parse("abcdeabcd") == ["abcde", "abcd"])
    }

    @Test func parseCanSeparateBeforeSecondCharacter() {
        let parser = Parser(model: [
            "UW4": [
                "b": 10_000,
            ],
        ])

        #expect(parser.parse("abcdeabcd") == ["a", "bcdea", "bcd"])
    }

    @Test func parseReturnsEmptyArrayForEmptyString() {
        let parser = Parser(model: [:])

        #expect(parser.parse("") == [])
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    @Test func attributedStringInsertsControlCharactersAroundBudouXBoundaries() {
        let parser = Parser(model: [
            "UW4": [
                "b": 10_000,
            ],
        ])
        let attributedString = AttributedString("abc")

        #expect(String(attributedString.budouXParsed(using: parser).characters) == "a\u{200B}b\u{2060}c")
    }

    @available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
    @Test func attributedStringCanUseCustomControlCharacters() {
        let parser = Parser(model: [
            "UW4": [
                "b": 10_000,
            ],
        ])
        let attributedString = AttributedString("abc")

        #expect(String(attributedString.budouXParsed(using: parser, wordJoiner: "_", zeroWidthSpace: "|").characters) == "a|b_c")
    }

    @Test func loadDefaultJapaneseParser() throws {
        let parser = try BudouX.loadDefaultJapaneseParser()

        #expect(parser.parse("Google の使命は、世界中の情報を整理し、世界中の人がアクセスできて使えるようにすることです。") == [
            "Google の",
            "使命は、",
            "世界中の",
            "情報を",
            "整理し、",
            "世界中の",
            "人が",
            "アクセスできて",
            "使えるように",
            "する",
            "ことです。",
        ])
    }

    @Test func parseBoundariesWithEmojiDoesNotCrashAndProducesValidBoundaries() throws {
        // Non-BMP characters (emoji) occupy two UTF-16 code units. Boundaries must
        // never fall inside a surrogate pair and chunks must reconstruct the original.
        let parser = try BudouX.loadDefaultJapaneseParser()
        let sentence = "あいう😀えおか"
        let result = parser.parse(sentence)
        #expect(result.joined() == sentence)
        for chunk in result {
            // Every chunk must be a valid Swift String (no partial emoji).
            #expect(chunk.unicodeScalars.allSatisfy { $0.value != 0xFFFD })
        }
    }

    @Test func parseBoundariesReturnedIndicesAreAtCharacterBoundaries() {
        // Indices returned by parseBoundaries must align with Character boundaries so
        // that subscripting the original String never splits a multi-code-unit scalar.
        let parser = Parser(model: [
            "UW4": ["え": 10_000],
        ])
        let sentence = "あいう😀えおか"
        let boundaries = parser.parseBoundaries(sentence)
        for boundary in boundaries {
            // Advancing by 0 characters from a valid boundary must stay at the same index.
            #expect(sentence.index(boundary, offsetBy: 0) == boundary)
        }
    }

    @Test func loadDefaultSimplifiedChineseParser() throws {
        let parser = try BudouX.loadDefaultSimplifiedChineseParser()

        #expect(parser.parse("我们的使命是整合全球信息，供大众使用，让人人受益。") == [
            "我们",
            "的",
            "使命",
            "是",
            "整合",
            "全球",
            "信息，",
            "供",
            "大众",
            "使用，",
            "让",
            "人",
            "人",
            "受益。",
        ])
    }

    @Test func loadDefaultTraditionalChineseParser() throws {
        let parser = try BudouX.loadDefaultTraditionalChineseParser()

        #expect(parser.parse("我們的使命是匯整全球資訊，供大眾使用，使人人受惠。") == [
            "我們",
            "的",
            "使命",
            "是",
            "匯整",
            "全球",
            "資訊，",
            "供",
            "大眾",
            "使用，",
            "使",
            "人",
            "人",
            "受惠。",
        ])
    }
}
