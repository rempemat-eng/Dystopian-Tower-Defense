# Dustline · Regional Line · 1.4.1

[Eight-stop campaign and testing report](review/progression/) · [Tutorial](review/progression/tutorial/) · [Crew and vehicle cards](review/progression/cards/) · [Training](review/progression/trees/) · [Western shifts](review/progression/West.md) · [Eastern shifts](review/progression/East.md) · [Mac benchmark](review/refine/)

The first four stops retain their roads and order. The new line continues through Ropewalk, Rag mill, Dry Dock 12 and The thaw line. Classic Route keeps the original four-stop game available.

## Previous report · Main 06 · v1.3-rc1

[West yard fixes and five campaign replays](review/grid/) · [All four proving shifts](review/frontier/) · [Native inspection frames](review/logic/) · [Campaign and sound](review/feel/) · The report below covers the earlier v1.3 release candidate.

The waterworks union needs one uninterrupted draw to prime the coastal pumps before the tide turns. The inland Haul Board has signed orders and empty cisterns. Both crews need the same main before daybreak.

[Controls and Mac test](README.md) · [Original design](review/v1.3/roster/README.md) · [Art bible](review/v1.3/Art-Bible.pdf) · [Balance ledger](review/v1.3/rc/Balance.md) · [1,101 wave records](review/v1.3/rc/Balance.csv) · [Frame measurements](review/v1.3/rc/Frames.csv)

The four routes, ten crews, thirteen Board vehicles and Ledger interface run in Godot 4.7.2. The campaign has forty named waves, three difficulty modes, four challenge orders, shift assignments and five optional workshop fittings. This report covers the release tag. Future contracts have their own records.

![First shift · Ledger title](review/v1.3/rc/Title.png)

## Two revised posts

**Standpipe A · Open stand.** The foreground stays open so you can follow the feed from the main to the pale nozzle. The wheel and white gauge sit against the dark riser. The shielded seat gave the operator cover but hid the elbow and made the monitor look like another cab.

**Road comb A · Verge shed.** The roof is fixed. The orange reel moves. A spare length sits alongside the strip that crosses the road. The trailer had two competing sets of circles and looked like a vehicle waiting to pull out. The in-game strip follows the actual lane, updates its remaining sections and returns to the shed.

![Both choices at the same scale · left in service, right set aside](review/v1.3/rc/Alternatives.png)

## From the study to a running shift

Read the right column first. Each row pairs the original Blender view with a native 3840 × 2160 Medium crop at 300% and a native 1920 × 1080 crop at the 165% Play camera. Each crew appears as issued and with both final fittings. The sites are staged on Deadwater for comparison with the HUD hidden. They include transferred crews. The scale figure stays on the study sheet. The plates preserve source pixels, so use the original image to judge lettering.

All fifty models include the intermediate refits. [The bake](tools/crews/README.md) combines fixed parts, preserves working joints and stores eight-ray local occlusion at the vertices. The live shader adds map light, enamel, directional wear and small surface normals. The distant mesh drops fine wire, small lettering and curve segments. This saves geometry while the road, HUD and survey marks keep the display resolution. There is no dither or enlarged low-resolution world.

The offline image still has richer light, deeper contact shade and cleaner cables. At Play, crews are read by the working head, deck, tank or line reel. You cannot read every stencil or reliably distinguish every branch by fittings alone. The Shift Register and selection card keep the exact issue visible.

### 01 · Ratchet

**Double clutch** — Carry full cadence to the next cab in the same queue. **Split shift** — A second crew takes a different target, Gliders first.

![Ratchet · study, close camera and Play](review/v1.3/rc/Crew01.png)

### 02 · Pitch pot

**Backdraught** — Alternate sweeps. A burn spreads once on contact in a jam. **Clean break** — Stop at the first wreck. A Bowser dying in the jet leaves clean cargo.

![Pitch pot · study, close camera and Play](review/v1.3/rc/Crew02.png)

### 03 · Stovepipe

**Aftershock** — A second blast follows the tail of a stopped queue. **Sounding line** — Expose a buried Auger at an open cut in place of a blast.

![Stovepipe · study, close camera and Play](review/v1.3/rc/Crew03.png)

### 04 · Long sight

**Still hand** — Full focus pins a heavy or strips an extra boss plate. **Through ticket** — At full focus also hit the next vehicle on the sight line.

![Long sight · study, close camera and Play](review/v1.3/rc/Crew04.png)

### 05 · Bottle rack

