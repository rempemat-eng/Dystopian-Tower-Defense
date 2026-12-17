# Taking an earlier route into 2.0

Previous clears, best ratings, Training, crew orders, Infinite records and known field cards follow their stop IDs. The first edition-nine save includes two extra pages for Ultra checkpoints and best seals. Any valid Tap street clear opens Ultra, even if the ending already played in 1.10.0. The profile and the route book are separate. Neither a translated name nor a key binding is a save ID.

## Upgrade and rollback

Back up the entire Dustline folder before upgrading. On macOS it is at `~/Library/Application Support/Godot/app_userdata/Dustline/`. Close any earlier copy of the game first.

The game looks for `main-06-v9.cfg`. On first use it checks the sixteen-stop `main-06-v8.cfg`, twelve-stop `main-06-v7.cfg`, then `main-06.cfg` and the original `line-eight.cfg`. A valid earlier route stays in its file. New results go to edition nine. Going back to an older game will show its earlier progress. Changes to the two books do not merge later. Both builds can read the settings profile, so keep the backup.

A damaged primary can recover from a completed write or a backup. A newer unsupported edition is protected from writes. A damaged earlier book without a usable backup pauses saving. Preserve the files if you see a warning. Version migration covers progress and preferences. An old mid-shift checkpoint tied to a retired road or incompatible position may require starting the stop again.

## What was exercised

| Source | Test and result |
|---|---|
| Classic versions 1–10 | [Ten fixtures](../../../test/finish/legacy.gd) exercised the JSON reader, first-run import and reload. Each brought a Standard Pass clear, personal best and saved audio controls forward once. The original file stayed byte-identical. All 80 checks passed. |
| Survey and editions 2–3 | [Progress](../../../test/frontier/line/progress_test.gd) tested all nine survey lengths, earlier pay, overlapping classic records, invalid data and repeated launches. 929 checks passed. |
| Editions 4–5 | [Training](../../../test/frontier/line/training_migration_test.gd) checked old rank refunds, active choices, spell fittings and the two retired posts. No failures. |
| Editions 6–7 | [Expansion](../../../test/frontier/line/return_book_test.gd) reopened eight- and twelve-stop books and checked recovery, newer saves and concurrent edits. 240 checks passed. |
| Editions 8–9 | [Ultra](../../../test/frontier/line/ultra_book_test.gd) checked sealed imports, checkpoint crews, forfeits, best records, failed writes and reward limits. 817 checks passed. |
| Active route | [Campaign journey](Journey.md) loaded one new route through all sixteen clears, replayed the ending stop and verified purchases and refunds. |

[Cross-edition test](../../../test/finish/cross_edition.sh) also ran four separate Godot processes against an isolated folder. Real 1.10.0 code wrote 46 stars and 118 stamps. The new build migrated them, saved an Ultra result in progress and reloaded. The older build still read 46 stars and 118 stamps. Its original route file passed SHA-256 comparison. All 106 checks passed. Earlier formats use fixtures. This does not simulate every save ever played on a Mac.
