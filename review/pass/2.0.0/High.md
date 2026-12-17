# High on the hosted Mac • all 16 stops

These are relative checks on virtual Macs. The physical M4 Max result is still due. Run both tests from Settings on the M4 to check the actual display rate and uncapped headroom.

## Original survey and live lead-in

Each row gives the worst frame across every tested job for that stop. The original time includes the first live presentation. The three right columns give the current lead-in, the timed run and the largest ratio within either series. Every repeated control and every spike remains below.

| Stop | Original worst ms | Original ratio | Lead-in worst ms | Timed worst ms | Highest ratio, either |
|---|---:|---:|---:|---:|---:|
| Deadwater Pass | 206.20 | 2.777× | 259.40 | 286.85 | 2.469× |
| Limekiln Cut | 305.25 | 3.087× | 107.08 | 94.40 | 1.628× |
| Salt Exchange | 144.42 | 2.108× | 225.40 | 244.47 | 2.279× |
| Low Tide Works | 298.06 | 2.280× | 207.72 | 344.83 | 2.679× |
| Ropewalk | 339.92 | 2.531× | 143.80 | 234.22 | 2.801× |
| Rag mill | 116.47 | 2.038× | 72.68 | 73.81 | 1.608× |
| Dry Dock 12 | 88.82 | 1.636× | 314.10 | 221.56 | 3.634× |
| The thaw line | 513.81 | 4.493× | 354.74 | 385.23 | 3.646× |
| The long siphon | 187.85 | 1.755× | 164.57 | 159.35 | 1.943× |
| First draw | 119.30 | 1.770× | 147.31 | 127.27 | 2.789× |
| Wind registry | 71.26 | 1.696× | 370.44 | 260.35 | 3.297× |
| Chain ferry | 267.75 | 2.458× | 195.44 | 159.62 | 2.507× |
| Filter beds | 238.26 | 3.271× | 92.18 | 215.84 | 3.067× |
| Snow gallery | 184.99 | 2.414× | 85.84 | 178.98 | 2.335× |
| Kilometre zero | 87.83 | 1.838× | 138.28 | 151.87 | 2.011× |
| Tap street | 187.95 | 1.891× | 216.93 | 167.74 | 2.611× |

### The thaw line • first live draw

The [fixed-step replay](../../../tools/highwatch/thaw_trace.gd) shows two Ratchet shots in the nominal 0.1 s after the 24.1 s hold. The original preparation skipped drawing similar shots at 23.3 and 23.5 s. Frame 2 was the first advancing frame in every measured window. Compare it with the same frame after rendering the approach. The slowest earlier draw is shown too. A draw callback can include driver or host stalls. These samples alone cannot identify shader compilation.

The 2.0 reference trace emitted 2,555 earlier Ratchet shots, starting about 9.5 s into wave 1. All share the same tracer draw path. The seek discards those earlier events while advancing the simulation. This creates a first presentation in wave 11 that a player reaching it normally will already have seen. No extra preload went into the game. Check the first volley of wave 1 on the physical Mac.

| Job | Wave | Original frame 2 ms | New frame 2 ms | Peak approach ms | New timed peak ms |
|---|---:|---:|---:|---:|---:|
| beds | 11 | 316.31 | 95.69 | 354.53 | 335.57 |
| gallery | 11 | 371.08 | 56.02 | 196.81 | 70.07 |
| zero | 11 | 441.93 | 158.85 | 349.48 | 262.57 |
| taps | 11 | 455.31 | 181.57 | 354.74 | 385.23 |

Each job runs original stops alongside its two later stops. Every later stop must fit the highest original draw call and primitive counts on that same host. Each ceiling is independent. Every window, including controls, fails if even one frame exceeds three times its own median. All checks use unrounded frame times. The last scan comes first. Earlier scans keep their outliers.

