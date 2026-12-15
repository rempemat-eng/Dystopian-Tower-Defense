# Main 06 · fleet and four-stop review

[Four shifts before and after](maps/) · [Play and 300%](fleet/Issued.png) · [Glider visibility](fleet/Pilot.md) · [People and controls](cabs/) · [Ten crew families](crews/) · [What won and what broke through](play/)

![Deadwater Pass during Dust ceiling](maps/deadwater/Wave.png)

## What to check first

**1. Watch the destination.** At the start of a shift, orange chevrons identify the entry and moving chalk marks lead to the tank. The Cut has two entries. Floor gauges and the sight glass share the HUD reserve. If the gate is out of shot, the edge cue points back to it. Let the first vehicle through to see the debit. [Pass](maps/deadwater/Loss.png) · [Cut](maps/limekiln/Loss.png) · [Exchange](maps/salt/Loss.png) · [Works](maps/coast/Loss.png)

**2. Pick out the final machines.** In the [register](fleet/Issued.png), panels 11–14 are the Toll collector, Kiln rake, Rail jack and Gate tug. Look for the front plate, the tracked bucket, the magnet and the bow capstans. Panels 10 and 15 compare a loose Bowser with one being towed. [See the full recovery at Play](fleet/Recovery165.png). The Picker hook, lifting magnet and flatbed lead now follow their animated hardware across changes in tilt, slope and zoom.

**3. Try a move that used to need guesswork.** Hover a post over a Glider route to see its potential exposure. Check who will reach a wreck first at the Pass, count the dust vents under the fan at the Cut, compare the crane against a hand claim at Salt or check useful pump time at the Works. Between waves, V collects loose wrecks at their hand value without changing automatic recovery. The manual challenge still requires individual claims.

| Stop | Best decision | Remaining weakness |
|---|---|---|
| [Pass](maps/deadwater/) | Cover the crossing twice or give up ground coverage for the ridge flight | A prepared defence can find wave nine harder than the Toll collector. |
| [Cut](maps/limekiln/) | Split the grades or risk chalk blinding a shared post | Air coverage is sensitive to the opening site. A late second Cloudburst was expendable in Prism. |
| [Exchange](maps/salt/) | Decide whether a jam is worth risking a wreck at a freight closure | The first trip is long. The shunter, road and pads demand attention at once. |
| [Works](maps/coast/) | Save a pump for the Gate tug or stop a Tender now | Beacon has a wide advantage on Drought, but either Long sight alone failed in the substitution runs. |

These are findings from [24 scripted shifts and eight additional Drought substitutions](play/). They cover Standard and Drought at every stop. No changes to map layouts, damage, health, prices or wave timing. The tests do not replace a new player's first attempt.

## What changed up close

* [Cab inspections](cabs/) show the seven approved designs. The Breaker carries the mass low across the track. The Road boss keeps its clean black flanks. The Bowser has a lighter cab than the Last draw tractor. The Breaker, Road boss and Last draw still belong to the optional Dry Road dispatch.
* [The other nine sets of front and rear views](fleet/) show the local vehicles and final machines. Paint issues share a shell within a job. The Glider has a forward seat and clear framed roof panel. The rear fan can hide the pilot from behind. Helmet and jacket read better than hands and goggles at Play.
* [Crew fittings](crews/) separate the sandbag return, ochre plant cabinet and raised survey awning. The paint test found a stale red mask on Pitch pot after the colour change. Its drum now takes the correct enamel mask in the full and reduced meshes.
* [Road joints](road/) now share the same cross-section across a bend. The [Salt crossing inspection](../grid/salt/) covers all three crossings, the wheeled train and two kerb gates. The [Pass](../grid/pass/Second.md) and [Cut](../grid/cut/) cell references stay intact. The Works layout and the original [inspection frames](../logic/) are preserved.

## At the title

| Before | New convoy and loading bay |
|---|---|
| ![Old convoy](BeforeTitle.png) | ![New convoy](Title.png) |

The Bowser now waits on a worn spur connected to the lane. The background rider that disappeared behind the front cab has gone and the tyres meet the asphalt. This title capture predates the Glider roof revision.

[Previous source and art at a8c5ad2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/tree/archive/pre-fleet-a8c5ad2) remain available. Existing saves keep the same job IDs. No profile reset or expansion unlock is required.

## Verification

[103 suites · 45,183 checks](Checks.csv) passed across the rollout. I ran the default suite list from `test/check.sh` in batches with the Linux Godot 4.7.2 release template and repeated affected checks after corrections. The CSV counts each suite once. The headless audio fixture now waits for the dummy mixer to free its handles after the immediate mute checks. Three verbose editor runs and one template run closed without the earlier shutdown warning. No audio timing in the game changed.

The two new replay tables cover 32 shifts and 312 waves, including four matched Standard pairs and eight Drought substitutions. Those are separate from the normal regression suite. The optional exhaustive difficulty, van and Overtime matrices were not repeated.

The macOS build uses the game, art and settings at [d595483](https://github.com/rempemat-eng/Dystopian-Tower-Defense/commit/d595483). Both architectures passed the ad hoc signature check. The exporter verified Retina support, notices, pack and 90 headless frames from the exported data. All captures here used Linux Compatibility on llvmpipe. There is no physical Mac performance result or Apple notarization.

**Dustline-1.4-road-macOS.zip** · SHA-256 `362c36c55ee5cdd00d8a601abc5933f5af0d4516c563453dbf931191da5c0a22`
