# Dustline · Regional Line

### Mac test in three steps

1. Download [**Dustline-1.10.0-macOS.zip**](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.10.0/Dustline-1.10.0-macOS.zip), double-click it in Finder and move **Dustline.app** to Applications.
2. Right-click **Dustline.app**, choose **Open**, then **Open** again if offered. The app is signed locally, without an Apple developer certificate or notarization. If macOS blocks it and you trust this download, choose **Done**. Open **System Settings → Privacy & Security**, scroll to **Security** and choose **Open Anyway** for Dustline. Confirm when prompted.
3. From the title, choose **Settings → Benchmark → Uncapped**. Keep Dustline in front at the same window size. At the end choose **Copy report**. Please include the Mac model and display scaling. For a comparison with the original run, choose **60 FPS** in the same row.

Each run samples 7.5 seconds of wave ten at Play on the eight original stops, first on Low, then Medium, then High. Allow about three minutes plus loading. Uncapped requests VSync off and removes the game’s frame cap for this test only. Check that the report header shows both off. The final table gives the time of the worst frame and how much time Dustline spent updating the game.

**Show file** reveals `Dustline-benchmark-uncapped.txt` or `Dustline-benchmark.txt` in `~/Library/Application Support/Godot/app_userdata/Dustline/`. The tests leave campaign saves alone.

## The public draw

[1.10.0 review pack](review/pass/1.10.0/) · [Four shifts at Play](review/pass/1.10.0/Films.md) · [Regional Line](review/pass/1.10.0/Ledger/) · [The return line in 1.9.0](review/pass/1.9.0/)

After Chain ferry, follow the last four stops to the town taps. Defend both sides of the settling tanks, cover the switchbacks with the Bore gun, anticipate a moving quarry lamp and hold two streets against the Board's last convoy.

Old eight-stop and twelve-stop saves stay in place. The new campaign writes `main-06-v8.cfg` on its first save. A Chain ferry clear opens Filter beds. The first Tap street clear leads into the ending and credits. Continue from Victory to take that defence into Infinite.

## Post stage tags

The tab to the right of the department shield shows your current fitting. Fit II and III, then commit to the left path with Q or the right path with E. The brass edge marks L3 or R3. Stripes beneath the glyph count permanent Training ranks. **Settings → Post stage tags** lets you show tags always, on hover or never.

[1.8.0 content kit](review/pass/1.8.0/) · [The return line](review/next/FullGame.md) · [1.7.3 crew fixes](review/pass/1.7.3/) · [1.7.2 campaign review](review/pass/1.7.2/) · [Crew checks and findings](review/pass/1.7.2/Crews-audit.md) · [Watch 19 paired firing trials](review/pass/1.7.2/Reels.md) · [1.7.1 revision 2](review/pass/1.7.1/) · [All solo controls](review/pass/1.7.1/Spam.md) · [Upgrade sheets](review/pass/1.7.1/upgrades/) · [Legal replay search](review/pass/1.7.1/Search.md) · [Tonal comparisons](review/pass/1.7.1/Colour.md) · [1.7.0 plays, spending and decisions](review/pass/1.7.0/) · [1.6.2 times, pressure and build alternatives](review/pass/1.6.2/) · [1.6.1 results and new recordings](review/pass/1.6.1/) · [Campaign timings, stars and Victory](review/pass/1.6.0/) · [Mechanics for review](review/next/Mechanics.md)

[Earlier three-spell comparison](review/pass/1.5.0/Spells.mp4) · [1.5.0 balance and Auger comparison](review/pass/1.5.0/Difficulty.md) · [Map proposals](review/next/Maps.md)

[1.4.9 full-height Mac captures](review/pass/1.4.9/) · [1.4.8 menus and Mac build](review/pass/1.4.8/) · [All 48 difficulty runs](review/pass/1.4.8/Difficulty.md) · [1.4.7 changes and measurements](review/pass/1.4.7/) · [New sound comparison](review/pass/1.4.7/Play.mp4) · [1.4.6 playtest](review/pass/Playtest.md) · [Busy wave with sound](review/pass/Play.mp4) · [1.4.5 field review](review/pass/) · [Eight native frames](review/pass/maps/) · [1.4.3 render measurements](review/pass/Render.md)

