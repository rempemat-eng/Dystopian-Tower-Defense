# Campaign regression and convoy density

| Stops | Source | Verification |
|---|---|---|
| 01–08 | [48 orders](Earlier.jsonl.gz) · [Linux](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50149309872) | GOOD, WEAK and Challenge at both clocks. The 24 normal-speed receipts match every field in the [1.9.0 regression](../1.9.0/Earlier.md). |
| 09–12 | [48 orders](Upper.jsonl.gz) · [Linux](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148917307) | Campaign, including both alternatives and two single-crew controls, at both clocks. The records match [1.9.0](../1.9.0/Balance.md) on every previous field. The new records also state the first hire’s price. All four eight-wave contracts cleared. |
| 13–16 | [48 orders](Orders.jsonl.gz) · [Balance](Balance.md) · [174 single-crew orders](Solo.md) | Three distinct paid wins on each stop. The alternative openers include Gun nest, Pitch pot and Long sight. All three orders at each stop have a legal target within 4.5 seconds and for at least half of wave one. |

**A regression caught during testing.** The longer entry apron needed for Head of line was also holding back Chain tractors on The long siphon. It changed receipts from wave 16 and reduced the number of waves in band from 15 to 14. Only Tap street now uses the nine-metre scan. Replaying both clocks restored the previous wave outcomes and the 15 in-band waves. The records include each tenth-second pressure summary and purchase timing. Checking a finite set of builds cannot rule out all dominant orders.

## Snow gallery · Wave 27

The final-load test raised a question about 22 vehicles in a possible traffic jam. The [tenths of a second](Gallery.jsonl.gz) are a separate, full GOOD rerun from the first paid hire. There were 35 vehicles across the wave. At 30.9 s, 22 were on the road. Nine Buggies, five Bowsers, three Runners, two Ice runners, a Picker, a Clearing train and Cornice were moving. Fifteen were following a queue. They all advanced between 0.23 and 0.60 m in the preceding tenth.

| Active vehicles | Total time at or above | Longest stretch |
|---:|---:|---:|
| 18 | 29.3 s | 25.6 s |
| 20 | 15.0 s | 15.0 s |
| 22 | 6.4 s | 3.6 s |
| 23 | 1.7 s | 0.5 s |

The largest queue flag count was 17 across the road. At most one continuing vehicle advanced less than five centimetres in a single sample. The pressure came from moving platoons, with a brief overlap between the sky and ground escorts. The 70.4-second finale held 13 oil, with Cornice stopped 13.71 m before the gate. Crowd size matters for render load, but a count of visible vehicles does not establish a stall.

To repeat the census, run `godot --headless -s test/season/runs.gd -- gallery good 1 strict census`. Save the TRAFFIC lines without their prefix. Each record contains the tenth-second tick and an array of vehicles. Each vehicle gives its ID, type, road distance in metres, queue flag, requested speed, X and Z. Take the difference between successive distances for a given ID to measure actual travel. The clock and stage are simulated. Hardware frame timings come from the separate High comparison.