**Freight order** — Reserve the top row for a second heavy in reach. **Last notice** — Interrupt one final machine’s warning each wave.

![Bottle rack · study, close camera and Play](review/v1.3/rc/Crew05.png)

### 06 · Cloudburst

**Second ceiling** — Leave a burst for the next Glider through the same patch of sky. **Low pass** — Track shoulder riders when the sky is empty. Wings take priority.

![Cloudburst · study, close camera and Play](review/v1.3/rc/Crew06.png)

### 07 · Road comb

**Both verges** — Catch passing riders too. Force them to queue beyond the strip. **Axle stop** — Hold for a heavy and spend the whole strip to cancel its next shunt.

![Road comb · study, close camera and Play](review/v1.3/rc/Crew07.png)

### 08 · Tow hook

**Run back** — Pull a light vehicle into open road. Hold it if blocked. **Right of way** — Reel during a hold. Bank a Picker’s load before the hook closes.

![Tow hook · study, close camera and Play](review/v1.3/rc/Crew08.png)

### 09 · Standpipe

**Return main** — A surge sends a second pulse back through the same stretch. **Washdown** — Clear dust and cool wrecks. A surge shields a loose load from one crush.

![Standpipe · study, close camera and Play](review/v1.3/rc/Crew09.png)

### 10 · Night watch

**Cross light** — Track air and road together. Reveal Augers at inspection cuts. **Roll call** — Pass the mark to the next crew. A hit on a marked Picker frees its load.

![Night watch · study, close camera and Play](review/v1.3/rc/Crew10.png)

## The working roads

The Play frames below come from the busiest six-second windows of the Standard replays. Fit and 300% show the same simulation ticks. Fit is for planning. Play crops the edges of the site and keeps direction markers for traffic, claims and leaks.

| Stop | What the approved route became | What changes in play |
|---|---|---|
| Deadwater Pass | The old figure eight gives way to a highway scale, canyon shelf and reservoir meter. Tankers circle the kilns to avoid turning on the narrow bank, then cross the inbound road again on the way to the town depot. | Both visits share one wreck and one claim. The next queue waits for the trailer to clear. The meter issues a ticket. Only the depot costs water. |
| Limekiln Cut | The west adit and east railhead feed a level weighbridge. A short kiln turn and a wider bend around the loading yard replace the parallel switchbacks. A recovery bay sits off the descent. | Riders file through the scale with the trucks. An arriving tow holds the other grade. Aim the fan before dispatch to clear the dust where the queues meet. |
| Salt Exchange | The western lease sends loads to the east assay lab, back to the west manifest siding, then southeast to Main 06. Dry gantry slabs and two buffer-ended sidings replace the disconnected rails. | The northbound shunter meets the three gates in reverse order. Eleven pads limit coverage. Bank a wreck with the crane or leave it to hold the queue. |
| Low Tide Works | The quay road passes the screens, runs under Bank 2’s straight flyover and follows the south bund past the outfall. The dry return climbs over the wet road to a level depot apron. | The pump dries one bank for 16 seconds. Tenders can bypass a queue below while tows cross above. The approved 348 m profile uses two 140 m ramps, a 68 m deck (18 + 32 + 18 m), 7.2 m rise and 5.4 m clearance. The game compresses it to 35.68 units toe to toe, with an 11.64-unit deck and 2.48-unit rise. |

### 01 · Deadwater Pass

The meter, yellow junction box and dusty service loop explain the second crossing. A rust-red crew can still disappear beside the tank yard at Fit.

![Deadwater Pass · Play, Medium](review/v1.3/rc/PassPlay.png)

[Same frame at Fit](review/v1.3/rc/PassFit.png) · [300% close camera](review/v1.3/rc/PassNear.png)

### 02 · Limekiln Cut

Cool benches separate the two descents. The chalk veil belongs to the tipper. The weighbridge is still the hardest place to read an overlapping queue and a contested hook.

![Limekiln Cut · Play, Medium](review/v1.3/rc/CutPlay.png)

[Same frame at Fit](review/v1.3/rc/CutFit.png) · [300% close camera](review/v1.3/rc/CutNear.png)

### 03 · Salt Exchange

Pale salt, pink cells and the dark causeway separate the road from pad numbers. At Fit a parked gantry and the crane compete for attention.

![Salt Exchange · Play, Medium](review/v1.3/rc/ExchangePlay.png)

[Same frame at Fit](review/v1.3/rc/ExchangeFit.png) · [300% close camera](review/v1.3/rc/ExchangeNear.png)

