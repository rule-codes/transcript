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
        return Transcript.range(from: start, to: end)
    }

    public var pace: Rate? {
        guard let span else { return nil }
        do throws(Rate.Error) { return try Transcript.pace(of: words.count, over: span.upperBound - span.lowerBound) } catch { return nil }
    }

    static func pace(of count: Int, over seconds: Rational) throws(Rate.Error) -> Rate {
        let frequency: Rational
        do throws(Rational.Error) { frequency = try Rational(count).divided(by: seconds) } catch { throw .nonpositive }
        return try Rate(frequency)
    }

    public func pauses(longerThan least: Rational) -> [Range<Rational>] {
        zip(words, words.dropFirst()).compactMap { word, next in
            let gap = Transcript.range(from: word.span.upperBound, to: next.span.lowerBound)
            return gap.upperBound - gap.lowerBound > least ? gap : nil
        }
    }
}

extension Transcript {
    static func range(from start: Rational, to end: Rational) -> Range<Rational> {
        start < end ? start..<end : start..<start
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

    static func likeness(_ a: Swift.String, _ b: Swift.String, in row: inout [(letter: Character, distance: Double)]) -> Double {
        let width = b.count
        let longer = max(a.count, width)
        guard longer > 0 else { return 1 }
        row.removeAll(keepingCapacity: true)
        row.reserveCapacity(width)
        for letter in b { row.append((letter, Double(row.count) + 1)) }
        var start = 0.0
        var distance = Double(width)
        for first in a {
            var diagonal = start
            start += 1
            distance = start
            for column in row.indices {
                let (second, above) = row[column]
                distance = min(diagonal + (first == second ? 0 : 1), above + 1, distance + 1)
                row[column].distance = distance
                diagonal = above
            }
        }
        return 1 - distance / Double(longer)
    }
}
