# Campaign journey · one new save

**16 stops cleared in order.** The GOOD pilots played all 372 Campaign waves with no Training purchases, spells or repairs. They earned **35 of 48 Campaign stars** and **70 stamps**. The finale and credits played once. Replaying Tap street added no rewards and left all 16 results intact.

[Linux run 50157938933](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157938933) · source `ca99c79259` · Godot 4.7.2 · 4,092 checks · 36 reloads · 0 failed checks

## First clears

The clock counts traffic at 60 simulation ticks per second, with build and card time excluded. It totals **7 h 07 min 54 s** at 1×. Scrap shows purchases and refits within that stop. The stamp balance carries forward. [Raw receipts](Journey.json) include both scripts’ crew lists, the replay, and WEAK’s reserve after each wave.

**WEAK** builds four posts and rarely upgrades. It earned two stars from the first two stops, then lost on Salt Exchange wave 13 after **1 h 00 min 25 s** of total traffic. Low Tide Works remained locked. Rows 4–16 in the WEAK column are independent first-visit tests. Their outcomes never opened the next stop or earned any Campaign stamps.

| # | Stop | Waves | GOOD 1× min:sec | GOOD reserve | Stars | WEAK reserve · stars or loss | Stamps earned → bank | Scrap spent | Posts on the field |
|--:|:--|--:|--:|:--|--:|:--|--:|--:|:--|
| 01 | Deadwater Pass | 18 | 22:02 | 20 water | 3 | 8 · 1★ | +6 → 6 | 2,093 | Ratchet, Stovepipe, Tow hook |
| 02 | Limekiln Cut | 18 | 22:43 | 19 water | 3 | 5 · 1★ | +6 → 12 | 1,954 | Ratchet, Stovepipe, Cloudburst, Pitch pot |
| 03 | Salt Exchange | 18 | 24:33 | 15 water | 2 | Lost W13 | +4 → 16 | 1,922 | Ratchet, Stovepipe, Cloudburst, Long sight, Tow hook |
| 04 | Low Tide Works | 18 | 24:40 | 15 water | 2 | Lost W13 | +4 → 20 | 1,918 | Ratchet, Stovepipe, Cloudburst |
| 05 | Ropewalk | 22 | 26:00 | 20 water | 3 | Lost W11 | +6 → 26 | 2,128 | Ratchet, Line gang, Long sight, Stovepipe, Stand scale, Blade crew |
| 06 | Rag mill | 22 | 26:14 | 14 water | 2 | Lost W14 | +4 → 30 | 1,933 | Ratchet, Night watch, Long sight, Rag picker, Gun nest |
| 07 | Dry Dock 12 | 22 | 28:11 | 12 diesel | 2 | Lost W16 | +4 → 34 | 2,137 | Ratchet, Checkweigher, Mooring post, Stovepipe, Long sight |
| 08 | The thaw line | 22 | 28:12 | 14 heating oil | 2 | Lost W16 | +4 → 38 | 2,093 | Ratchet, Condenser, Gritter, Long sight, Stovepipe |
| 09 | The long siphon | 25 | 28:11 | 16 water | 2 | Lost W16 | +4 → 42 | 2,733 | Ratchet, Stovepipe, Line gang, Long sight, Gun nest, Tow hook |
| 10 | First draw | 25 | 28:35 | 14 medicine | 2 | Lost W12 | +4 → 46 | 2,281 | Ratchet, Gun nest, Cloudburst, Long sight, Stovepipe, Wrecking ball |
| 11 | Wind registry | 25 | 27:22 | 16 water | 2 | Lost W11 | +4 → 50 | 2,328 | Ratchet, Stovepipe, Gun nest, Long sight |
| 12 | Chain ferry | 26 | 27:26 | 15 diesel | 2 | Lost W15 | +4 → 54 | 2,451 | Ratchet, Gun nest, Night watch, Quay runner, Long sight, Mooring post |
| 13 | Filter beds | 26 | 27:56 | 14 water | 2 | Lost W12 | +4 → 58 | 3,072 | Ratchet, Gun nest, Stovepipe, Night watch, Blade crew, Tow hook |
| 14 | Snow gallery | 27 | 29:02 | 13 heating oil | 2 | Lost W27 | +4 → 62 | 3,041 | Ratchet, Bore gun, Gun nest, Gritter, Bottle rack, Road comb |
| 15 | Kilometre zero | 28 | 28:32 | 16 water | 2 | Lost W19 | +4 → 66 | 2,629 | Ratchet, Gun nest, Night watch, Stovepipe, Bore gun, Rag picker |
| 16 | Tap street | 30 | 28:15 | 14 water | 2 | Lost W10 | +4 → 70 | 3,397 | Ratchet, Gun nest, Tow hook, Bore gun, Cloudburst, Stovepipe |

## Check against the shift tests

All 16 first clears matched the independent GOOD runs on elapsed ticks, waves cleared, reserve, stars, scrap spent and scrap left. The 16 WEAK receipts also matched the independent runs on total ticks, closing scrap and every wave’s reserve. Compare the [first eight stops](Pressure.md) and [last eight](Return.md). The scripted route included Ratchet on all 16 stops. The other orders show how much of a difference crew selection makes.

## Cross-stop checks

- **Start and unlocks.** The test used a fresh route file. Continue offered the first uncleared stop. Each clear opened the following stop, Challenge and Infinite. Each issued loadout was saved and reopened before dispatch. A correctly sized substitution with Stop block or Shift bell was refused at every stop.
- **Field cards.** The book recorded 22 crews, 39 enemy types and 3 spells without a duplicate. Spillway, Blasting charge and Roadblock became available at stops 1, 3 and 5.
- **Receipts.** Every wave honoured its reserve cap. Purchases stayed within the kit and budget. Reopening the book kept the best score and field discoveries. Repeating the same result paid nothing.
- **Finale.** Three story panels and credits advanced with Enter while Victory was frozen. Closing credits restored Victory. Keep going opened Infinite with the paid posts intact and zero extra waves banked. The 30-wave Campaign replay matched the original tick count, scrap and reserve. It triggered no second ending.
- **Refunds.** A Ratchet rank and a Spillway fitting cost two stamps together. A reload preserved the debit. Refunding both restored all 70 stamps and the 16 results survived another reload.

## Staging fault resolved

[An earlier staging run](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50153773336) stopped before wave 1. A partial UI update referenced the shared text helper before its HUD declaration was included. The full rerun passed with that dependency included.

## Reproduce

After import, run `godot --headless -s test/finish/journey.gd` and `godot --headless -s test/finish/four_posts.gd`. The full journey uses a separate book and deletes its own files. It runs Campaign dispatch, paid orders, combat, save files, rewards and the ending controller directly. It checks unlocks for Challenge and Infinite. It does not play those extra modes, evaluate Ultra, navigate menus by mouse, judge the rendered film or measure Mac performance.
