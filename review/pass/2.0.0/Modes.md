# Optional modes · all sixteen stops

[Live orders on Linux](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157427152) · [Run records](Modes.json) · [Ultra Challenge](Ultra.md)

One complete Challenge clear at each stop and 16 consecutive waves from a new Infinite start. None of these trials simulated a victory or paid for a leak. The Infinite column gives reserve at waves 5, 10, 15 and 16. All 48 automatic stamp payments arrived immediately. Every record improved again on wave 16 without a fourth payment or any change to campaign stars.

| Stop | Challenge | Waves | 1× min | Reserve | Infinite reserve | Infinite 1× min |
|---|---|---:|---:|---:|---|---:|
| 01 · Deadwater Pass | Hand salvage | 7 | 8.51 | 20 | 20 · 20 · 20 · 20 | 18.00 |
| 02 · Limekiln Cut | Fixed bearing | 7 | 8.32 | 16 | 19 · 16 · 16 · 16 | 17.51 |
| 03 · Salt Exchange | Closed ground | 7 | 8.89 | 11 | 18 · 15 · 13 · 13 | 20.47 |
| 04 · Low Tide Works | Flood watch | 7 | 8.76 | 11 | 20 · 12 · 10 · 10 | 18.42 |
| 05 · Ropewalk | Over the lock | 8 | 8.42 | 14 | 18 · 17 · 17 · 17 | 18.41 |
| 06 · Rag mill | Night repairs | 8 | 8.53 | 14 | 20 · 20 · 18 · 18 | 18.23 |
| 07 · Dry Dock 12 | Double sling | 8 | 8.72 | 13 | 20 · 20 · 14 · 14 | 19.28 |
| 08 · The thaw line | Dry return | 8 | 9.71 | 14 | 20 · 20 · 20 · 20 | 19.10 |
| 09 · The long siphon | Dry header | 8 | 8.71 | 15 | 17 · 17 · 17 · 17 | 17.29 |
| 10 · First draw | Cold chain | 8 | 9.02 | 14 | 20 · 20 · 20 · 20 | 17.81 |
| 11 · Wind registry | Headwind | 8 | 8.38 | 14 | 20 · 19 · 19 · 19 | 17.11 |
| 12 · Chain ferry | Same tide | 8 | 8.44 | 15 | 20 · 20 · 20 · 20 | 16.64 |
| 13 · Filter beds | Waste gate | 8 | 8.82 | 16 | 18 · 18 · 18 · 18 | 16.99 |
| 14 · Snow gallery | Lower works | 8 | 8.87 | 14 | 20 · 20 · 20 · 20 | 17.03 |
| 15 · Kilometre zero | Lamp failure | 8 | 8.28 | 17 | 20 · 20 · 20 · 18 | 16.46 |
| 16 · Tap street | Shift change | 8 | 8.78 | 14 | 20 · 20 · 20 · 20 | 15.20 |

[Infinite controller checks](../../../test/frontier/line/infinite_test.gd) exercise both Victory handoffs and direct launches, including generated waves after the book runs out. That separate test advances one live tick per wave and clears the rest to check the ledger, retry and loss rules. The table above uses full traffic at 60 simulation steps per second. The live Infinite runs deliberately stop after proving the cap. Long-run balance past that point remains unmeasured.
