# The return draw · Overtime

The coast is primed. The inland draw opens at 05.40. If the crew stays on, the Board keeps sending orders under the same ticket.

Clear a regular shift and select **Overtime** at that stop. The first ten waves use the campaign roster. After that, a five-wave cycle alternates four local dispatches and one inspection. Each new book rotates the dispatches and changes the order of following groups. The first group remains recognizable in the forecast. The Cut still assigns every ground vehicle to its own grade. The other three sites retain the double crossing, rail timetable and flood schedule respectively.

![Limekiln contract and personal best](Overtime.png)

## The break between trains

The wave gauge gives the inspection date. Read the first convoy along the bottom edge before you spend. Every inspection after the first ten waves returns a seal. Use **J** to order a repair once the three standard allowances have been used. It costs 240 scrap and restores one water. The portable kit trades the entire resupply for one 40-scrap repair.

![Kiln inspection](Inspection.png)

![The next dispatch](Forecast.png)

Press **P** between waves to stand down. The score is the number of completed waves, even if the last convoy costs the rest of the reserve. Continuing is safe for the record. Standing down gives a final ledger and releases the checkpoint. A regular win, the coast film, stars and challenges remain independent.

![Standing down](Break.png)

![Final receipt](Receipt.png)

## Scripted checks

The original 120 campaign orders still returned the same per-wave results as the [four-stop release](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/v1.3-rc1). The four extended Standard orders below start from fresh runs. The harness buys extra crews from the issued slots, reopens the save, compares 1× with 2× and continues to failure or wave 34. Water can also be spent on the Spillway. [Full receipts](Overtime.csv).

| Stop | Order | Water after 15 | Scrap after 15 | First leak past 10 | Waves held | Final scrap |
|---|---|---:|---:|---:|---:|---:|
| Deadwater Pass | Glass | 6 | 134 | 15 | 19 | 199 |
| Limekiln Cut | Prism | 3 | 104 | 13 | 16 | 71 |
| Salt Exchange | Press | 7 | 151 | 22 | 23 | 326 |
| Low Tide Works | Beacon | 5 | 168 | 14 | 17 | 84 |

The first curve left fully staffed sites untouched for too long. Glass lasted to wave 39 with 2,710 spare scrap. A smoother curve now raises the incoming strength by wave, independently of the rotating card. The twelve stop and difficulty combinations have dispatch, save and UI checks into three figures. Those are constructed boundary tests. The long-run results above describe Standard play only.

### Medium

The profiling order uses the same opening loadout and an extended purchase list. It holds the fan after ten and uses the campaign driver's actions to keep the timing run reproducible. It samples the peak of waves 11–15 on each road. Each row covers 120 live 1280 × 720 frames on Linux llvmpipe with native world and UI resolution. [Frame log](Frames.csv).

| Stop | Wave | Visible | Mean ms | p95 ms | FPS |
|---|---:|---:|---:|---:|---:|
| Deadwater Pass | 14 | 27 | 65.92 | 77.05 | 15.2 |
| Limekiln Cut | 15 | 22 | 78.22 | 90.90 | 12.8 |
| Salt Exchange | 12 | 17 | 61.05 | 72.35 | 16.4 |
| Low Tide Works | 15 | 22 | 79.24 | 97.62 | 12.6 |

These measurements include more operating crews than most campaign waves. They establish no Mac frame rate. Captures use the real Cut order with the regular unlock seeded. Long shifts can still favour one class of traffic. After five waves the same set of named orders returns with a different dispatch sequence. The game retains one generated order at a time, holds extra arrivals at the gates above 36 live vehicles and validates saved wave numbers through 999,999.

### Reproduce

Run from the root with Godot 4.7.2. The timed pass needs a display and an idle computer.

```sh
godot --headless -s test/overtime_replay_test.gd -- all 1 34
godot --resolution 1280x720 --disable-vsync -s test/performance.gd -- --overtime --matched --tier=1
```

The fixed pads still give Press the most forgiving late hold. With extra repairs, the first leak came on wave 22 instead of wave 23. That order finished with 326 scrap, down from 831. The Cut and Works fell much sooner. Overtime records compare within one stop and difficulty.

## Shift relief

![Day and Night at the Cut](Night.png)

![Workshop with the relief van fitted](Workshop.png)

![Unissued key preview before wave six](Van.png)

Day and Night start as copies of your last order on that stop. Previewing the exchange leaves the register and the run alone. Confirming replaces one vacant key for the remainder of this run. The reserve driver takes the place of the repair stock, including any additional seals in Overtime.

![Relief deployed and the dock updated](NewKey.png)

### Would the van have helped?

Low Tide Works, Standard. All three drivers reach wave six with 19 water and 201 scrap. On the first run only, the driver trades the vacant Standpipe key for Long sight. All three use the same berth and take the fifth crew to its capstone. The gate traffic splits the results on wave ten.

| Wave | Van and Long sight | Van held back | Standpipe and repairs |
|---|---|---|---|
| 1 | 20 / 103 | 20 / 103 | 20 / 103 |
| 2 | 20 / 197 | 20 / 197 | 20 / 197 |
| 3 | 20 / 250 | 20 / 250 | 20 / 250 |
| 4 | 20 / 241 | 20 / 241 | 20 / 241 |
| 5 | 19 / 201 | 19 / 201 | 19 / 201 |
| 6 | 18 / 278 | 18 / 278 | 18 / 278 |
| 7 | 17 / 244 | 17 / 244 | 17 / 244 |
| 8 | 16 / 238 | 16 / 234 | 16 / 234 |
| 9 | 14 / 88 | 14 / 90 | 14 / 90 |
| 10 | 11 / 216 | 0 / 159 | 0 / 79 |

Water / scrap after each wave. The exchange wins. Both controls lose at the Gate tug, including the run that spent 80 on a repair. The remaining 216 scrap is a weakness of this late buying order. A player who knows the convoy in advance can take Long sight from the start and keep the seals. The van is insurance against a bad read of the second half.

Reproduce with `godot --headless -s test/van_replay_test.gd`. All 51 matched replay checks passed.
