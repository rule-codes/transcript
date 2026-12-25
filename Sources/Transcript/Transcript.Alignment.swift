import Ordinal
import Rational

extension Transcript {
    @frozen public struct Alignment: Hashable {
        public var words: [Transcript.Alignment.Word]
        public var extras: [Transcript.Alignment.Extra]
        public var transcript: Transcript

        public init(_ script: Transcript.Script, to transcript: Transcript) {
            var words: [Transcript.Alignment.Word] = []
            var extras: [Transcript.Alignment.Extra] = []
            var i = 0
            var j = 0
            words.reserveCapacity(script.words.count)
            for step in Transcript.Alignment.path(script.words.map(\.key), transcript.words.map { Transcript.key(of: $0.text) }) {
                switch step.move {
                case .both:
                    let heard = transcript.words[j]
                    words.append(.init(script.words[i], heard: .init(words: [heard], span: heard.span, exact: step.exact), spoken: j..<j + 1))

                case .missing:
                    words.append(.init(script.words[i], heard: nil, spoken: 0..<0))

                case .extra:
                    extras.append(.init(transcript.words[j], after: words.indices.last.map { Ordinal(UInt($0)) }, spoken: j))

                case .joined:
                    let heard = [transcript.words[j]]
                    let first = script.words[i]
                    let second = script.words[i + 1]
                    let middle = Transcript.Alignment.divide(heard[0].span, first.key.count, second.key.count)
                    words.append(.init(first, heard: .init(words: heard, span: heard[0].span.lowerBound..<middle, exact: step.exact), spoken: j..<j + 1))
                    words.append(.init(second, heard: .init(words: heard, span: middle..<heard[0].span.upperBound, exact: step.exact), spoken: j..<j + 1))

                case .split:
                    let heard = [transcript.words[j], transcript.words[j + 1]]
                    let span = min(heard[0].span.lowerBound, heard[1].span.lowerBound)..<max(heard[0].span.upperBound, heard[1].span.upperBound)
                    words.append(.init(script.words[i], heard: .init(words: heard, span: span, exact: step.exact), spoken: j..<j + 2))
                }
                i += step.move.script
                j += step.move.spoken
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
        var indices = Set<Int>()
        for word in words where word.script.paragraph == paragraph {
            indices.formUnion(word.spoken)
        }
        for extra in extras {
            guard let after = extra.after, words[after].script.paragraph == paragraph else { continue }
            indices.insert(extra.spoken)
        }
        return Transcript(indices.sorted().map { transcript.words[$0] })
    }
}

extension Transcript.Alignment {
    static let gap = 1.0
    static let joining = 0.8

    static func divide(_ span: Range<Rational>, _ first: Int, _ second: Int) -> Rational {
        let share: Rational
        do throws(Rational.Error) {
            share = try Rational(numerator: first, denominator: first + second)
        } catch {
            share = .half
        }
        return span.lowerBound + (span.upperBound - span.lowerBound) * share
    }

    static func path(_ s: [Swift.String], _ t: [Swift.String]) -> [Transcript.Alignment.Step] {
        let width = t.count + 1
        var cost = Array(repeating: Double.infinity, count: (s.count + 1) * width)
        var back = Array(repeating: Step(move: .extra, exact: false), count: (s.count + 1) * width)
        cost[0] = 0
        for cell in (0..<cost.count).dropFirst() {
            let i = cell / width
            let j = cell % width
            var best = Double.infinity
            var choice = Step(move: .extra, exact: false)
            func consider(_ candidate: Double, _ step: Step) {
                if candidate < best {
                    best = candidate
                    choice = step
                }
            }
            if i > 0, j > 0 {
                let likeness = Transcript.likeness(s[i - 1], t[j - 1])
                if likeness > 0.5 { consider(cost[cell - width - 1] + 1 - likeness, Step(move: .both, exact: likeness == 1)) }
            }
            if i > 1, j > 0 {
                let likeness = Transcript.likeness(s[i - 2] + s[i - 1], t[j - 1])
                if likeness > 0.9 { consider(cost[cell - 2 * width - 1] + joining + 1 - likeness, Step(move: .joined, exact: likeness == 1)) }
            }
            if i > 0, j > 1 {
                let likeness = Transcript.likeness(s[i - 1], t[j - 2] + t[j - 1])
                if likeness > 0.9 { consider(cost[cell - width - 2] + joining + 1 - likeness, Step(move: .split, exact: likeness == 1)) }
            }
            if i > 0 { consider(cost[cell - width] + gap, Step(move: .missing, exact: false)) }
            if j > 0 { consider(cost[cell - 1] + gap, Step(move: .extra, exact: false)) }
            cost[cell] = best
            back[cell] = choice
        }
        var steps: [Step] = []
        steps.reserveCapacity(s.count + t.count)
        var cell = cost.endIndex - 1
        while cell > 0 {
            let step = back[cell]
            steps.append(step)
            cell -= step.move.script * width + step.move.spoken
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
