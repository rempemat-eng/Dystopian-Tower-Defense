# Eight stops at Play · 1.4.3

Each linked PNG is one 1920 × 1080 Godot frame. High, Standard difficulty, 35° tilt, 165% zoom, normal HUD. The 16 × 9 grid starts at the top left. Each cell measures 120 pixels square. The game played through the preceding waves with the available crew roster. The recorder requires at least four posts, eight vehicles in the simulation and a firing event. Some vehicles can be outside this camera view.

| Stop | Inspection area | Result at Play |
|---|---|---|
|[Deadwater Pass](deadwater.png)|C4–D5 and G14|The entering pair clear the rail. A compact round pit formed a head over a forked tyre print south of the box junction. Keeping pits out of the tyre run removes the head. The two faintly diverging tracks remain. Above them the dark cloud is the short-lived smoke from the hit.|
|[Limekiln Cut](limekiln.png)|C3–D6, C10–E13 and H4–H6|The lettering, conveyor, road edge and pit are separate. A dark cab remains visible on the ramp past the kiln. The upper grade brushes the forecast when the camera is centred. Pan north for the whole entry queue.|
|[Salt Exchange](salt.png)|F3–G6 and B12–G13|The low service caps no longer stand on the ramp. The hopper holds broken panels, wheels, pipe and loose cable. The crossing stays readable without bright chips along the wheel path.|
|[Low Tide Works](coast.png)|D6–D15 and H12–H16|The tender keeps its lateral offset through rejoining. A passing bike has to clear the hull before returning. The deck still hides part of an underpassing vehicle. The large side wave mark is gone.|
|[Ropewalk](canal.png)|C3–C7 and D7–G14|A dark smoke puff trails the stop on the west approach. Both tracks have paired rails. The winding yard has a cable laydown area with a clear gate. At the camera edge the last trailer can be off-screen.|
|[Rag mill](mill.png)|B2–C8, C11–D12 and F3–G12|The blind ends are clear of the turning road. The yard separates rolls by finish. The dye cart and shed can both be approached. The Patch balloon label uses both lines. The high approach is still visually busier than the lower yard.|
|[Dry Dock 12](dock.png)|C3–D6, D8–G14 and H9–H16|The cradle meets the road at the lift. The rack and long tubular stock sit outside the bend. Fenders alternate with timber posts. A crew on the far side can project onto a cab on the lift.|
|[The thaw line](thaw.png)|B2–B14, C9–D14 and F11–G13|Daylight remains between the upper queue's ground contacts. The snow fences and conifers break the flat open ground without crossing the service pipes. Ice runner and Travelling boiler retain their full names.|

[Render counters by stop](../Render.md) · [First-arrival spending and reserve](../Balance.md) · [Runner and Bowser check](../../../test/play_gap_test.gd)

## How to read this evidence

The grid checks are visual. One frame cannot establish clearance through a whole animation. The vehicle test checks oriented footprints through the original three-vehicle approach and on three busy curves. The operator mesh gate uses different geometry and checks the moving crews themselves.

[Pass-final](Pass-final.png) duplicates the new Pass frame so previous links still work. [Crossing](Crossing.png) and the eight CSV files are **earlier inspections**. Their scene revisions and timings differ. Use [the previous set](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/ea1a30e/review/pass/maps) for comparisons and the title benchmark for timing the current build.

## Did the front wheel enter the tanker?

![Runner and Bowser clearance](Runner.svg)

The [Gun nest clip](../nest.mp4) runs at 20 frames per second. At frames 12, 15 and 18 the shapes above trace the convex outlines of the actual moving meshes, including the tyres. Each pair is centred on the two vehicles. The short pale line connects the nearest edges after removing the camera transform. It excludes shadows, contact decals and exhaust. The gaps for all seven frames in order are **388, 375, 371, 382, 365, 333 and 316 mm**. The camera places the bike on the far side. Its front wheel disappears behind the tank without entering it.

The regular [Play check](../../../test/play_gap_test.gd) also samples the intervening simulation ticks with cheaper rounded footprints. The [mesh check](../../../test/survey/nest_clearance.gd) uses the same setup as the clip. Recreate the figure with the following command from the project root.

```sh
godot --headless -s test/survey/nest_clearance.gd -- --stop=0 --dry --at=9:2439 --out=/tmp/queue
```
