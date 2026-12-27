extension Transcript.Alignment.Step {
    enum Move: Hashable, Sendable {
        case both
        case joined
        case split
        case missing
        case extra
    }
}

extension Transcript.Alignment.Step.Move {
    var script: UInt8 {
        switch self {
        case .both, .split, .missing: 1

        case .joined: 2

        case .extra: 0
        }
    }

    var spoken: UInt8 {
        switch self {
        case .both, .joined, .extra: 1

        case .split: 2

        case .missing: 0
        }
    }
}
