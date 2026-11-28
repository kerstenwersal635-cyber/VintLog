# App Store listing - VintLog

## Identity

| Field | Value |
| --- | --- |
| Name | VintLog - Winemaking Log |
| Subtitle | Gravity, sulfite, yeast nutrition |
| Bundle ID | com.luebberspobre.vintlog |
| SKU | VINTLOG001 |
| Primary language | English (U.S.) |
| Primary category | Food & Drink |
| Secondary category | Utilities |
| Price | Free |
| Copyright | 2026 Kubra Atasayar |

## Promotional text (170 max)

Stop guessing your sulfite. VintLog turns pH and free SO2 into a molecular number,
and tells you the grams of KMBS that get you there.

## Description

VintLog is a field notebook for people who make wine at home and care about the
numbers behind a stable bottle.

EVERY BATCH IN ONE PLACE
Record style, fruit, volume, yeast and target ABV. Move a batch through primary,
secondary, aging and bottled, and see how long it has been going.

READINGS THAT MEAN SOMETHING
Log specific gravity, pH, titratable acidity and temperature. VintLog converts
gravity to Brix and tracks alcohol as the must ferments, with a trend line for
every batch.

THE THREE CALCULATIONS THAT MATTER
Molecular sulfite: free SO2 is only half the story. Enter pH and free SO2 and see
the molecular fraction, or set a molecular target and get the grams of KMBS to add.
Yeast nutrition: the YAN shortfall and the diammonium phosphate dose to close it.
Chaptalisation: grams of sugar to lift a must from today's gravity to your target ABV.

TASKS
Racking, nutrient additions and bottling dates, per batch, with due dates that
actually correspond to the batch in front of you.

TAKE IT WITH YOU
Export every reading to CSV for a spreadsheet, a club log or a competition entry.

PRIVATE BY CONSTRUCTION
No account. No sign-up. No network access. No third-party SDKs. Everything is on
the device and leaves only when you export it.

Keywords: winemaking, wine, sulfite, SO2, gravity, hydrometer, yeast, must, cellar, homebrew

## URLs

| Field | Value |
| --- | --- |
| Support URL | https://luebberspobre494-commits.github.io/VintLog/support.html |
| Privacy Policy URL | https://luebberspobre494-commits.github.io/VintLog/privacy.html |
| Marketing URL | (optional, leave empty) |

## App Review notes

VintLog has no account system and no network access. All data is created on the
device and stored with SwiftData; the app is fully usable offline.

Everything in the app is reachable from the first screen:

1. Cellar tab -> "+" creates a batch (name, fruit, style, volume).
2. Open the batch -> "Add reading" logs gravity, pH, TA and temperature.
3. Lab tab -> pick a batch to see gravity and ABV charts.
4. Doses tab -> the three calculators work with the default values already entered.
5. Tasks tab -> "+" creates a task against a batch.
6. Settings -> "Share CSV" exports the reading history.

No credentials are required to review any of this.

## Guideline 4.3 answers

**What does this app do that a generic note app does not?**
VintLog implements winemaking-specific maths: molecular SO2 from free SO2 and pH,
the KMBS mass to reach a molecular target, YAN shortfall and DAP dosing, and sugar
addition for a target ABV. A generic list or note app has none of these.

**Who is it for?**
Home winemakers and small-scale producers who keep a paper log and use browser
calculators instead of one tool.

**What is the core loop?**
Create a batch -> log readings as it ferments -> run the calculators when adding
sulfite or nutrients -> tick off tasks -> export the log.

**Why is it not a reskin of another app?**
The calculations, the batch/stage model and the tab structure are specific to
winemaking. The app contains no template, web view, or content aggregator.

## Screenshots to capture

6.9 inch (1320 x 2868) or 6.1 inch (1179 x 2556), four frames:

1. Cellar with two or three batches at different stages.
2. Lab with a gravity chart that has at least four readings.
3. Doses with a non-zero sulfite result.
4. A batch detail with readings and additions.

Demo data suggestion: one red at secondary, one white aging, one fruit batch bottled.
