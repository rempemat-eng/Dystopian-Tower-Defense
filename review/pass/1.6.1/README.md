# Dustline 1.6.1

[Download for macOS](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.6.1/Dustline-1.6.1-macOS.zip) · [Charge](Charge.mp4) · [All three spells](Spells.mp4) · [Auger](Auger.mp4) · [48 replays](Shifts.json)

## Watch the road

* At **5.3 seconds** in the charge clip, compare the fuse outline with the expanding pressure front. The flash, dust, flying fragments and scorch cover the 2.7 m damage radius. The Training fitting widens the whole footprint. Damage and fuse timing are unchanged.
* In **Spells**, the first ten seconds show darker water spreading into low spots along the verge. The water recedes after the cast and stays between the rails on raised decks. The next two takes show the charge and Roadblock on the same approach.
* In **Auger**, watch the Cut's first drill dive at **3.1 seconds** and break out at **5.1**. Broken grey asphalt exposes earth between the pieces. The pieces settle over three seconds. Small payments use the same format as full wrecks, for example **2 SCRAP**. Any mark bonus is included once.

For direct comparison with [1.5.1](../1.5.1/), the movies replay the same ten-wave dispatches at Ropewalk and Limekiln Cut. The clips use the game camera at 200%, Standard tilt, Medium, native 1920 × 1080, 15 fps with game audio. The balance tests below use the current Regional Line.

## Playtest

| Run | 1.6.0 reserve → 1.6.1 | Scrap left before → after | 1× | 2× |
|---|---|---|---:|---:|
| Ropewalk · Campaign · GOOD | 18 → 18 water · 3 stars | 399 → 145 | 12:22 | 6:11 |
| Ropewalk · Campaign · WEAK | Lost wave 10 both times | 353 → 350 | 9:46 | 4:53 |
| Over the lock · GOOD | 20 → 15 water | 130 → 128 | 8:22 | 4:11 |
| Double sling · GOOD | 20 → 14 diesel | 142 → 139 | 8:32 | 4:16 |

**Ropewalk** keeps the opening nine waves. Lighter escorts replace some loaded tractors and Bowsers in waves 10–12. Those waves also pay less for spare parts. The GOOD order recovered 201 less scrap from salvage and 53 less from bounties. It still spent 2,428 on nine posts and eighteen refits. No prices, wreck values or capstan payouts changed.

**Over the lock** sends tighter flights with the last three trains. Two Gliders slipped past in wave seven and three in wave eight. **Double sling** sends the paired carriers closer together before the lift resets. Both challenges reach the requested 12–17 reserve range. The dock result is still concentrated in the finale. The Floating workshop accounted for all six diesel lost on this order.

**Hand salvage stays in the game.** [Two trades](../../../README.md#deadwater-challenge-idea-for-matt) is an alternative for review only. No changes from [Mechanics.md](../../next/Mechanics.md) have been implemented.

## Verification

The same buyers ran at 1× and 2× on each stop, without training, repairs, spells or retries. GOOD reinvests scrap and banks endangered loads. WEAK buys four posts and few refits. Each stop has both Campaign runs and one GOOD Challenge run at both speeds. Reserves, scrap, posts, refits and leaks matched wave by wave at both speeds. Total salvage matched too. The other 40 runs matched [1.6.0](../1.6.0/Shifts.json) exactly. Times count active play and exclude decisions between waves.

Run `godot --headless -s test/frontier/line/modes_runs.gd` after import for the whole set. Add `-- canal,dock 0,1 good,weak 1,2` for the two affected stops. Each wave in Shifts.json records remaining reserve, scrap, posts, refits, leaks by type and simulation tenths. The Challenge star is recorded separately from Campaign stars.

The [automated checks](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50047564016) covered 165 Godot scripts and the operator clearance survey. I repeated the 42 road-motion checks after adjusting the fracture pattern. Godot's movie recorder still reports resources held at shutdown after writing the last frame. The exported game pack passed its separate 90-frame Linux smoke test.

The universal Mac build passed both architecture signature checks. It is locally signed and has no Apple notarization. This build still needs a native Mac playtest.
