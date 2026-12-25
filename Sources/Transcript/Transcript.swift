public import Rate
public import Rational

@frozen public struct Transcript: Hashable {
    public var words: [Transcript.Word]

    public init(_ words: [Transcript.Word]) {
        self.words = words
    }
}

extension Transcript {
    public var span: Range<Rational>? {
        guard let first = words.first else { return nil }
        var start = first.span.lowerBound
        var end = first.span.upperBound
        for word in words.dropFirst() {
            if word.span.lowerBound < start { start = word.span.lowerBound }
            if word.span.upperBound > end { end = word.span.upperBound }
        }
        return start..<end
    }

    public var pace: Rate? {
        guard let span, span.upperBound > span.lowerBound else { return nil }
        let frequency: Rational
        do throws(Rational.Error) {
            frequency = try Rational(words.count).divided(by: span.upperBound - span.lowerBound)
        } catch {
            return nil
        }
        do throws(Rate.Error) {
            return try Rate(frequency)
        } catch {
            return nil
        }
    }

    public func pauses(longerThan least: Rational) -> [Range<Rational>] {
        zip(words, words.dropFirst()).compactMap { word, next in
            let gap = word.span.upperBound..<max(word.span.upperBound, next.span.lowerBound)
            return gap.upperBound - gap.lowerBound > least ? gap : nil
        }
    }
}

extension Transcript {
    static func key(of text: Swift.String) -> Swift.String {
        Swift.String(text.lowercased().lazy.map { Transcript.plain[$0] ?? $0 }.filter { $0.isLetter || $0.isNumber })
    }

    static let plain: [Character: Character] = {
        let groups: [(Swift.String, Character)] = [
            ("àáâãäåā", "a"), ("èéêëē", "e"), ("ìíîïī", "i"), ("òóôõöøō", "o"), ("ùúûüū", "u"), ("ýÿ", "y"), ("ñ", "n"), ("ç", "c"),
        ]
        var table: [Character: Character] = [:]
        for (accented, letter) in groups {
            for character in accented { table[character] = letter }
        }
        return table
    }()

    static func likeness(_ a: Swift.String, _ b: Swift.String) -> Double {
        let width = b.count
        let longer = max(a.count, width)
        guard longer > 0 else { return 1 }
        var row = Array(0...width)
        for (i, first) in a.enumerated() {
            var diagonal = row[0]
            row[0] = i + 1
            for (j, second) in b.enumerated() {
                let above = row[j + 1]
                row[j + 1] = min(diagonal + (first == second ? 0 : 1), above + 1, row[j] + 1)
                diagonal = above
            }
        }
        return 1 - Double(row[width]) / Double(longer)
    }
}