[Earlier crew cycles and Play clips](review/anim/) · [All vehicles and crews](review/roster/) · [Campaign guide and review](review/progression/) · [Regional vehicles](review/inland/kit.md) · [Dispatch and depot sounds](review/inland/feel/)

Defend the Union’s water main, clinic, diesel berth and northern boiler house against the Haul Board. A wreck can break up a queue, but leave it too long and a recovery truck can hook it. Hold at least one unit of the depot’s reserve through the last wave to open the next stop.

![Regional Line](review/pass/1.10.0/Ledger/Taps.png)

[Readability and Mac test](review/refine/) · [Text guide](TEXT.md) · [Latest inspection](review/inspection/) · [Dispatch build and test results](review/feel/) · [Vehicle, crew and map comparisons](review/roll/) · [Grid archive](review/README.md) · [Four-stop release candidate](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/v1.3-rc1) · [Expansion plan](EXPANSION.md) · [Overtime field report](review/return/README.md)

## Play offline

Open `project.godot` in **Godot 4.7.2 Standard**, let the import finish and press **F5**. On macOS, extract the universal ZIP in Finder and open **Dustline.app**. This test build uses ad hoc signing and lacks Apple notarization. The Mac instructions above explain how to open a verified download.

Choose **Begin at Deadwater** for a short playable introduction. Skip at any time. **Training** on the title screen lets you practise the opening or spend training stamps. **Campaign** opens the Regional Line. **Continue** starts a new Campaign watch on the last stop. A saved classic shift stays accessible separately. **Quick play** opens the original four-stop route with its own records and workshop.

## Navigating menus

**Tab** moves in reading order, **Shift + Tab** moves back and **Enter** or **Space** activates a focused button. Press **Esc** to go back. On a volume slider, use **←** or **→**. In the campaign guide use **Page Up** and **Page Down** to switch indexes, or type the first letter of a name.

In play, aim a spell with **B**, **A** or **Z**, click the road to commit or use **Esc** to cancel. To leave a paused attempt, select **Leave for Campaign** and confirm. **Esc** returns to Pause and preserves the wave backup. After a win, **Next stop** names the next destination. Choose **Campaign** to review the line instead.

## Optional spells

The same road rules apply at all sixteen stops. Save scrap for an emergency or put it into a permanent post. Each spell has its own cooldown in combat time. All three reset between waves. The prices below are before upgrades or workshop changes.

| Stop | Spell | Key | Scrap | Cooldown | Use |
|---|---|---|---:|---:|---|
| 1 | Spillway | B | 60 | 28 s | Flood any stretch for 6 s. Break a tow, slow traffic or press B during a ram countdown to interrupt it directly. |
| 3 | Blasting charge | A | 80 | 32 s | Aim just ahead of a ground convoy. The charge hits after 1.2 s. |
| 5 | Roadblock | Z | 70 | 30 s | Hold one lane for up to 5 s. Heavy trucks break the chassis sooner. |

Choose **Training → Spells**. Each fitting costs one training stamp and can be refunded separately. Hover over the spell in play to see installed fittings. Earlier stops keep their original teaching order. Return with later spells after unlocking them.

## The sixteen-stop campaign

There are 22 active crews. Stop block and Shift bell are on the bench. Opening an old book returns their stamps once. Road comb’s Q branch cancels a Pinch cab sprint and Night watch helps guns hit a Covered dray or felt-covered cab harder. Standpipe can slow two more light vehicles in the spray behind its target.

Each post has five purchases per shift. The first two improve the shared kit. The next three follow one branch. Selling returns 65% of what the post cost, rounded down. The replacement starts at Issue. Permanent Training uses stamps at the desk and follows the crew to other stops.