The reference order plays at 1× on High with the HUD, shadows and 4× MSAA. The window and world are 1920×1080. The centred camera uses 35° tilt and 165% zoom. The cap and VSync are off. One fresh game per stop advances the same purchases from midpoint to finale. Each sample begins 24.1 seconds into the wave and covers eight seconds of simulation. A long frame advances at most 150 ms of simulation but its full elapsed time counts. Loading and seeks sit outside the windows.

Stops 01–08 dispatch through the campaign desk. Stops 09–16 use the test dispatch into the live regional controller. The legacy greybox field identifies the dispatch path. The later stops use their current models, lights and traffic.

Recheck every interval offline with `python3 -B tools/highwatch/release.py --verify` from the project root. The raw [frame records](High.json.gz) store elapsed, update, before draw, draw and after draw in microseconds, then calls, primitives, live traffic count, newly seen types and node count.

## [7a195b001](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50159310349) • attempt 1

40 of 44 windows pass across 4,316 measured frames. 4 windows contain a spike over three times their median.
16/16 windows on stops 09–16 fit both original render ceilings.
The highest original count is 939 draw calls in The thaw line, wave 22 on taps.
The highest original count is 2,219,684 primitives in Deadwater Pass, wave 18 on taps.

| Host job | Original controls | Call ceiling | Primitive ceiling |
|---|---|---:|---:|
| [beds](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50159310349/job/154677606745) | The thaw line, Deadwater Pass, Ropewalk | 934 | 2,218,688 |
| [gallery](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50159310349/job/154677606712) | The thaw line, Deadwater Pass, Limekiln Cut, Rag mill | 934 | 2,218,266 |
| [zero](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50159310349/job/154677606633) | The thaw line, Deadwater Pass, Salt Exchange, Dry Dock 12 | 931 | 2,218,078 |
| [taps](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50159310349/job/154677606009) | The thaw line, Deadwater Pass, Low Tide Works | 939 | 2,219,684 |

beds, gallery, zero, taps • macOS 15.8.3 • Apple M1 (Virtual) • ANGLE (Apple, ANGLE Metal Renderer: Apple Paravirtual device, Version 15.8.3 (Build 24H241)) • Godot 4.7.2-stable (official) • opengl3

### Lead-in checks

The same 48 steps from 23.3 to 24.1 s now render as the order advances. The driver presents a frame per simulation tick, so these intervals are a separate check for first use. The 12 settling draws and the real-time test at 24.1 s are unchanged. Peaks during the approach are included here even if they sit outside the timed gate. The raw archive keeps every approach draw.
The slowest approach draw took 370.44 ms on Wind registry, wave 25, job zero, frame 23. 6 of 2,112 approach frames exceeded three times their approach median.

| Stop | Job | Wave | Lead frame | Total ms | Median ms | Ratio | Update ms | Draw ms | First seen |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| The thaw line | beds | 11 | 4 | 354.53 | 97.24 | 3.646× | 3.41 | 347.66 | – |
| The thaw line | gallery | 11 | 4 | 196.81 | 55.46 | 3.549× | 1.88 | 192.82 | – |
| The thaw line | zero | 11 | 4 | 349.48 | 104.92 | 3.331× | 3.40 | 342.77 | – |
| Dry Dock 12 | zero | 11 | 6 | 285.26 | 78.49 | 3.634× | 2.55 | 279.89 | – |
| Wind registry | zero | 25 | 23 | 370.44 | 112.36 | 3.297× | 8.19 | 354.90 | – |
| The thaw line | taps | 11 | 4 | 354.74 | 110.69 | 3.205× | 3.06 | 347.65 | – |

### Midpoint and finale

