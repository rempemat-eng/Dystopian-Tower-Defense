# Main 06 · Dispatch and depot signals

A descending pair sends the convoy in. The same notes rise when the road clears. Watch the three punched marks seat on the dispatch strip. The return slip separates the scrap earned along the road from the clear bonus.

When a raider gets through, the lamp at the store flashes twice. The brass float pauses at the previous level, falls and catches once. A receipt by the glass shows how much was taken and how much remains. Close arrivals share a receipt. Using the Spillway moves the float without sounding a raid alarm. A last loss empties the glass and leaves the lamp on under the result.

| Gated stop | Dispatch | First loss | Paid receipt |
|---|---|---|---|
| Ropewalk | [Towpath toll](canal-Bell.png) | [Water](canal-Loss.png) | [Road clear](canal-Clear.png) |
| Rag mill | [Dry stock](mill-Bell.png) | [Water](mill-Loss.png) | [Road clear](mill-Clear.png) |
| Dry Dock 12 | [Amber glass](dock-Bell.png) | [Diesel](dock-Loss.png) | [Road clear](dock-Clear.png) |
| The thaw line | [Cinder run](thaw-Bell.png) | [Heating oil](thaw-Loss.png) | [Road clear](thaw-Clear.png) |

The PNGs are native 1920 × 1080 frames. Each follows Standard wave one with only the opening post so a raider reaches the store. The three views use Fit, 245% at the glass, then Play. All arrivals and debits come from the simulation.

## Listen

[Regional calls · 12.6 s, stereo WAV](Signals.wav) was recorded through Godot’s master bus with music muted and effects at 85%. Each group plays departure, loss and clearance. The shared alarm stays audible over the different machinery.

| Start | Store | Listen for |
|---|---|---|
| 0.0 s | Water | Double latch and hollow pipe. A valve slams and air draws back through the line. |
| 4.2 s | Diesel | Capstan teeth and a bronze bell. The pump misses a stroke and winds down. |
| 8.4 s | Heating oil | Steam chime. A trap vents twice as pressure falls. |

## Repeat the check

Run the following from the source project. Only the capture command needs a display. Add a stop ID after the output directory to photograph a single site.

```sh
godot --headless -s test/frontier/feel/shift_test.gd
godot --headless -s test/frontier/feel/record.gd -- /tmp/Signals.wav
godot --resolution 1920x1080 --windowed -s test/frontier/feel/proof.gd -- /tmp/depot-stills
```

The 1,014 checks cover real dispatches, debit grouping, empty arrivals, pause, double speed, spending, restart, depletion, mute and sample peaks. A projection check caught the oil receipt crossing the return bend at Fit. It now sits to the tank side. The check covers each depot at the three tilts and 23 zoom settings from 100% through 300%. It does not sample every possible free pan or test a Mac speaker mix.