Choose a post to see where it fits. Build on clear ground, including the quay at Dry Dock and the banks of Salt Exchange. A refusal tells you what blocks the site. Collect a loose wreck before it is crushed or stolen, or let the Union bank surviving wrecks at wave clear. Tow hook holds the most valuable cab in range. A Covered dray needs a close post or the Night watch beam.

The fan, transfer table, drying blinds and steam ponds cycle on their own. You still control the Salt crane, coast pump and lift brake. Reserve lost on the Regional Line stays lost for the watch.

Each stop sets the pace. Look for the five hardness bars by its name. Your depot starts with **20 water, medicine, diesel or heating oil**. Each arrival takes the amount shown on its card, up to the wave allowance. The first two Campaign stops expose four units per wave. Later stops expose six. The ram and Standpipe share that allowance. At zero the watch ends.

1. Choose a stop with the arrow keys or click its plate. **Page Up** and **Page Down** switch route pages. **P** selects Campaign. **Enter** starts a watch. Stops 1–4 last 18 waves, 5–8 last 22, 9–11 last 25, and 12–16 last 26, 26, 27, 28 and 30. Look for a reinforced cab with a double chevron halfway through. A clear earns one star. Keep 12 units for two or 18 for three. Each new Campaign star pays two training stamps.
2. **R** opens the crew order. Start with Ratchet, Stovepipe and Tow hook. Limekiln Cut adds Road comb alongside the other quarry crews. Previously issued Road combs stay available. Return with five at the Pass, take five to the Cut and six everywhere else. Swap any issued crew into an earlier stop. **A** opens the field guide with filed crew and vehicle cards. **Esc** dismisses a new set of cards and files them together.
3. Hold a stop to unlock **C · Challenge** and **I · Infinite** there. Beat the seven- or eight-wave Challenge for a fourth star and two bonus stamps. Start Infinite from the map, or select **Keep going** after a win to carry your crew, refits, scrap and stock into Infinite wave one. Your first clear of Infinite waves 5, 10 and 15 pays one stamp each per stop. Your best wave and earned stamps stay banked after a loss. Repeating the same milestone pays nothing.
4. **T** opens Training. Buy three ranks in order for one stamp each. At rank three, spend three stamps on one of two named capstones. Swap between them for free. Both **Q** and **E** refits use scrap during a shift and keep the crew’s training. **Refund all** returns every stamp spent on crews and spells. Older route books automatically refund retired crew skills and keep spell fittings, stars and records.

See the [dispatch schedule](review/progression/) and [two new crews and the return line](review/pass/1.9.0/Ledger/). Gun nest unlocks at Limekiln Cut and Blade crew at Ropewalk. All regular orders are tested without training. The Regional Line saves results, lessons, discoveries, orders and training between shifts in `user://main-06-v7.cfg`. **Retry from this wave** (Y while paused in a wave or after a loss) restores the moment before dispatch. Adjust the build before trying again. Leaving a regional shift or closing the app ends the attempt and discards that wave backup. The first visit imports completed classic and earlier survey stops by name. The original classic save stays available.

**Classic diesel berth** unlocks after a water victory at Low Tide Works. Select the Works on the route and use the switch under its sign. Raiders take diesel there. Standpipe surges use diesel to pump seawater. The Spillway costs scrap. Your original water record, workshop and ending are safe. This return keeps its own best result. Older saves resume on water.

### Deadwater challenge idea for Matt

**Hand salvage** still asks you to collect 12 wrecks by hand. One alternative for review is **Two trades**. Keep the gate Ratchet and choose just one other crew type for all seven waves. Build as many posts of either type as you can afford, with refits and automatic salvage available as usual. Stovepipe covers the junction twice, while Tow hook can hold a heavy there for the Ratchets. The choice would come before the first convoy and shape the whole defence. This option is a proposal only.

## Standalone developer checks