| Stop | Job | Wave | Frames | Calls | Primitives | Median ms | Worst ms | Worst / median | Gate |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 01 Deadwater Pass | beds | 9 | 116 | 500 | 1,527,992 | 68.34 | 127.43 | 1.865× | pass |
| 01 Deadwater Pass | beds | 18 | 79 | 720 | 2,218,688 | 92.75 | 183.70 | 1.981× | pass |
| 01 Deadwater Pass | gallery | 9 | 175 | 505 | 1,527,992 | 45.15 | 78.44 | 1.737× | pass |
| 01 Deadwater Pass | gallery | 18 | 127 | 711 | 2,218,266 | 61.84 | 124.21 | 2.009× | pass |
| 01 Deadwater Pass | taps | 9 | 115 | 501 | 1,450,294 | 64.11 | 158.30 | 2.469× | pass |
| 01 Deadwater Pass | taps | 18 | 77 | 748 | 2,219,684 | 101.19 | 199.30 | 1.970× | pass |
| 01 Deadwater Pass | zero | 9 | 114 | 500 | 1,527,992 | 69.74 | 160.16 | 2.297× | pass |
| 01 Deadwater Pass | zero | 18 | 57 | 710 | 2,218,078 | 163.95 | 286.85 | 1.750× | pass |
| 02 Limekiln Cut | gallery | 9 | 133 | 661 | 1,556,479 | 59.15 | 94.40 | 1.596× | pass |
| 02 Limekiln Cut | gallery | 18 | 111 | 778 | 2,179,513 | 71.10 | 92.07 | 1.295× | pass |
| 03 Salt Exchange | zero | 9 | 83 | 490 | 1,069,031 | 95.29 | 161.28 | 1.692× | pass |
| 03 Salt Exchange | zero | 18 | 69 | 696 | 1,998,832 | 119.03 | 244.47 | 2.054× | pass |
| 04 Low Tide Works | taps | 9 | 61 | 817 | 1,753,511 | 128.74 | 344.83 | 2.679× | pass |
| 04 Low Tide Works | taps | 18 | 78 | 758 | 1,811,592 | 102.37 | 168.97 | 1.651× | pass |
| 05 Ropewalk | beds | 11 | 98 | 603 | 1,177,802 | 78.08 | 167.39 | 2.144× | pass |
| 05 Ropewalk | beds | 22 | 88 | 568 | 980,444 | 83.63 | 234.22 | 2.801× | pass |
| 06 Rag mill | gallery | 11 | 170 | 523 | 1,057,117 | 46.18 | 58.87 | 1.275× | pass |
| 06 Rag mill | gallery | 22 | 133 | 718 | 1,399,749 | 60.33 | 73.81 | 1.223× | pass |
| 07 Dry Dock 12 | zero | 11 | 70 | 546 | 1,132,640 | 115.40 | 221.56 | 1.920× | pass |
| 07 Dry Dock 12 | zero | 22 | 74 | 654 | 1,537,416 | 109.64 | 198.44 | 1.810× | pass |
| 08 The thaw line | beds | 11 | 74 | 659 | 1,312,841 | 104.83 | 335.57 | 3.201× | spike |
| 08 The thaw line | beds | 22 | 65 | 934 | 2,082,679 | 123.84 | 247.79 | 2.001× | pass |
| 08 The thaw line | gallery | 11 | 140 | 658 | 1,312,877 | 56.11 | 70.07 | 1.249× | pass |
| 08 The thaw line | gallery | 22 | 105 | 934 | 2,082,335 | 73.91 | 129.78 | 1.756× | pass |
| 08 The thaw line | taps | 11 | 63 | 657 | 1,295,115 | 127.31 | 385.23 | 3.026× | spike |
| 08 The thaw line | taps | 22 | 80 | 939 | 2,082,297 | 93.19 | 288.51 | 3.096× | spike |
| 08 The thaw line | zero | 11 | 60 | 658 | 1,313,097 | 137.10 | 262.57 | 1.915× | pass |
| 08 The thaw line | zero | 22 | 63 | 931 | 2,082,519 | 130.07 | 217.64 | 1.673× | pass |
| 09 The long siphon | beds | 13 | 101 | 744 | 1,367,996 | 78.57 | 118.85 | 1.513× | pass |
| 09 The long siphon | beds | 25 | 94 | 785 | 1,627,725 | 82.02 | 159.35 | 1.943× | pass |
| 10 First draw | gallery | 13 | 134 | 623 | 1,049,688 | 59.12 | 127.27 | 2.153× | pass |
| 10 First draw | gallery | 25 | 116 | 725 | 1,294,978 | 68.06 | 110.66 | 1.626× | pass |
| 11 Wind registry | zero | 13 | 97 | 510 | 957,540 | 76.44 | 164.38 | 2.150× | pass |
| 11 Wind registry | zero | 25 | 64 | 703 | 1,495,696 | 129.18 | 260.35 | 2.015× | pass |
| 12 Chain ferry | taps | 13 | 108 | 630 | 969,776 | 72.14 | 128.57 | 1.782× | pass |
| 12 Chain ferry | taps | 26 | 107 | 719 | 1,151,752 | 74.06 | 159.62 | 2.155× | pass |
| 13 Filter beds | beds | 13 | 108 | 567 | 1,269,134 | 70.37 | 215.84 | 3.067× | spike |
| 13 Filter beds | beds | 26 | 87 | 842 | 1,748,478 | 88.18 | 146.40 | 1.660× | pass |
| 14 Snow gallery | gallery | 14 | 103 | 804 | 1,417,060 | 76.67 | 178.98 | 2.335× | pass |
| 14 Snow gallery | gallery | 27 | 107 | 902 | 2,006,509 | 73.19 | 93.57 | 1.278× | pass |
| 15 Kilometre zero | zero | 14 | 103 | 603 | 1,069,605 | 78.30 | 120.30 | 1.536× | pass |
| 15 Kilometre zero | zero | 28 | 84 | 773 | 1,355,430 | 93.92 | 151.87 | 1.617× | pass |
| 16 Tap street | taps | 15 | 135 | 568 | 784,208 | 57.25 | 94.27 | 1.647× | pass |
| 16 Tap street | taps | 30 | 90 | 806 | 1,286,154 | 81.18 | 167.74 | 2.066× | pass |

