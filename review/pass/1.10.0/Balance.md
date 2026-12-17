# Regional Line · 13 to 16

[Linux run 50148884905](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148884905) · `d21ead1c` · [48 runs, raw orders and receipts](Orders.jsonl.gz) · [Campaign regression, stops 09–12](Upper.jsonl.gz) · [Additional modes](Contracts.md)

The test driver commissions each stop through the campaign book, pays for a first placement and leaves the player’s save untouched. Each order begins with 20 reserve. Different starters draw their actual price from the same budget. Orders spend the initial allowance and earned scrap. Training, spells, repairs and wave retries are off.

48 reference runs, including 24 at 2×. The 4 ledgers cover 111 dispatches and 401 wave outcomes across GOOD, A, B and WEAK. The two single-crew orders appear as controls.

## Findings

All 4 GOOD builds met the timing and pressure thresholds. 12 mixed orders won. The 8 Ratchet-only and Stovepipe-only controls lost.

| Stop | Mixed wins | 60–80% reach | Quiet | Easy streak | Reach by third | GOOD scrap left | Gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [13 · Filter beds](13-beds.md) | 3/3 | 18/26 · 69% | 25.0% | 1 | 72.9% / 71.5% / 81.1% | 74 | Pass |
| [14 · Snow gallery](14-gallery.md) | 3/3 | 23/27 · 85% | 24.6% | 0 | 67.4% / 72.5% / 74.6% | 47 | Pass |
| [15 · Kilometre zero](15-zero.md) | 3/3 | 25/28 · 89% | 15.9% | 0 | 63.4% / 71.5% / 75.7% | 114 | Pass |
| [16 · Tap street](16-taps.md) | 3/3 | 23/30 · 77% | 26.0% | 1 | 60.8% / 70.9% / 74.2% | 39 | Pass |

GOOD must clear at least 25 waves in 26–30 minutes of traffic, retain 12–17 reserve, keep at least 60% of waves in the 60–80% reach band, have less than 30% quiet time, and avoid more than two consecutive waves below 60% reach. Average reach must be greatest in the last third. GOOD, A and B must win with three different sets of fielded crews, at least two opening choices and at least two wins without Long sight. Chain ferry and Tap street must each peak in the final three waves. A wave can take at most six reserve. All three winning orders must find a target by 4.5 seconds, have a legal target for at least half the opening wave and close with less than 150 scrap. Each alternative must have at least half its waves in the 60–80% band.

## Outcomes

| Stop | Store | GOOD | A | B | WEAK | Ratchet only | Stovepipe only |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [13 · Filter beds](13-beds.md) | Water | 14 left · 2★ | 16 left · 2★ | 19 left · 3★ | Lost W12 | Lost W9 | Lost W5 |
| [14 · Snow gallery](14-gallery.md) | Heating oil | 13 left · 2★ | 13 left · 2★ | 8 left · 1★ | Lost W27 | Lost W16 | Lost W24 |
| [15 · Kilometre zero](15-zero.md) | Water | 16 left · 2★ | 12 left · 2★ | 14 left · 2★ | Lost W19 | Lost W16 | Lost W16 |
| [16 · Tap street](16-taps.md) | Water | 14 left · 2★ | 11 left · 1★ | 19 left · 3★ | Lost W10 | Lost W9 | Lost W4 |

GOOD, A and B reinvest between waves and during traffic. They collect valuable or contested wrecks. WEAK builds at most four posts, buys only between waves and leaves surviving wrecks to wave-end collection. The Stovepipe control sells its opening Ratchet before wave one. The single-crew tests buy along GOOD’s route first and then try remaining sites. The [single-crew sweep](Solo.md) tests both branches separately. The single-crew sweep searches for a legal pad around each unavailable site. None of these controls explores all possible defensive orders.

## Time at normal and double speed

| Stop | Waves | Traffic 1× | Traffic 2× | Sitting 1× | Sitting 2× |
| --- | --- | --- | --- | --- | --- |
| [13 · Filter beds](13-beds.md) | 26 | 28:47 | 14:24 measured | 35:32 | 21:09 |
| [14 · Snow gallery](14-gallery.md) | 27 | 29:11 | 14:36 measured | 36:11 | 21:36 |
| [15 · Kilometre zero](15-zero.md) | 28 | 29:03 | 14:32 measured | 36:18 | 21:47 |
| [16 · Tap street](16-taps.md) | 30 | 29:15 | 14:37 measured | 37:00 | 22:22 |

Traffic uses the exact combat clock excluding build breaks, reading and pauses. The wave ledgers round individual 0.1-second samples. A 2× estimate halves the measured 1× clock. Measured 2× times use their own playback frames. Both sitting estimates add 30 seconds to open and 15 seconds for each later build break.

## Limits and review points

- **Filter beds.** GOOD had no legal target for 53.9% of W5. Its longest uninterrupted wait was 6.2 s on W8. The largest loss was 2 on W22. The highest closing balance was 175 scrap on W12. The longest gap between purchases was 1 wave. Order A cleared with 31.0% quiet.
- **Snow gallery.** GOOD had no legal target for 37.3% of W2. Its longest uninterrupted wait was 14.4 s on W2. The largest loss was 4 on W18. The highest closing balance was 137 scrap on W10. The longest gap between purchases was 1 wave. In order B, the final machine reached the gate with 1163 of 3266 health. The Stovepipe-only order reached W24. Try other placements before ruling it out.
- **Kilometre zero.** GOOD had no legal target for 33.7% of W1. Its longest uninterrupted wait was 5.5 s on W4. The largest loss was 2 on W28. The highest closing balance was 165 scrap on W23. The longest gap between purchases was 1 wave. In order B, the final machine reached the gate with 397 of 4088 health.
- **Tap street.** GOOD lost its only six water on W30. It broke the first two couplings, but the intake reached town with 93 of 2,305 hull. The third winning order destroyed it. GOOD had no legal target for 50.3% of W2. Its longest uninterrupted wait was 4.5 s on W15. The largest loss was 6 on W30. The highest closing balance was 220 scrap on W1. The longest gap between purchases was 1 wave. Order A cleared with 35.9% quiet. In order A, the final machine reached the gate with 331 of 2305 health. Order B cleared with 35.6% quiet.

Pressure samples every 0.1 s. Quiet measures time without a legal target, including empty approaches. It does not measure how often the player clicks. A cutoff can register zero remaining metres without a reserve loss. The reinforced cab is scheduled at the midpoint of each shift. Verify the formation check with the strict runner because REF carries the dispatch description but omits the foreman code. These tests measure scripted feasibility and provide no frame time or human playtest evidence.

## Reproduction

`godot --headless -s test/season/runs.gd -- beds,gallery,zero,taps all 1,2 strict` runs both clocks for all six orders on each of these four stops. Save the REF lines, or expand the supplied Orders.jsonl.gz with `gzip -dc Orders.jsonl.gz > REF`. Then run `python3 test/season/ledger.py REF output-folder --strict`. Strict mode returns a failing status for a missed gate. The checksum is for the expanded file. Stops 09–12 cleared the same strict checks at both speeds in [Linux run 50148917307](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148917307). Recheck those controls by substituting Upper.jsonl.gz.

SHA-256 `b6578056df7383185844131697c61b7420d224f873625750eda3546e1373cc44`