### 04 · Low Tide Works

Wet green banks, dry deck and white gate lights separate the levels. Traffic beneath the span has the shortest readable window. The bridge represents a full civil profile on a compressed board.

![Low Tide Works · Play, Medium](review/v1.3/rc/WorksPlay.png)

[Same frame at Fit](review/v1.3/rc/WorksFit.png) · [300% close camera](review/v1.3/rc/WorksNear.png)

### Survey against the built scenery

The external survey sampled 10,736 ground positions at 0.057 m intervals and 8,074 flight positions along both approaches per map. It compared simplified hulls of rendered models against sampled terrain and scenery triangles, ignoring weather, light pools and moving trains. The final pass found no contacts on the sampled boss, tanker, bike, Glider, loose wreck or full-swing tow paths, including the Tender diversion on the Works. This is a static survey. It does not cover every animation, suspension bounce, traffic-to-traffic overlap or intermediate turn.

- On the Pass, a snag stood in the lane and a service cable grazed a wing. We removed the snag, re-routed the cable, cut back brush and exposed branches, allowed for gate hinges and shifted the east cliff outward. The legal footprint extends another quarter metre on each side.
- On the Cut, the scale lamps sat inside the hitch envelope. Moving the first pair out exposed a clash with a crew site. The lamp on that side now sits midway down the beam. The launch winch, switch house motor and windsock own their ground.
- At Salt, an exit post conflicted with a wing and a parked vehicle crowded the works. The exit markers moved along the causeway and a spare parking bay now stays clear.
- At the Works, the keeper's culvert railing projected into the road. The crossing is now flush, the eastern gate and pump feeds sit back, and crew reservations include the quay rails. The deck taking returning Gliders stands above the guardrail, with a ladder. Presentational axle offsets follow both ramp toes without changing travel times. The outside runner of a towed wreck pivots inboard when the line comes under tension.
- On all stops, chevrons have reserved footings, flush Spillway covers allow an outer tyre to cross, and crew steps and streamers clear the wings.

A 0.25 m placement grid found 4,661 free centres on the Pass, 4,031 at the Cut and 3,779 at the Works. The nearest sampled solid detail 0.41–1.75 m above ground was 0.76, 0.78 and 0.78 m away respectively. Salt uses 11 fixed pads. The automated built-clearance suite checks the 59 authored sites against actual mesh vertices, both flight approaches, marked utilities, the tow at 31 offsets and the ramp toes.

### Haul Board dispatch register

The diagonal orange and bone ticket identifies a Board vehicle. The old valve seal survives on inherited panels and fittings. Portraits and traffic use the same geometry. All thirteen machines stay inside their previous triangle and surface budgets.

| Machine | What to watch |
|---|---|
| Runner | The trail bike carries signed orders in a red pouch over the knobbly rear tyre. |
| Buggy | A hinged striped tailboard rises on the first jam from wave three and folds flat after braking. |
| Bowser | A brass meter and reel catch mark the salvageable fittings on the tanker. |
| Picker | A bright pulley pin and sprung latch pick out the working end of the recovery line. |
| Glider | A patched wing carries duplicate orders. Ridge marshals or tow trailers mark takeoff, with an off-road pennant at touchdown. |
| Auger | Track guides and amber lamps mark both gallery mouths. Exposing a crawler to fire leaves the surface wreck intact until the tracks emerge. |
| Lime tipper | A split cover exposes the stone and chalk collects beneath the tail latch. |
| Recovery flatbed | The same patrol cab sheds its slide and keeps its damage, traffic slot and delay debt. The recovered tray appears at the west rack. |
| Amphibious tender | A guarded stern drive and chipped floats show how the launch tractor gets past a flood queue. |
| Toll collector | Four stowed inspection doors hinge down on the first crush. Further wrecks cannot refill the rack. Drought plates are independent. |
| Kiln rake | The polished blade and twin soot stacks announce a purge at the two fixed baghouse vents. |
| Rail jack | The carrier stops for a loose load 1.65–3.1 m ahead. An intervening truck or closed barrier cancels the lift. Eight panels unfold once. |
| Gate tug | An amber dispatch mast calls the coast. A matching receiver acknowledges the surge and winding drums follow the actual outfall level. |

Two compressed actions remain. The return rack records a successful slide transfer without animating the yard crew carrying it back. Gallery traffic keeps its queue slot at the exit to avoid intersecting a convoy. Underground tracks cannot shunt surface vehicles.

