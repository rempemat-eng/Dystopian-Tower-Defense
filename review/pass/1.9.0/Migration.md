# Returning crews · 1.9.0

**An eight-stop clear opens The long siphon.** A part-played line still opens at its first uncleared stop. Continue remembers the last stop through Chain ferry, even when the saved window and zoom preferences predate the extension. A Regional Line attempt still ends when the app closes.

## What carries over

Opening the new version reads the signed eight-stop book at `user://main-06.cfg`. The first successful change copies the complete record to `user://main-06-v7.cfg` and verifies it before installation. The old file stays untouched. Older and newer versions then have independent records. Changes made later in the older app do not merge.

The copy keeps crew choices, paid ranks, perks, fittings, lessons, field discoveries, the two archived crews, Challenge clears and Infinite bests. A player who earned the old eight-stop completion bonus keeps both stamps. It cannot be earned twice.

| New stop | Arrival | Challenge | Stock |
|---|---|---|---|
| 09 · The long siphon | Clear The thaw line | Dry header | Water |
| 10 · First draw | Clear the siphon, issue Wrecking ball | Cold chain | Medicine |
| 11 · Wind registry | Clear First draw | Headwind | Water |
| 12 · Chain ferry | Clear Wind registry, issue Quay runner | Same tide | Diesel |

Both crews keep all three permanent ranks and either perk when taken back to an earlier stop. Wrecking ball gets 5% more fire rate per stamp, then hits either heavy or light traffic 15% harder. Quay runner gets 5% more range per stamp, then a 20% bonus to the first shot after crossing or 10% on other shots. Swapping a paid perk is free. The shift's five paid refits stay separate.

A fresh twelve-stop book can earn **48 stars and 132 stamps**. Each stop awards two stamps per Campaign star, two for the Challenge and one each at Infinite waves 5, 10 and 15. At most 126 can be in crew training and 9 in spells, so even a perfect new book leaves three fittings or ranks to choose between. Full refunds remain available. Older difficulty receipts can leave a returning player with more.

## Safety checks

Changing the old file while the first copy is in progress prevents a stale write. Newer formats pause saving instead of replacing a newer record with an older fallback. Reset line signs an empty primary and fallback and blocks a fresh import from older versions. A genuinely torn write can recover the previous verified page. A player who wants a backup should copy the whole Dustline user data folder before resetting.

From the project root run `godot --headless -s test/frontier/line/return_book_test.gd`. The fixture uses private files, never player records. The release check covered 136 assertions including the eight-stop handoff, reopens, competing saves, future formats, reset and the last-stop cursor. `progress_test.gd` passed 837 checks and `infinite_test.gd` passed 6,331, including both Keep going paths and direct launches on all twelve stops. Those tests use constructed finishes to isolate payout timing. The full-traffic runs are separate.