Stops 5–8 also have standalone inspection runners. These scripts still expose the old difficulty controls for regression testing. Use the title screen for the linked campaign and the commands below for the original standalone versions.

| Shift | Press F to | Run after import from the project root |
|---|---|---|
| [Ropewalk](review/frontier/canal/) · water | Take a loose load or hold the crossing | `godot -s test/frontier/canal/play.gd` |
| [Rag mill](review/frontier/mill/) · water | Change which drying rows are open | `godot -s test/frontier/mill/play.gd` |
| [Dry Dock 12](review/frontier/dock/) · diesel | Brake the ferry lift | `godot -s test/frontier/dock/play.gd` |
| [The thaw line](review/frontier/thaw/) · heating oil | Send steam to the opposite pond | `godot -s test/frontier/thaw/play.gd` |

Use **F8** or the **Fade HUD** button in the trial pause menu to fade the bars for this session. Before the first trade, **D** changes difficulty and **C** selects Duty, Dry shift or Overtime. **N** opens the shorter Back shift on Ropewalk and Rag mill. Use **6** for the local hire, **H** for the guide and **Space** to dispatch. In these separate shifts, **R** switches the Tow hook reel and **Delete** or **Backspace** sells the selected crew. On a Mac with the editor installed in Applications, substitute `/Applications/Godot.app/Contents/MacOS/Godot` for `godot`.


## Classic Route

Open **Quick play** from the title or Regional Line. Each stop sets the pace. Under **Crews**, fill five slots on the first two stops or six on the last two. You always start with one Ratchet at the gate. At the Pass, six local crews compete for five slots. Sign out Cloudburst to cover both flight paths even if you sell the gate post. To bring a later crew back to an earlier stop, clear both stops.

| Stop | Crews introduced | Water goal | Local goal |
|---|---|---:|---|
| Deadwater Pass | Ratchet, Road comb, Stovepipe, Tow hook, Long sight, Cloudburst | 10 | Save 33 wrecks |
| Limekiln Cut | Pitch pot | 11 | No leaks in waves 9 and 10 |
| Salt Exchange | Bottle rack, Night watch | 11 | Allow at most one rebuild |
| Low Tide Works | Standpipe | 13 | Stop every Tender |

Win a regular run for one star, plus one per goal met. Stars unlock Workshop fittings. Each win opens a local challenge with separate records. Finish the Works in a regular run to see the ending.

### Classic Overtime

Clear a stop, return to its route plate and choose **Overtime**. Keep your crew through the original ten waves. The Board then sends five more dispatches at a time, with an inspection every fifth wave. Completing an extra inspection releases one more depot repair at 240 scrap. The single-use portable fitting still works just once.

The Ledger retains old records and records new completed waves per stop. Press **P** between waves to stand down or continue for a new record. Overtime and Challenge are separate contracts. Neither can add campaign stars.

### Classic shift relief

On the route, open the crew register and choose **Day** or **Night**. Each stop remembers two separate orders. Either can depart. Editing a roster leaves the crews on a saved run alone.

At six stars the **Crew van** trades all repair seals for one change of crew. Between waves from wave 6, pause and pick Crew van. Choose a key with no emplacement on site, assign a spare and confirm. Exchanging keys is free. Building the replacement costs its normal scrap. The same trade applies in Overtime.

## Controls on stops 1–4

