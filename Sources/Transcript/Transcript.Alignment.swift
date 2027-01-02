import Ordinal
import Rational

extension Transcript {
    @frozen public struct Alignment: Hashable {
        public private(set) var words: [Transcript.Alignment.Word]
        public private(set) var extras: [Transcript.Alignment.Extra]
        public private(set) var transcript: Transcript

        public init(_ script: Transcript.Script, to transcript: Transcript) {
            var words: [Transcript.Alignment.Word] = []
            var extras: [Transcript.Alignment.Extra] = []
            var unread = script.words[...]
            var unheard = transcript.words[...]
            words.reserveCapacity(script.words.count)
            for step in Transcript.Alignment.path(script.words.map({ $0.key }), transcript.words.map { Transcript.key(of: $0.text) }) {
                let read = unread.prefix(Int(step.move.script))
                let spoken = unheard.prefix(Int(step.move.spoken))
                unread = unread.dropFirst(Int(step.move.script))
                unheard = unheard.dropFirst(Int(step.move.spoken))
                if read.isEmpty {
                    let after = words.indices.last.map { Ordinal(UInt(bitPattern: $0)) }
                    let paragraph = words.last?.script.paragraph
                    extras.append(contentsOf: zip(spoken.indices, spoken).lazy.map { .init($1, after: after, paragraph: paragraph, spoken: $0) })
                    continue
                }
                let heard = Transcript(Array(spoken))
                guard let span = heard.span else {
                    words.append(contentsOf: read.lazy.map { .init($0, heard: nil, spoken: 0..<0) })
                    continue
                }
                let middle = step.move == .joined ? Transcript.Alignment.divide(span, over: read) : span.upperBound
                var part = Transcript.range(from: span.lowerBound, to: middle)
                for word in read {
                    words.append(.init(word, heard: .init(words: heard.words, span: part, exact: step.exact), spoken: spoken.indices))
                    part = Transcript.range(from: middle, to: span.upperBound)
                }
            }
            self.words = words
            self.extras = extras
            self.transcript = transcript
        }
    }
}

extension Transcript.Alignment {
    public var missing: [Transcript.Alignment.Word] {
        words.filter { $0.heard == nil }
    }

    public func transcript(ofParagraph paragraph: Ordinal) -> Transcript {
        var spoken: [(position: Int, word: Transcript.Word)] = []
        spoken.reserveCapacity(words.count { $0.script.paragraph == paragraph } + extras.count { $0.paragraph == paragraph })
        for word in words where word.script.paragraph == paragraph {
            guard let heard = word.heard else { continue }
            for (position, heard) in zip(word.spoken, heard.words) where spoken.last?.position != position { spoken.append((position, heard)) }
        }
        for extra in extras where extra.paragraph == paragraph { spoken.append((extra.spoken, extra.word)) }
        spoken.sort { $0.position < $1.position }
        return Transcript(spoken.map({ $0.word }))
    }
}

extension Transcript.Alignment {
    static let gap = 1.0
    static let joining = 0.8

    static func divide(_ span: Range<Rational>, over words: ArraySlice<Transcript.Script.Word>) -> Rational {
        let share: Rational
        do throws(Rational.Error) {
            share = try letters(of: words.prefix(1)).divided(by: letters(of: words))
        } catch {
            share = .half
        }
        return span.lowerBound + (span.upperBound - span.lowerBound) * share
    }

    static func letters(of words: ArraySlice<Transcript.Script.Word>) -> Rational {
        words.reduce(.zero) { $0 + Rational($1.key.count) }
    }

    static func path(_ s: [Swift.String], _ t: [Swift.String]) -> [Transcript.Alignment.Step] {
        var cells = Array(repeating: Step(move: .extra, exact: false), count: t.count)
        var line = zip(t, t.indices).map { (heard: $0, above: gap * (Double($1) + 1), higher: Double.infinity) }
        var row: [(letter: Character, distance: Double)] = []
        var start = (above: 0.0, higher: Double.infinity)
        var before: Swift.String?
        for word in s {
            let joined = before.map { $0 + word }
            var diagonal = start
            var skipped = Double.infinity
            var left = start.above + gap
            var earlier: Swift.String?
            cells.append(Step(move: .missing, exact: false))
            start = (left, start.above)
            for column in line.indices {
                let up = line[column]
                let heard = up.heard
                var best = Double.infinity
                var choice = Step(move: .extra, exact: false)
                func consider(_ candidate: Double, _ step: Step) {
                    if candidate < best {
                        best = candidate
                        choice = step
                    }
                }
                let likeness = Transcript.likeness(word, heard, in: &row)
                if likeness > 0.5 { consider(diagonal.above + 1 - likeness, Step(move: .both, exact: likeness == 1)) }
                if let joined {
                    let likeness = Transcript.likeness(joined, heard, in: &row)
                    if likeness > 0.9 { consider(diagonal.higher + joining + 1 - likeness, Step(move: .joined, exact: likeness == 1)) }
                }
                if let earlier {
                    let likeness = Transcript.likeness(word, earlier + heard, in: &row)
                    if likeness > 0.9 { consider(skipped + joining + 1 - likeness, Step(move: .split, exact: likeness == 1)) }
                }
                consider(up.above + gap, Step(move: .missing, exact: false))
                consider(left + gap, Step(move: .extra, exact: false))
                cells.append(choice)
                line[column] = (heard, best, up.above)
                skipped = diagonal.above
                diagonal = (up.above, up.higher)
                left = best
                earlier = heard
            }
            before = word
        }
        var steps: [Step] = []
        steps.reserveCapacity(s.count + t.count)
        var rest = cells[...]
        while let step = rest.last {
            steps.append(step)
            rest = rest.dropLast(Int(step.move.spoken))
            for _ in 0..<step.move.script { rest = rest.dropLast(t.count + 1) }
        }
        steps.reverse()
        return steps
    }
}

extension Transcript.Alignment {
    public func lost(in other: Self) -> [Transcript.Alignment.Word] {
        zip(words, other.words).compactMap { clear, mixed in
            guard let heard = clear.heard else { return nil }
            guard let again = mixed.heard else { return clear }
            return heard.exact && !again.exact ? clear : nil
        }
    }
}
