# VintLog

A field notebook for home winemaking: batches, gravity and pH readings, additions,
and the three calculations that actually matter on a small scale.

## Why it exists

Most home winemakers keep a paper notebook and a browser tab full of calculators.
VintLog keeps the log and the maths together, offline, with no account.

The three calculators are the differentiator:

1. **Molecular sulfite.** Free SO2 alone says nothing; the effective (molecular)
   fraction depends on pH. Enter pH and free SO2 and VintLog shows the molecular
   value plus the grams of KMBS needed to hit a target.
2. **Yeast nutrition.** YAN shortfall and the diammonium phosphate dose to close it.
3. **Chaptalisation.** Grams of sugar to raise a must from its current gravity to
   a target ABV.

## Tabs

| Tab | What it does |
| --- | --- |
| Cellar | Batches with style, stage, volume, days since start. Create and edit. |
| Lab | Gravity and ABV charts for the selected batch, plus the reading list. |
| Doses | The three calculators above. |
| Tasks | Racking, nutrient and bottling reminders per batch. |
| Settings | Counts, CSV export, privacy statement, links. |

## Data

SwiftData, three models (`Batch`, `Reading`, `Addition`) plus `Task`, linked by a
`UUID` foreign key rather than SwiftData relationships - that keeps predicates and
migrations simple.

All maths lives in `Sources/Services/WineMath.swift` and is covered by
`Tests/VintLogTests.swift`.

## Build

The Xcode project is generated from `project.yml` with XcodeGen; there is no
`.xcodeproj` in the repository.

```
xcodegen generate
xcodebuild -project VintLog.xcodeproj -scheme VintLog -destination 'generic/platform=iOS Simulator' build
```

CI: `codemagic.yaml` defines `ios-build` (compile only), `ios-testflight` and
`ios-adhoc` (web install page on GitHub Pages).

## Privacy

No account, no network calls, no analytics, no third-party SDKs. Export is a local
CSV written to the app's temporary directory and handed to the system share sheet.