## One Ledger

Dispatch numbers, stamped steel, Barlow Condensed, a single seal and small vehicle silhouettes carry from title to dock. The top bar shows the approaching mix. The pressure cue, map order and reserve sit in fixed places. The marks under the crews are survey paint. Priority stays on the selected crew. The three scale settings preserve the same control order.

The four stops issue five, seven, nine and ten crews respectively. Choose five on the first two stops and six on the last two. Clear the issuing stop and destination to transfer a later crew back. A Ratchet takes the gate shift even when omitted from the dock. The dock controls which crews you may buy. Spark gap, Burning glass and Axle counter have left the roster.

Stars open fittings at two, four, six, eight and ten. A separate local challenge follows each regular clear. Recover 24 loads by hand at the Pass, hold one fan heading at the Cut, work without Salt pad 02 or go without a pump at the Works. The register changes the next dispatch. Continue preserves the crew at the checkpoint.

Save format 7 keeps compatible discoveries, settings, records and prior wins by stop ID. Pre-1.3 results carry a legacy mark. The first migration preserves the old profile in a versioned backup. The new road coordinates and crew IDs invalidate old in-progress layouts, so those checkpoints retire with a notice and the drills reopen.

![Four local palettes and contracts](review/v1.3/rc/Line.png)

![Six of ten on the Works shift](review/v1.3/rc/Shift.png)

![Fittings issued against route stars](review/v1.3/rc/Workshop.png)

![Dispatch held](review/v1.3/rc/Pause.png)

![Display and access settings](review/v1.3/rc/Settings.png)

![The register records what has been seen](review/v1.3/rc/Guide.png)

![A Standard Pass replay · ten waves, full accounting](review/v1.3/rc/Held.png)

![Harbour ticket · the next inland draw](review/v1.3/rc/LastCall.png)

## Campaign balance

Each cell below is active wins out of six followed by passive wins out of four. The last columns are Standard medians and the share of total income from salvaging wrecks. Six active orders and four hands-off controls use the same instructions in all three modes. These are rehearsed scripts with stock workshop fittings.

| Stop | Relief | Standard | Drought | Water | Spare scrap | Salvage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Deadwater Pass | 6/6 · 2/4 | 6/6 · 0/4 | 4/6 · 0/4 | 12 | 31.5 | 35.8% |
| Limekiln Cut | 6/6 · 3/4 | 6/6 · 0/4 | 3/6 · 0/4 | 9.5 | 84 | 37.5% |
| Salt Exchange | 6/6 · 2/4 | 6/6 · 0/4 | 4/6 · 0/4 | 10.5 | 48.5 | 35.9% |
| Low Tide Works | 6/6 · 1/4 | 6/6 · 0/4 | 4/6 · 0/4 | 13 | 50 | 35.0% |

[Every build and wave](review/v1.3/rc/Balance.md) · [Raw balances](review/v1.3/rc/Balance.csv)

All 24 active Standard orders held, including lines without Stovepipe. All 16 Standard controls lost. Two additional Salt controls outside the matrix, Fuse and Ballast with active calls disabled, reached wave nine before losing. Playing the full shift on automatic is still risky. A Tow hook alone can miss its reel window during a hold. One Pass probe reeled seven of 33 loads. With the road crew enabled alongside the reel, 17 of 32 came in automatically.

The curve needs human testing. The Pass is generous to practiced players. On Drought the Cut takes more of these scripts down than Salt. Beacon uses two Long sights and can finish the Works without losing water. The extra Bowsers fund upgrades early. A scenario that rewards fitting the correct crews can also make that scenario easier on repeat. A consistent rise in human difficulty remains unproven.

## Hostile testing

- A second Resume click could place a paid crew through the closing pause menu. Input now waits for the road to be visible. The test reproduces a 125-scrap order at 115%, then confirms a deliberate follow-up still works.
- The Standpipe priority label crowded Surge. They now have independent widths at all three scales. The crane used to quote full value for a scorched wreck. It now quotes the actual payment, including an explanation for a blocked lift. Boss cues use the same verbs on the road and header.
- A saved idle angle moved by a floating-point rounding unit after JSON conversion. The snapshot quantizes only this cosmetic angle. Reloads at 2× compare with uninterrupted 1× runs on all twelve stop and difficulty pairs.
- A custom camera pose used to keep rebuilding the static site after panning stopped. Low and Medium capture native colour and depth after nine settled frames and invalidate both on movement, a changed lens or resize. The capture must match the exact camera.
- The revised Pass ninth wave briefly carried more incoming health than the finale. The first group of the final dispatch now brings heavier traffic without extending the queue. The three modes and the balance ledger were checked again.
- The survey above addresses physical contacts. Separate simulations test claims and tows through junctions, lift and surge timing, ramp-to-bank transitions, crossing gates, gallery occupancy and Bank 2 deck isolation. Save tests cover interrupted writes, corrupt records, retired towers and old layouts. A checkpoint restarts the current wave. It cannot resume in the middle of a hook.

