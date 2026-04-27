import BudouX
import Foundation

public extension AttributedString {
    /// Returns an attributed string with line break opportunities inserted at BudouX boundaries.
    ///
    /// The original attributes are preserved. Inserted control characters are unstyled.
    func budouXParsed(
        using parser: Parser,
        wordJoiner: String = "\u{2060}",
        zeroWidthSpace: String = "\u{200B}"
    ) -> AttributedString {
        guard !characters.isEmpty else {
            return self
        }

        let plainText = String(characters)
        let boundaryOffsets = Set(parser.parseBoundaries(plainText).map {
            plainText.distance(from: plainText.startIndex, to: $0)
        })

        var result = self
        for offset in stride(from: result.characters.count - 1, through: 1, by: -1) {
            let separator = boundaryOffsets.contains(offset) ? zeroWidthSpace : wordJoiner
            guard !separator.isEmpty else {
                continue
            }

            let index = result.characters.index(result.characters.startIndex, offsetBy: offset)
            result.characters.insert(contentsOf: AttributedString(separator).characters, at: index)
        }
        return result
    }
}
