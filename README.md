# Dustline · The return draw

### Mac test in three steps

1. Download **Dustline-1.4-benchmark-macOS.zip** from the test handoff. Double-click the ZIP in Finder and move **Dustline.app** to Applications.
2. Right-click **Dustline.app**, choose **Open**, then **Open** again if offered. This test build is signed locally, without an Apple developer certificate or notarization. If macOS blocks it, send the exact message.
3. On the title screen choose **Benchmark / 3 min**. Keep the game in front at the same window size. After all three runs choose **Copy report** and paste it back with the Mac model and display scaling.

Each preset runs the same busy minute at Low Tide Works. Loading and warm-up take extra time. **Show file** reveals `Dustline-benchmark.txt` in `~/Library/Application Support/Godot/app_userdata/Dustline/`. The test leaves your shift, settings and records alone. The app includes the four campaign stops. The full Regional Line remains a separate source trial pending the Mac check.

[Eight-stop source trial](review/inland/) · [Regional shifts and balance](review/inland/variety.md) · [Dispatch and depot sounds](review/inland/feel/)

A tower defense game about keeping water moving along Main 06. Leave a wreck in the road to stall the Haul Board convoy and earn more scrap. Pull it clear before a Picker hooks it or a heavy crushes it.

![Low Tide Works in play](review/roll/maps/coast/Wave.png)

[Readability and Mac test](review/refine/) · [Text guide](TEXT.md) · [Latest inspection](review/inspection/) · [Dispatch build and test results](review/feel/) · [Vehicle, crew and map comparisons](review/roll/) · [Grid archive](review/README.md) · [Four-stop release candidate](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/v1.3-rc1) · [Expansion plan](EXPANSION.md) · [Overtime field report](review/return/README.md)

## Play offline

Open `project.godot` in **Godot 4.7.2 Standard**, let the import finish and press **F5**. On macOS, extract the universal ZIP in Finder and open **Dustline.app**. This test build uses ad hoc signing and lacks Apple notarization. If Gatekeeper blocks launch, record the message and use the Godot project.

Choose **Begin at Deadwater**, place Stovepipe at the marked crossing and press **Space**. The convoy crosses twice. Keep water above zero for ten waves. Hover over a vehicle in the top bar to see how many are coming and what one will take. During a wave, rest the pointer on a vehicle to see its remaining health and the cost of letting it through. The glass beside the depot drops and its lamp flashes when a vehicle gets through.

**Diesel berth** unlocks after a water victory at Low Tide Works. Select the Works on the route and use the switch under its sign. Raiders take diesel there. The Spillway and Standpipe spend it to pump seawater. Your original water record, workshop and ending are safe. This return has its own best result in each difficulty. Older saves resume on water.

## Optional trials

**Settings → Dry Road Trial** adds **The Dry Road** to the title screen. It starts off. Pick five crews and keep water in the Pass depot for ten waves. **H** or **L** opens the trial counter book. Leaving ends the trial. Continue, both saved rosters and campaign records stay with your original shift. [Pictures and controls](review/dry/) · [18 measured runs](review/dry/Balance.md)

**[Four separate proving shifts](review/frontier/)** are playable from the imported source project. Keep the last unit in the tank through wave ten. The campaign build, its four stops, records and Continue are unchanged. The proving shifts have no save slots.

| Shift | Press F to | Run after import from the project root |
|---|---|---|
| [Ropewalk](review/frontier/canal/) · water | Take a loose load or hold the crossing | `godot -s test/frontier/canal/play.gd` |
| [Rag mill](review/frontier/mill/) · water | Change which drying rows are open | `godot -s test/frontier/mill/play.gd` |
| [Dry Dock 12](review/frontier/dock/) · diesel | Brake the ferry lift | `godot -s test/frontier/dock/play.gd` |
| [The thaw line](review/frontier/thaw/) · heating oil | Send steam to the opposite pond | `godot -s test/frontier/thaw/play.gd` |

Use **F8** or the **Fade HUD** button in the trial pause menu to fade the bars for this session. Before the first trade, **D** changes difficulty and **C** selects Duty, Dry shift or Overtime. **N** opens the shorter Back shift on Ropewalk and Rag mill. Use **6** for the local hire, **H** for the guide and **Space** to dispatch. In these separate shifts, **R** switches the Tow hook reel and **Delete** or **Backspace** sells the selected crew. On a Mac with the editor installed in Applications, substitute `/Applications/Godot.app/Contents/MacOS/Godot` for `godot`.


## Campaign

Play any stop on **Relief**, **Standard** or **Drought**. Under **Crews**, fill five slots on the first two stops or six on the last two. You always start with one Ratchet at the gate. At the Pass, six local crews compete for five slots. Sign out Cloudburst to cover both flight paths even if you sell the gate post. To bring a later crew back to an earlier stop, clear both stops.