| Input | Action |
|---|---|
| Space or Enter · F · P | Start wave · Switch 1× / 2× · Pause or resume |
| Click a card or press its number (1–6) | Choose a crew, then click to build. Salt requires a numbered pad. |
| Select a post, then U twice | Buy II and III. Choose Q or E to lock a branch for this post. U buys its next two fittings. |
| T · R · S | Cycle target priority · Toggle the Tow hook reel · Spend one unit on Standpipe surge |
| Click a wreck · V | Salvage by hand · V takes all loose scrap between waves when shown. Otherwise V toggles pickup after three clear seconds. Hand-only challenges disable V. |
| B · A · Z | Aim Spillway, Blasting charge or Roadblock when unlocked. Click a road to pay in scrap. |
| G then click a direction | Aim the Cut’s fan between waves. |
| C then click a wreck or bank | Once per wave, lift a loose load at Salt or dry a bank for 16 seconds at the Works. |
| J · Click scrap | Recover one unit from wave 5 · Inspect the ledger |
| Gold upgrade ticket | With at least 250 scrap, click to compare an affordable refit. The card shows its next price and exact sale value. |
| Wheel, pinch or + / − | Start at Fit on a fresh profile. Zoom between 100% and 300%. The last zoom is remembered. Click the percentage to switch between Fit and 165% Play. |
| K · Settings → Camera tilt | Cycle Standard 35°, Overhead 48° and Low 29°. Works during waves and pauses. The profile remembers your choice. |
| Middle drag, two-finger scroll or arrows | Pan. Click an edge alert to jump to trouble. Home or 0 fits the map. |
| Esc · Right-click or Control-click | Back or pause · Cancel selection |
| H · L · M | Quick help in play · Field guide · Mute |
| F8 · Settings → Hide game bars | Fade idle bars after 1.4 seconds. Move to the top or bottom edge or press any key to restore. Placement, alerts and losses keep the desk visible. |
| Control + Command + F on Mac, F11 elsewhere · F3 | Toggle fullscreen · Show performance and resolution |

## Saves and upgrades

**Classic Save** (or **Continue** before the first campaign visit) restores the last build. Leaving mid-wave rolls back that wave’s purchases, leaks and reserve use. Settings, records and one checkpoint for the development build live in `user://return.json`. At first launch, the game imports a valid release profile from `user://profile.json`. The files then advance separately.

**Pass checkpoint adjustment.** If an older build put a crew on the new Glider landing strip, the game looks for open ground along the depot road. The crew keeps its upgrades and spending. If no safe placement exists, the game reports the conflict and preserves the original shift.

**Upgrading from v1.2.1 or earlier** keeps records, settings and compatible discoveries. Old checkpoints retire and drills reopen on the rebuilt roads. The development build leaves the old file intact.

## Five-minute Mac check

The 1.4.5 frame test averaged 60 FPS at the cap on one M4 Max. Recheck launch, fullscreen, audio, trackpad handling and frame times on this build. Try **Fn** with function keys if macOS intercepts them.

1. Launch cold, press **F3** and capture the renderer and resolution.
2. Try Low, Medium and High, fullscreen, and 80%, 100% and 150% interface sizes. Check label alignment and Tab order. Panels fit the available space and the in-play bars stop growing at 115%.
3. Start Low Tide Works. Pinch towards the flyover, pan, try **K** in play and pause, press **0** and return to Play. Try the pump drill.
4. Compare 1× and 2×. Pause, change preset and resume. Record average and peak frame times and any audio dropouts.
5. Test **Y** during a pause, then leave for the line, click a stop and return to the title. Relaunch and check zoom, settings and the last stop with **Continue**.

Send the F3 capture with Mac model, chip, RAM, macOS, display scaling, preset, automatic setting and wave number.

## Checks and builds

Run `bash test/check.sh` with Godot on PATH or set `GODOT` to its executable. Add `INLAND=1` to include the four proving shifts and their grid checks. Add `FULL_MATRIX=1` for all 120 campaign replays and four challenges, and `FULL_SPEED=1` for 2× save comparisons. Use `FULL_OVERTIME=1` to play the first extended book on all four stops.

Run `godot --headless -s test/frontier/line/modes_runs.gd` to replay the current 48 timed orders across both speeds. The optional legacy matrices above cover the archived tuning books.

See the [1.6.0 report](review/pass/1.6.0/), [1.5.0 report](review/pass/1.5.0/), [earlier release report](REVIEW.md) for captures and measurements, [Mac build instructions](tools/README.md), [Godot notices](GODOT-NOTICES.txt) and [font licenses](art/fonts/).
