# M3 · Upper line campaign tests

[Replays](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50139744729) · [Raw orders](Orders.jsonl.gz) · [Opening](Opening.md)

The test driver commissions each stop through the campaign book, pays for a first placement and leaves the player’s save untouched. Each order begins with 20 reserve. Different starters draw their actual price from the same budget. Orders spend the initial allowance and earned scrap. Training, spells, repairs and wave retries are off.

48 reference runs, including 24 at 2×. The four ledgers cover 101 dispatches and 357 wave outcomes across GOOD, A, B and WEAK. The two single-crew orders appear as controls.

## Findings

All four GOOD builds met the timing and pressure thresholds. Twelve mixed orders won. The eight Ratchet-only and Stovepipe-only controls lost.

| Stop | Mixed wins | 60–80% reach | Quiet | Easy streak | Reach by third | GOOD scrap left | Gate |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [9 · The long siphon](09-siphon.md) | 3/3 | 15/25 · 60% | 22.3% | 0 | 79.5% / 77.1% / 80.3% | 25 | Pass |
| [10 · First draw](10-draw.md) | 3/3 | 17/25 · 68% | 22.8% | 0 | 70.3% / 73.4% / 84.8% | 25 | Pass |
| [11 · Wind registry](11-registry.md) | 3/3 | 20/25 · 80% | 24.4% | 1 | 67.7% / 62.5% / 76.5% | 69 | Pass |
| [12 · Chain ferry](12-ferry.md) | 3/3 | 19/26 · 73% | 13.9% | 1 | 66.9% / 72.2% / 79.5% | 41 | Pass |

GOOD must clear at least 25 waves in 26–30 minutes of traffic, retain 12–17 reserve, keep at least 60% of waves in the 60–80% reach band, have less than 30% quiet time, and avoid more than two consecutive waves below 60% reach. Average reach must be greatest in the last third. GOOD, A and B must win with three different sets of fielded crews, at least two opening choices and at least two wins without Long sight. Chain ferry must peak in its last three waves. A wave can take at most six reserve. All three winning orders must find a target by 4.5 seconds, have a legal target for at least half the opening wave and close with less than 150 scrap. Each alternative must have at least half its waves in the 60–80% band.

## Outcomes

| Stop | Store | GOOD | A | B | WEAK | Ratchet only | Stovepipe only |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [9 · The long siphon](09-siphon.md) | Water | 16 left · 2★ | 9 left · 1★ | 14 left · 2★ | Lost W16 | Lost W25 | Lost W6 |
| [10 · First draw](10-draw.md) | Medicine | 14 left · 2★ | 17 left · 2★ | 13 left · 2★ | Lost W12 | Lost W24 | Lost W4 |
| [11 · Wind registry](11-registry.md) | Water | 16 left · 2★ | 10 left · 1★ | 14 left · 2★ | Lost W11 | Lost W12 | Lost W12 |
| [12 · Chain ferry](12-ferry.md) | Diesel | 15 left · 2★ | 8 left · 1★ | 9 left · 1★ | Lost W15 | Lost W15 | Lost W4 |

GOOD, A and B reinvest between waves and during traffic. They collect valuable or contested wrecks. WEAK builds at most four posts, buys only between waves and leaves surviving wrecks to wave-end collection. The Stovepipe control sells its opening Ratchet before wave one. The single-crew tests buy along GOOD’s route first and then try remaining sites. The [single-crew sweep](Solo.md) tests both branches separately. Neither test searches for optimal sites.

## Time at normal and double speed

| Stop | Waves | Traffic 1× | Traffic 2× | Sitting 1× | Sitting 2× |
| --- | --- | --- | --- | --- | --- |
| [9 · The long siphon](09-siphon.md) | 25 | 28:11 | 14:06 measured | 34:41 | 20:36 |
| [10 · First draw](10-draw.md) | 25 | 28:35 | 14:18 measured | 35:05 | 20:48 |
| [11 · Wind registry](11-registry.md) | 25 | 27:22 | 13:41 measured | 33:52 | 20:11 |
| [12 · Chain ferry](12-ferry.md) | 26 | 27:26 | 13:43 measured | 34:11 | 20:28 |

Traffic uses the exact combat clock excluding build breaks, reading and pauses. The wave ledgers round individual 0.1-second samples. A 2× estimate halves the measured 1× clock. Measured 2× times use their own playback frames. Both sitting estimates add 30 seconds to open and 15 seconds for each later build break.

## Limits and review points

- **The long siphon.** GOOD had no legal target for 50.9% of W2. Its longest uninterrupted wait was 7.2 s on W15. The largest loss was 3 on W3. The highest closing balance was 140 scrap on W23. The longest gap between purchases was 1 wave. Order B cleared with 14/25 waves in band. The Ratchet-only order reached W25. Try other placements before ruling it out.
- **First draw.** GOOD had no legal target for 49.5% of W2. Its longest uninterrupted wait was 8.8 s on W3. The largest loss was 3 on W23. The highest closing balance was 112 scrap on W7. The longest gap between purchases was 1 wave. In order B, the final machine reached the gate with 260 of 2496 health. The Ratchet-only order reached W24. Try other placements before ruling it out.
- **Wind registry.** GOOD had no legal target for 45.0% of W8. Its longest uninterrupted wait was 10.6 s on W8. The largest loss was 3 on W20. The highest closing balance was 148 scrap on W23. The longest gap between purchases was 1 wave. In order A, the final machine reached the gate with 1208 of 1848 health. In order B, the final machine reached the gate with 921 of 1848 health.
- **Chain ferry.** GOOD had no legal target for 31.3% of W4. Its longest uninterrupted wait was 5.4 s on W7. The largest loss was 4 on W26. The highest closing balance was 120 scrap on W6. The longest gap between purchases was 1 wave. In order A, the final machine reached the gate with 1205 of 3811 health. Order B cleared with 13/26 waves in band.

Pressure samples every 0.1 s. Quiet measures time without a legal target, including empty approaches. It does not measure how often the player clicks. A cutoff can register zero remaining metres without a reserve loss. The foreman is scheduled at wave 13 on these four layouts. Verify the formation check with the strict runner because REF carries the dispatch description but omits the foreman code. These tests measure scripted feasibility and provide no frame time or human playtest evidence.

## Reproduction

`godot --headless -s test/season/runs.gd -- all all 1,2 strict` runs all orders on the four upper stops. Save the REF lines, with or without their prefix, then run `python3 test/season/ledger.py REF output-folder --strict`. Strict mode returns a failing status for a missed gate. The input checksum identifies the underlying run.

SHA-256 `f0ddda8dd8c1c6d17f319682f34a2dc4e7b7dc6c8b3433039acd5b610adf2d32`
