extension Transcript.Alignment {
    struct Step: Hashable, Sendable {
        var move: Transcript.Alignment.Step.Move
        var exact: Bool
    }
}
