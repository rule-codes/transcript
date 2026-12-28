# transcript

Use this package when speech in a recording must become words with times, or when a text that was read aloud must be matched to what was heard, word by word, to time captions or to choose between takes.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/transcript", branch: "main")`
- `.product(name: "Transcript", package: "transcript")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Transcript` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Transcript

- `Transcript` (struct)
- `Transcript.Alignment` (struct)
- `Transcript.Alignment.Extra` (struct)
- `Transcript.Alignment.Heard` (struct)
- `Transcript.Alignment.Word` (struct)
- `Transcript.Script` (struct)
- `Transcript.Script.Word` (struct)
- `Transcript.Word` (struct)