### Every interval above three times the median

Frame numbers start at one in each window. Update is part of the interval before draw. Draw measures elapsed time between engine callbacks and can include waiting. The first appearance of a type in the window does not establish a cause.

| Stop | Job | Wave | Frame | Total ms | Ratio | Update ms | Before draw ms | Draw ms | After draw ms | Traffic | First seen |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| The thaw line | beds | 11 | 62 | 335.57 | 3.201× | 4.23 | 9.40 | 325.90 | 0.28 | 10 | – |
| The thaw line | taps | 11 | 50 | 385.23 | 3.026× | 4.92 | 12.51 | 372.34 | 0.38 | 10 | – |
| The thaw line | taps | 22 | 69 | 288.51 | 3.096× | 7.11 | 20.09 | 268.15 | 0.26 | 15 | boiler |
| Filter beds | beds | 13 | 61 | 215.84 | 3.067× | 5.32 | 9.22 | 206.31 | 0.31 | 3 | – |

## [ca99c7925](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157939164) • attempt 1

39 of 44 windows pass across 4,261 measured frames. 5 windows contain a spike over three times their median.
16/16 windows on stops 09–16 fit both original render ceilings.
The highest original count is 939 draw calls in The thaw line, wave 22 on gallery.
The highest original count is 2,219,160 primitives in Deadwater Pass, wave 18 on beds.

| Host job | Original controls | Call ceiling | Primitive ceiling |
|---|---|---:|---:|
| [beds](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157939164/job/154672765738) | The thaw line, Deadwater Pass, Ropewalk | 923 | 2,219,160 |
| [gallery](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157939164/job/154672765800) | The thaw line, Deadwater Pass, Limekiln Cut, Rag mill | 939 | 2,218,904 |
| [zero](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157939164/job/154672764965) | The thaw line, Deadwater Pass, Salt Exchange, Dry Dock 12 | 934 | 2,218,438 |
| [taps](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50157939164/job/154672765652) | The thaw line, Deadwater Pass, Low Tide Works | 934 | 2,218,146 |