| Stop | Crews introduced | Water goal | Local goal |
|---|---|---:|---|
| Deadwater Pass | Ratchet, Road comb, Stovepipe, Tow hook, Long sight, Cloudburst | 10 | Save 33 wrecks |
| Limekiln Cut | Pitch pot | 11 | No leaks in waves 9 and 10 |
| Salt Exchange | Bottle rack, Night watch | 11 | Allow at most one rebuild |
| Low Tide Works | Standpipe | 13 | Stop every Tender |

Win a regular run for one star, plus one per goal met. Stars unlock Workshop fittings. Each win opens a local challenge with separate records. Finish the Works in a regular run to see the ending.

## Overtime

Clear a stop, return to its route plate and choose **Overtime**. Keep your crew through the original ten waves. The Board then sends five more dispatches at a time, with an inspection every fifth wave. Completing an extra inspection releases one more depot repair at 240 scrap. The single-use portable fitting still works just once.

The Ledger records completed waves per stop and difficulty. Press **P** between waves to stand down or continue for a new record. Overtime and Challenge are separate contracts. Neither can add campaign stars.

## Shift relief

On the route, open the crew register and choose **Day** or **Night**. Each stop remembers two separate orders. Either can depart. Editing a roster leaves the crews on a saved run alone.

At six stars the **Crew van** trades all repair seals for one change of crew. Between waves from wave 6, pause and pick Crew van. Choose a key with no emplacement on site, assign a spare and confirm. Exchanging keys is free. Building the replacement costs its normal scrap. The same trade applies in Overtime.

## Controls

| Input | Action |
|---|---|
| Space or Enter · F · P | Start wave · Switch 1× / 2× · Pause or resume |
| Click a card or press its number (1–6) | Choose a crew, then click to build. Salt requires a numbered pad. |
| Select a tower, then U or I | Choose a branch. Use U for its capstone. |
| T · R · S | Cycle target priority · Toggle the Tow hook reel · Spend one unit on Standpipe surge |
| Click a wreck · V | Salvage by hand · V takes all loose scrap between waves when shown. Otherwise V toggles pickup after three clear seconds. Hand-only challenges disable V. |
| B then click the road | Use the Spillway once per wave to slow traffic and cut a tow. Blue grates widen the pool. |
| G then click a direction | Aim the Cut’s fan between waves. |
| C then click a wreck or bank | Once per wave, lift a loose load at Salt or dry a bank for 16 seconds at the Works. |
| J · Click scrap | Recover one unit from wave seven · Inspect the ledger |
| Wheel, pinch or + / − | Zoom between 100% and 300%. Click the percentage to switch between Fit and 165% Play. |
| K · Settings → Camera tilt | Cycle Standard 35°, Overhead 48° and Low 29°. Works during waves and pauses. The profile remembers your choice. |
| Middle drag, two-finger scroll or arrows | Pan. Click an edge alert to jump to trouble. Home or 0 fits the map. |
| Esc · Right-click or Control-click | Back or pause · Cancel selection |
| H · L · M | Quick help in play · Field guide · Mute |
| F8 · Settings → Fade HUD | Fade idle bars after 1.4 seconds. Move to the top or bottom edge or press any key to restore. Placement, alerts and losses keep the desk visible. |
| F11 or Control + Command + F · F3 | Toggle fullscreen · Show performance and resolution |

## Saves and upgrades

**Continue** restores the last build. Leaving mid-wave rolls back that wave’s purchases, leaks and reserve use. Settings, records and one checkpoint for the development build live in `user://return.json`. At first launch, the game imports a valid release profile from `user://profile.json`. The files then advance separately.

**Pass checkpoint adjustment.** If an older build put a crew on the new Glider landing strip, the game looks for open ground along the depot road. The crew keeps its upgrades and spending. If no safe placement exists, the game reports the conflict and preserves the original shift.

**Upgrading from v1.2.1 or earlier** keeps records, settings and compatible discoveries. Old checkpoints retire and drills reopen on the rebuilt roads. The development build leaves the old file intact.

## Five-minute Mac check

Mac launch, trackpad handling and frame times still need hardware verification. Try **Fn** with function keys if macOS intercepts them.

1. Launch cold, press **F3** and capture the renderer and resolution.
2. Try Low, Medium and High, fullscreen, and 90% and 115% UI scale. Check labels and click alignment.
3. Start Low Tide Works. Pinch towards the flyover, pan, try **K** in play and pause, press **0** and return to Play. Try the pump drill.
4. Compare 1× and 2×. Pause, change preset and resume. Record average and peak frame times and any audio dropouts.
5. Return to the title during a wave, quit and relaunch. Check settings and the pre-wave build with **Continue**.

Send the F3 capture with Mac model, chip, RAM, macOS, display scaling, preset, automatic setting and wave number.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to its executable. Add `INLAND=1` to include the four proving shifts and their grid checks. Add `FULL_MATRIX=1` for all 120 campaign replays and four challenges, and `FULL_SPEED=1` for 2× save comparisons. Use `FULL_OVERTIME=1` to play the first extended book on all four stops.

See the [release report](REVIEW.md) for captures and measurements, [Mac build instructions](tools/README.md), [Godot notices](GODOT-NOTICES.txt) and [font licenses](art/fonts/).
