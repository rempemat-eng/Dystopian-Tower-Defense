# The thaw line

The north railhead feeds the last heated rooms on Main 06. A cinder road doubles back between two cooling ponds to reach the oil rack on the east wall. Follow the three chevrons from the rail arch to the two storage tanks. Each Board vehicle that gets through takes heating oil and darkens windows in the boiler district. Hold the tanks for ten waves. Lose the last charge and the heating fails.

This is a standalone trial. It opens no campaign save. In the repository root, run `godot -s test/frontier/thaw/play.gd`. Press **D** for difficulty or **C** for the contract before buying. **Space** calls a wave, **H** opens the local guide and **P** pauses.

| First purchases at Fit | Ratchet and Condenser at Play |
| --- | --- |
| [![North railhead and oil rack](BoilerWatch.png)](BoilerWatch.png) | [![East bend at Play](Cinder.png)](Cinder.png) |
| **Wave 2 · Van venting the return** | **Wave 10 · Boiler melting the shelf** |
| [![Service van and VENT timer](Valve.png)](Valve.png) | [![Travelling boiler and THAW timer](Boiler.png)](Boiler.png) |

## Where the steam goes

Steam screens cabs from direct fire beside the heated pond. **F** moves the heat to the other pond. The valves need 4.6 seconds to settle in a wave. Before dispatch you can change your mind for free.

* **Open the north bend.** Send steam south with F. Select the east bend Ratchet and press Q to upgrade. Add a second line at the west hairpin to catch anyone who makes it through.
* **Work in the steam.** Leave the north return hot. Place a Condenser next to the Ratchet. It strips steam off one cab at a time. Stovepipe and Road comb can work in steam unaided.
* **Catch a purge.** Watch a Service van stop over the first grate. Disable it in 2.2 seconds or open the Spillway with W and click the grate. A missed window puts steam on both ponds for 6.4 seconds. The van still carries off two oil if it reaches the tanks.
* **Save a response for the last machine.** The Travelling boiler needs 3.2 seconds at the middle grate. Give it that time and both banks steam for nine seconds. The frozen shoulder south of the lower pond becomes a fast lane for Runners for the rest of the wave. The boiler takes 16 oil at the gate.

## Boiler crew

Key **6** hires a Condenser for 69 scrap. Each branch costs 57 to fit and 83 to complete. Pair it with a crew that can finish a cab.

| Branch | First fitting | Final fitting |
| --- | --- | --- |
| Q | Rain barrel brakes the cab and keeps it visible for 3.25 seconds. | Backwash stores three catches and spends them to stop the next valve job in reach. |
| E | Cold return brakes a jam and exposes cabs up to 4.4 metres behind it. | Drip tray pays 12 extra scrap for clicking a hooked load within reach. A winch pull or an unclaimed load earns the usual price. |

The three duty stars reward holding the yard, keeping at least ten oil and preventing three Service van purges. **Dry shift** locks the Spillway. **Overtime** brings a new boiler every fifth extra wave. Pause between waves and press O to stand down. Both contracts are unranked.

## Review controls

Press **T** to cycle the three fixed tilts and **G** to compare graphics presets. **X** switches between normal and double speed. The four images above come from Standard duty at 1920 × 1080. The VENT and THAW frames catch real countdowns before a player response.

## Evidence

[Measured shifts and purchase orders](Balance.md) cover three difficulty settings. [Logic views](../../logic/thaw/) show a working final convoy. The rule checks cover valve timing, legal ground, lane rejoining, salvage pricing, contract resets and campaign isolation. The fittings check covers clearances, axles, charge marks, windows, pump animation and reset on all three quality tiers.

```sh
godot --headless -s test/frontier/thaw/check.gd
godot --headless -s test/frontier/thaw/inspection.gd
godot --headless -s test/frontier/thaw/balance.gd
godot -s test/frontier/thaw/play.gd -- /tmp/boiler-watch --returns
```