beds, gallery, zero, taps • macOS 15.8.3 • Apple M1 (Virtual) • ANGLE (Apple, ANGLE Metal Renderer: Apple Paravirtual device, Version 15.8.3 (Build 24H241)) • Godot 4.7.2-stable (official) • opengl3

The opening survey simulated the 48 approach ticks without drawing them, then presented the last state 12 times. Its intervals remain below, including first presentation effects.

### Midpoint and finale

| Stop | Job | Wave | Frames | Calls | Primitives | Median ms | Worst ms | Worst / median | Gate |
|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 01 Deadwater Pass | beds | 9 | 117 | 503 | 1,450,606 | 65.51 | 165.79 | 2.531× | pass |
| 01 Deadwater Pass | beds | 18 | 92 | 733 | 2,219,160 | 82.75 | 168.39 | 2.035× | pass |
| 01 Deadwater Pass | gallery | 9 | 106 | 509 | 1,450,224 | 71.14 | 197.52 | 2.777× | pass |
| 01 Deadwater Pass | gallery | 18 | 76 | 729 | 2,218,904 | 103.14 | 206.20 | 1.999× | pass |
| 01 Deadwater Pass | taps | 9 | 98 | 505 | 1,528,010 | 76.80 | 133.81 | 1.742× | pass |
| 01 Deadwater Pass | taps | 18 | 79 | 712 | 2,218,146 | 98.35 | 184.45 | 1.875× | pass |
| 01 Deadwater Pass | zero | 9 | 92 | 502 | 1,527,992 | 80.44 | 196.17 | 2.439× | pass |
| 01 Deadwater Pass | zero | 18 | 98 | 710 | 2,218,438 | 74.88 | 177.77 | 2.374× | pass |
| 02 Limekiln Cut | gallery | 9 | 79 | 653 | 1,556,479 | 98.88 | 305.25 | 3.087× | spike |
| 02 Limekiln Cut | gallery | 18 | 83 | 782 | 2,180,249 | 90.22 | 203.25 | 2.253× | pass |
| 03 Salt Exchange | zero | 9 | 153 | 486 | 1,069,223 | 49.20 | 88.67 | 1.802× | pass |
| 03 Salt Exchange | zero | 18 | 113 | 693 | 2,010,682 | 68.50 | 144.42 | 2.108× | pass |
| 04 Low Tide Works | taps | 9 | 59 | 800 | 1,751,609 | 144.53 | 246.65 | 1.707× | pass |
| 04 Low Tide Works | taps | 18 | 63 | 757 | 1,812,382 | 130.72 | 298.06 | 2.280× | pass |
| 05 Ropewalk | beds | 11 | 61 | 603 | 1,177,712 | 141.64 | 339.92 | 2.400× | pass |
| 05 Ropewalk | beds | 22 | 63 | 563 | 980,444 | 130.34 | 329.90 | 2.531× | pass |
| 06 Rag mill | gallery | 11 | 142 | 524 | 1,057,117 | 54.10 | 110.27 | 2.038× | pass |
| 06 Rag mill | gallery | 22 | 121 | 718 | 1,399,749 | 64.51 | 116.47 | 1.806× | pass |
| 07 Dry Dock 12 | zero | 11 | 171 | 547 | 1,132,454 | 45.77 | 74.87 | 1.636× | pass |
| 07 Dry Dock 12 | zero | 22 | 136 | 654 | 1,537,416 | 57.88 | 88.82 | 1.535× | pass |
| 08 The thaw line | beds | 11 | 76 | 661 | 1,312,877 | 106.83 | 316.31 | 2.961× | pass |
| 08 The thaw line | beds | 22 | 60 | 923 | 2,081,775 | 139.09 | 295.31 | 2.123× | pass |
| 08 The thaw line | gallery | 11 | 61 | 658 | 1,312,691 | 133.53 | 371.08 | 2.779× | pass |
| 08 The thaw line | gallery | 22 | 61 | 939 | 2,082,297 | 162.50 | 513.81 | 3.162× | spike |
| 08 The thaw line | taps | 11 | 60 | 655 | 1,296,787 | 140.15 | 455.31 | 3.249× | spike |
| 08 The thaw line | taps | 22 | 59 | 934 | 2,082,679 | 144.51 | 314.58 | 2.177× | pass |
| 08 The thaw line | zero | 11 | 80 | 665 | 1,295,119 | 98.36 | 441.93 | 4.493× | spike |
| 08 The thaw line | zero | 22 | 93 | 934 | 2,082,167 | 85.05 | 187.04 | 2.199× | pass |
| 09 The long siphon | beds | 13 | 74 | 732 | 1,367,678 | 107.31 | 144.97 | 1.351× | pass |
| 09 The long siphon | beds | 25 | 73 | 783 | 1,627,991 | 107.06 | 187.85 | 1.755× | pass |
| 10 First draw | gallery | 13 | 137 | 626 | 1,049,688 | 57.96 | 81.15 | 1.400× | pass |
| 10 First draw | gallery | 25 | 115 | 728 | 1,294,802 | 67.38 | 119.30 | 1.770× | pass |
| 11 Wind registry | zero | 13 | 187 | 520 | 957,780 | 42.02 | 71.26 | 1.696× | pass |
| 11 Wind registry | zero | 25 | 148 | 713 | 1,496,076 | 53.92 | 61.83 | 1.147× | pass |
| 12 Chain ferry | taps | 13 | 81 | 630 | 969,758 | 97.25 | 239.03 | 2.458× | pass |
| 12 Chain ferry | taps | 26 | 65 | 725 | 1,151,752 | 122.75 | 267.75 | 2.181× | pass |
| 13 Filter beds | beds | 13 | 107 | 566 | 1,269,134 | 72.83 | 238.26 | 3.271× | spike |
| 13 Filter beds | beds | 26 | 84 | 845 | 1,748,440 | 97.92 | 142.07 | 1.451× | pass |
| 14 Snow gallery | gallery | 14 | 100 | 807 | 1,417,060 | 76.63 | 184.99 | 2.414× | pass |
| 14 Snow gallery | gallery | 27 | 86 | 899 | 2,006,711 | 91.80 | 124.23 | 1.353× | pass |
| 15 Kilometre zero | zero | 14 | 164 | 601 | 1,069,557 | 47.79 | 87.83 | 1.838× | pass |
| 15 Kilometre zero | zero | 28 | 138 | 767 | 1,356,042 | 57.87 | 69.50 | 1.201× | pass |
| 16 Tap street | taps | 15 | 77 | 568 | 784,266 | 99.39 | 187.95 | 1.891× | pass |
| 16 Tap street | taps | 30 | 73 | 802 | 1,284,770 | 104.52 | 155.35 | 1.486× | pass |

### Every interval above three times the median

Frame numbers start at one in each window. Update is part of the interval before draw. Draw measures elapsed time between engine callbacks and can include waiting. The first appearance of a type in the window does not establish a cause.

| Stop | Job | Wave | Frame | Total ms | Ratio | Update ms | Before draw ms | Draw ms | After draw ms | Traffic | First seen |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Limekiln Cut | gallery | 9 | 48 | 305.25 | 3.087× | 8.30 | 15.22 | 289.55 | 0.48 | 13 | – |
| The thaw line | gallery | 22 | 50 | 513.81 | 3.162× | 10.55 | 16.83 | 496.75 | 0.23 | 14 | – |
| The thaw line | taps | 11 | 2 | 455.31 | 3.249× | 4.86 | 8.40 | 445.73 | 1.18 | 9 | – |
| The thaw line | taps | 11 | 28 | 429.22 | 3.063× | 6.31 | 9.99 | 416.42 | 2.81 | 9 | – |
| The thaw line | zero | 11 | 2 | 441.93 | 4.493× | 7.33 | 11.49 | 430.19 | 0.25 | 9 | – |
| Filter beds | beds | 13 | 81 | 238.26 | 3.271× | 9.02 | 15.24 | 222.66 | 0.37 | 5 | – |
