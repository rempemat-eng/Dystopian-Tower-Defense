# One crew against the line

[Tested revision 9a60e7a5](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/9a60e7a57cd2998396a9d927997a702a29d8d64c) · [Campaign job logs](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50088439612) · [All 152 matchups](spam/Cells.csv) · [All 312 attempts](spam/Orders.csv) · [Wave reserves, placements and scores](spam/Ledger.jsonl) · [Simulation](../../../test/frontier/line/spam.gd)

**3 of 152 crew and stop pairs produced a clear.** The best single crew result was 1/8 (Stovepipe, Long sight, Gun nest). No single crew cleared every stop in these orders.

## Fixed purchase orders

Each cell shows Q / E. A number is the amount left in the depot at victory. L5 means lost during wave 5. Ratchet also has a third, mixed order with the refit choices from the original single-crew test. The total counts a stop once if any tested order won.

| Crew | Pass | Cut | Salt | Works | Ropewalk | Mill | Dock | Thaw | Clears |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Stovepipe | 16 / 3 | L18 / L17 | L16 / L8 | L14 / L13 | L4 / L4 | L11 / L11 | L4 / L4 | L15 / L15 | 1/8 |
| Gun nest | L15 / L16 | 14 / L13 | L13 / L13 | L16 / L12 | L4 / L4 | L17 / L11 | L10 / L13 | L16 / L16 | 1/8 |
| Long sight | 7 / 10 | L17 / L17 | L16 / L16 | L13 / L13 | L8 / L8 | L11 / L11 | L15 / L15 | L15 / L15 | 1/8 |
| Ratchet | L16 / L17 / L17 | L17 / L17 / L17 | L9 / L17 / L16 | L13 / L15 / L14 | L13 / L16 / L18 | L17 / L17 / L17 | L15 / L16 / L16 | L15 / L16 / L15 | 0/8 |
| Tow hook | L7 / L7 | L9 / L8 | L6 / L6 | L4 / L4 | L4 / L4 | L11 / L6 | L18 / L10 | L13 / L11 | 0/8 |
| Cloudburst | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Pitch pot | L8 / L7 | L7 / L8 | L7 / L6 | L4 / L4 | L4 / L4 | L11 / L11 | L4 / L4 | L16 / L11 | 0/8 |
| Road comb | L6 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L5 / L4 | 0/8 |
| Bottle rack | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L5 / L4 | L4 / L4 | L14 / L4 | L14 / L5 | 0/8 |
| Night watch | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Standpipe | L7 / L6 | L7 / L6 | L5 / L5 | L4 / L4 | L4 / L4 | L11 / L10 | L4 / L4 | L16 / L14 | 0/8 |
| Blade crew | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L6 | L4 / L4 | L4 / L5 | 0/8 |
| Line gang | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Stand scale | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Rag picker | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Checkweigher | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Mooring post | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Condenser | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |
| Gritter | L5 / L5 | L5 / L5 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | L4 / L4 | 0/8 |

## Where the defences held

| Stop | Successful crews | Failed attempts |
|---|---|---:|
| Deadwater Pass | Stovepipe, Long sight | 35/39 |
| Limekiln Cut | Gun nest | 38/39 |
| Salt Exchange | None | 39/39 |
| Low Tide Works | None | 39/39 |
| Ropewalk | None | 39/39 |
| Rag mill | None | 39/39 |
| Dry Dock 12 | None | 39/39 |
| The thaw line | None | 39/39 |

## What the test measures

- 3/152 Q orders, 2/152 E orders and 0/8 mixed Ratchet orders cleared the stop. That is 5 wins in 312 completed attempts. Each order runs in a fresh campaign replay, with all 19 jobs unlocked, no training, spells, depot purchases, retries or added scrap.
- Every shift opens with the usual Ratchet. Ratchet trials keep it and pay for every refit. Every other trial sells it before any traffic for 45 scrap, then pays full price to field only the named crew. Unused jobs fill the remaining desk slots. The purchase totals have been checked against the [price list](../1.7.1/upgrades/Prices.csv), including the free opening issue.
- The buyer uses the reference timing, salvage and local equipment. Starting from the known single-crew positions, it checks nearby ground, other surveyed positions and both verges if a site fails. The regular placement check and full build cost apply every time. The buyer finishes refitting one post before buying the next. Q and E tests can use remaining surveyed positions after the original list. The mixed Ratchet order stops at its original list.
- Every order reached its branch choice. In 110 of 152 matchups Q and E finished every wave with the same reserve. Matching reserves alone cannot show whether the refits worked identically. Every attempted hire found legal ground.
- The mixed Ratchet and Q Stovepipe results matched the separate campaign controls on every stop. All 230 end-of-wave reserves agreed across those 16 orders.
- This tests a repeatable strategy. Losing one does not rule out a different formation or earlier spending. Support crews can depend on a partner for damage. Use the previous build’s [mixed orders](../1.7.1/Search.md) and [paid absences](../1.7.1/Roster.md) to assess their value.

## Reproduce

From the project root run `godot --headless -s test/frontier/line/spam.gd -- deadwater Q`. Repeat with E and use each stop ID. For the historical Ratchet refits use `mix` instead of Q. An optional job ID limits testing to one crew. The [workflow](../../../.github/workflows/spam.yml) runs the full matrix.
