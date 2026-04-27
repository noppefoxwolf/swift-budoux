import Foundation

public struct Parser: Sendable {
    public typealias Model = [String: [String: Int]]

    public let model: Model

    private let baseScore: Double

    public init(model: Model) {
        self.model = model
        self.baseScore = -0.5 * Double(model.values.flatMap(\.values).reduce(0, +))
    }

    public func parse(_ sentence: String) -> [String] {
        guard !sentence.isEmpty else {
            return []
        }

        var chunks: [String] = []
        var start = sentence.startIndex
        for boundary in parseBoundaries(sentence) {
            chunks.append(String(sentence[start..<boundary]))
            start = boundary
        }
        chunks.append(String(sentence[start..<sentence.endIndex]))
        return chunks
    }

    public func parseBoundaries(_ sentence: String) -> [String.Index] {
        guard !sentence.isEmpty else {
            return []
        }

        var boundaries: [String.Index] = []
        let characters = sentence.map(String.init)

        for i in 1..<characters.count {
            var score = baseScore
            score += Double(value("UW1", characters, i - 3..<i - 2))
            score += Double(value("UW2", characters, i - 2..<i - 1))
            score += Double(value("UW3", characters, i - 1..<i))
            score += Double(value("UW4", characters, i..<i + 1))
            score += Double(value("UW5", characters, i + 1..<i + 2))
            score += Double(value("UW6", characters, i + 2..<i + 3))
            score += Double(value("BW1", characters, i - 2..<i))
            score += Double(value("BW2", characters, i - 1..<i + 1))
            score += Double(value("BW3", characters, i..<i + 2))
            score += Double(value("TW1", characters, i - 3..<i))
            score += Double(value("TW2", characters, i - 2..<i + 1))
            score += Double(value("TW3", characters, i - 1..<i + 2))
            score += Double(value("TW4", characters, i..<i + 3))

            if score > 0 {
                boundaries.append(sentence.index(sentence.startIndex, offsetBy: i))
            }
        }

        return boundaries
    }

    private func value(_ group: String, _ characters: [String], _ range: Range<Int>) -> Int {
        guard
            range.lowerBound >= 0,
            range.upperBound <= characters.count,
            let group = model[group]
        else {
            return 0
        }

        return group[characters[range].joined()] ?? 0
    }
}

public enum BudouX {
    public static func loadDefaultJapaneseParser() throws -> Parser {
        try loadParser(resource: "ja")
    }

    public static func loadDefaultSimplifiedChineseParser() throws -> Parser {
        try loadParser(resource: "zh-hans")
    }

    public static func loadDefaultTraditionalChineseParser() throws -> Parser {
        try loadParser(resource: "zh-hant")
    }

    public static func loadDefaultThaiParser() throws -> Parser {
        try loadParser(resource: "th")
    }

    private static func loadParser(resource: String) throws -> Parser {
        guard let url = Bundle.module.url(forResource: resource, withExtension: "json") else {
            throw ParserError.modelNotFound(resource)
        }

        let data = try Data(contentsOf: url)
        let model = try JSONDecoder().decode(Parser.Model.self, from: data)
        return Parser(model: model)
    }
}

public enum ParserError: Error, Equatable {
    case modelNotFound(String)
}