The default gate passed **18,567 assertions in 73 suites** and a 90-frame startup. Additional passes covered twelve speed comparisons, four challenge runs, the full matrix, 630 sharpness checks and 98 live world-cache checks. Comparing the first cached image with a live render across the four stops found at most 0.09% of sampled pixels outside a 10% difference on any preset. This measures pose and depth consistency. It cannot tell us whether the models read well to a new player.

## Medium frame budget

Godot 4.7.2 Compatibility ran in a 1280 × 720 Linux window on Mesa llvmpipe, a CPU renderer. Each Standard order was scanned through ten waves. The profiler then replayed the busiest wave, verified its preceding results and advanced three 60 Hz simulation ticks per displayed frame for 120 samples with automatic quality disabled. The earlier study used the same method and machine. These are peak windows on different roads and rosters, so this comparison measures the cost of playing the new build, without isolating individual shader changes.

| Stop | Order · wave | Peak traffic | Study mean | RC mean | RC p95 | FPS | Median draws |
|---|---|---:|---:|---:|---:|---:|---:|
| Deadwater Pass | Tow · 8 | 31 | 63.55 ms | 62.25 ms | 75.89 ms | 16.1 | 411 |
| Limekiln Cut | Lift · 9 | 21 | 75.51 ms | 71.64 ms | 82.87 ms | 14.0 | 395 |
| Salt Exchange | Points · 10 | 22 | 73.42 ms | 67.14 ms | 78.13 ms | 14.9 | 404 |
| Low Tide Works | Lock · 9 | 24 | 83.08 ms | 76.40 ms | 90.03 ms | 13.1 | 415 |

[All 480 measured frames](review/v1.3/rc/Frames.csv) · [Previous study](review/v1.3/live/Frames.csv)

Mean frame time improved on all four stops, by 2–9% relative to the approved study. These software numbers miss 60 fps by a wide margin. No Mac frame rate, Retina display, trackpad or thermal result is established. Low retains native resolution and cuts surface work. Medium retains enamel, local occlusion and contact shadows. High adds live directional shadows. The sharpness checks and tier switches cover all three. Only Medium has a new timed pass.

## Inspection plates

The High and Low presets share a simulation tick at each stop. The smaller views are native regions of 1920 × 1080 renders. In the larger ones every source pixel covers exactly four pixels. All 32 rectangles were compared with the raw captures. Play uses 165% and close uses 300%. The older study’s 100% Fit remains available for the whole route.

Low loses the directional cast shadow, tiny writing and a layer of enamel wear. It keeps the same camera, ground contacts, strip geometry and line weights. High gives the structures better separation under the deck and around the quarry. Very fine railings still break into short strokes at shallow angles. Survey ticks and tyre edges remain easier to count at 300%.

![Deadwater Pass · tick 2706 · High and Low at Play and maximum](review/v1.3/rc/SharpPass.png)

![Limekiln Cut · tick 2205 · High and Low at Play and maximum](review/v1.3/rc/SharpCut.png)

![Salt Exchange · tick 4455 · High and Low at Play and maximum](review/v1.3/rc/SharpExchange.png)

![Low Tide Works · tick 3762 · High and Low at Play and maximum](review/v1.3/rc/SharpWorks.png)

## Packaging and remaining risks

The exported 1.3.0 universal app passed archive integrity, x86_64 and arm64 signed-page checks, high-resolution flags, pack and licence checks. The exported game pack completed the 90-frame Linux headless startup. The build uses ad hoc signing and has no Apple notarization. The [five-minute hardware checklist](README.md#five-minute-mac-check) still needs a real Mac.

The highest visual risk is recognition of a specific capstone at Play in the grey quarry. The highest simulation risk is contact during a moving turn between measured samples. The highest balance risk is a practiced pair of Long sights at the Works. The main repetition is still the return to a ten-wave contract with the same repair prices and the same window for salvage on each stop.
