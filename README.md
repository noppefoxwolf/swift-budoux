# swift-budoux

Swift implementation of [BudouX](https://github.com/google/budoux), a machine learning powered line break organizer for CJK text.

BudouX estimates natural phrase boundaries and can be used to insert line break opportunities into Japanese, Simplified Chinese, Traditional Chinese, and Thai text.

## Requirements

- Swift 6.3+
- iOS 18+
- macOS 15+

## Installation

Add this package to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/noppefoxwolf/swift-budoux.git", from: "0.1.0")
```

Then add one of the products to your target:

```swift
.product(name: "BudouX", package: "swift-budoux")
```

Use `BudouXFoundation` instead when you want the `AttributedString` helper:

```swift
.product(name: "BudouXFoundation", package: "swift-budoux")
```

## Usage

```swift
import BudouX

let parser = try BudouX.loadDefaultJapaneseParser()
let chunks = parser.parse("Google の使命は、世界中の情報を整理し、世界中の人がアクセスできて使えるようにすることです。")

print(chunks)
// ["Google の", "使命は、", "世界中の", "情報を", "整理し、", "世界中の", "人が", "アクセスできて", "使えるように", "する", "ことです。"]
```

You can also get boundary indices directly:

```swift
let boundaries = parser.parseBoundaries("世界中の情報を整理する")
```

## Default Models

The package includes default models for:

- Japanese: `BudouX.loadDefaultJapaneseParser()`
- Simplified Chinese: `BudouX.loadDefaultSimplifiedChineseParser()`
- Traditional Chinese: `BudouX.loadDefaultTraditionalChineseParser()`
- Thai: `BudouX.loadDefaultThaiParser()`

## AttributedString

`BudouXFoundation` adds a helper for inserting control characters while preserving existing attributes.

```swift
import BudouX
import BudouXFoundation
import Foundation

let parser = try BudouX.loadDefaultJapaneseParser()
let text = AttributedString("世界中の情報を整理する")
let parsed = text.budouXParsed(using: parser)
```

By default, the helper inserts:

- zero-width spaces (`U+200B`) at BudouX boundaries
- word joiners (`U+2060`) at non-boundaries

Custom separators are supported:

```swift
let parsed = text.budouXParsed(
    using: parser,
    wordJoiner: "",
    zeroWidthSpace: "\u{200B}"
)
```

## Custom Models

Create a parser directly when you want to provide your own BudouX model:

```swift
let parser = Parser(model: [
    "UW4": [
        "界": 1000,
    ],
])
```

## License

Apache License 2.0. See [LICENSE](LICENSE).
