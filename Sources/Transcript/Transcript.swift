public import Rate
public import Rational

@frozen public struct Transcript: Hashable, Sendable {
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
        Swift.String(text.lowercased().map { Transcript.plain[$0] ?? $0 }.filter { $0.isLetter || $0.isNumber })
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
        let a = Array(a)
        let b = Array(b)
        let longer = max(a.count, b.count)
        guard longer > 0 else { return 1 }
        var previous = Array(0...b.count)
        for i in a.indices {
            var current = [i + 1]
            for j in b.indices {
                current.append(min(previous[j] + (a[i] == b[j] ? 0 : 1), previous[j + 1] + 1, current[j] + 1))
            }
            previous = current
        }
        return 1 - Double(previous[b.count]) / Double(longer)
    }
}
