# The return line · five live actions

These are six seconds each from the campaign at normal speed, 1920 × 1080 on High, with the game mix. The camera follows the working end of the machine. All posts use in-shift scrap. No enemies, damage, perks or resources are injected.

| Stop and wave | Order | Film | Start in wave | What to watch |
|---|---|---|---:|---|
| Snow gallery 7 | GOOD | [Bore gun](M4-bore.mp4) | 55.5 s | Watch the left branch fire through a rider into the larger cab. Each contact needs a clear shot. |
| Snow gallery 2 | GOOD | [Clearing train](M4-clearing.mp4) | 34.5 s | Two bolted plates shield the mouth of the blower. The chute throws a bank onto the shoulder to block passing. |
| Snow gallery 27 | A | [Cornice](M4-cornice.mp4) | 43.7 s | A mortar shell folds one hinged fence. Direct fire remains useful while a panel stands. |
| Tap street 2 | Two posts | [Manifold truck](M4-manifold.mp4) | 36.4 s | Both hoses reach recessed sockets on the west service road. The next leak through either gate takes an extra unit. |
| Tap street 30 | GOOD | [Head of line](M4-mainhead.mp4) | 48.4 s | The tank breaks free, exposing the next joint. Watch the tractor keep its place as the train shortens. |

[Three consecutive frames of the double hit](Contacts.png) show the L2 Bore gun on the right. The Ratchet on the left is also firing.

**Why two posts?** The four reference orders stopped the hose crew before it finished connecting. For that clip we placed one Ratchet on the west approach and one Gun nest on the east, then deferred all refits. A Tow hook near the coupling can interrupt it. At 2.6 to 3.0 seconds the collars are seated. They lift as the risers retract.

**Checks and fixes** The shop drawing's duplicate plate is gone from the live Bore gun. The common Union shield and stage tab remain. The Clearing train's roof blended into snow, so it now carries dun fabric, darker patches of ice and blackened louvres. Its 82 track shoes and 39 flakes still move independently. The pump train and targeting system share articulated coupling positions. Forecast damage accounts for fences and breakaway joints.

All nine Bore gun steps completed their cycles and a sweep of 72 release bearings per step. The checks sampled 1,716 poses and found no intersection in 124,288 operator pairs or 24,721 hardware pairs. The 764 Bore gun and 6,467 vehicle checks also exercise straight-line hits, armour loss, wheels through bends, hose travel, staged damage and reuse on retry.

**Sightline fixed** The old bathhouse roof hid the stage III mortar and its tag. The bathhouse, plate and lamp moved 3.61 m west and 0.60 m south. The replacement film shows the whole mortar and the two trailer breaks. [Compare the same frame before and after](Bath.png).

**Limits** At 12 recorded frames per second, individual sparks and the fast shaft can travel between frames. The engine resolves each Bore gun contact on discharge and draws the shaft passing through the targets in the next fraction of a second. Use the full stop films for pacing and the separate benchmark for frame times.

**Moving parts** The individual wheels, hose sections and spark fragments share draws where their mesh and paint match. We retained their original moving pivots, shadow settings and visible counts. The four vehicle assemblies together lose 4,659 internal and downward-facing triangles, with the same wheel rims, chains and armoured sides. The geometry check includes hidden effects, articulated parts and separate rigid sections.

| Machine | Individual mesh submissions before / after | Triangles before / after |
|---|---:|---:|
| Clearing train | 25 / 17 | 23,750 / 22,479 |
| Cornice | 53 / 24 | 28,843 / 28,639 |
| Manifold truck | 50 / 24 | 29,824 / 29,142 |
| Head of line | 35 / 23 | 66,792 / 64,290 |

These are counts for a whole assembled machine including all fragments before camera culling. The stop benchmark measures what the renderer actually submits with shadows in play.

## Reproduce

Use Linux with Godot 4.7.2, FFmpeg, Xvfb and a C++17 compiler from the repository root. Run Godot's asset import first. Add a third argument of `true` to the recorder to select and measure a sequence without writing a movie. The recorder looks for live contact, so the timings can shift if the dispatches change.

```sh
godot --headless --import
mkdir -p /tmp/dustline
for job in bore clearing cornice manifold mainhead
do
    bash test/season/upper_action.sh "$job" /tmp/dustline
done
godot --headless -s test/season/bore_test.gd
godot --headless -s test/season/hauls_test.gd
bash test/survey/check.sh --all-stages bore
```
