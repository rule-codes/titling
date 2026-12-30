# titling

Use this package when a film drawn as pictures of picture needs lettering over it: a caption, a told film's subtitles, a headline, a title whose letters arrive one by one, a wall of moving type, a bare counter, a readout, and a terminal's lines with their typing.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/titling", branch: "main")`
- `.product(name: "Titling", package: "titling")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Titling` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Titling

- `Titling` (enum)
- `Titling.Caption` (struct)
- `Titling.Caption.Moment` (struct)
- `Titling.Caption.Style` (struct)
- `Titling.Counter` (struct)
- `Titling.Counter.Moment` (struct)
- `Titling.Counter.Style` (struct)
- `Titling.Headline` (struct)
- `Titling.Headline.Line` (struct)
- `Titling.Headline.Line.Moment` (struct)
- `Titling.Headline.Moment` (struct)
- `Titling.Headline.Placement` (struct)
- `Titling.Headline.Style` (struct)
- `Titling.Marquee` (struct)
- `Titling.Marquee.Face` (enum)
- `Titling.Marquee.Moment` (struct)
- `Titling.Marquee.Style` (struct)
- `Titling.Passage` (struct)
- `Titling.Passage.Moment` (struct)
- `Titling.Passage.Style` (struct)
- `Titling.Passage.Word` (struct)
- `Titling.Readout` (struct)
- `Titling.Readout.Moment` (struct)
- `Titling.Readout.Style` (struct)
- `Titling.Readout.Style.Bar` (struct)
- `Titling.Readout.Style.Heat` (struct)
- `Titling.Slot` (struct)
- `Titling.Subtitle` (struct)
- `Titling.Subtitle.Moment` (struct)
- `Titling.Subtitle.Style` (struct)
- `Titling.Subtitle.Word` (struct)
- `Titling.Title` (struct)
- `Titling.Title.Letter` (struct)
- `Titling.Title.Moment` (struct)
- `Titling.Title.Style` (struct)
- `Titling.Title.Style.Run` (struct)
- `Titling.Transcript` (struct)
- `Titling.Transcript.Line` (struct)
- `Titling.Transcript.Line.Mark` (enum)
- `Titling.Transcript.Line.Moment` (struct)
- `Titling.Transcript.Moment` (struct)
- `Titling.Transcript.Row` (struct)
- `Titling.Transcript.Style` (struct)
- `Titling.Transcript.Style.Caret` (struct)
- `Titling.Typing` (struct)
- `Titling.Typing.Cadence` (struct)
