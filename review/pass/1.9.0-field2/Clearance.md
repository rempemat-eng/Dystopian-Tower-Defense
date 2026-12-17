# Moving machinery and clearance

[Campaign tests](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50126481476) · [Four field stops](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50126481396) · [Matching views before and after](comparisons/README.md)

## Gun nest

[Side-by-side crops](Gallery.png) · [Revised firing reel](Crew-nest.mp4) · [Earlier reel](https://github.com/rempemat-eng/Dystopian-Tower-Defense/releases/download/v1.7.3/Crew-nest.mp4)

Read left to right for the earlier and revised firing steps. The upper row shows Full gallery at 2.4 seconds. The lower row shows the other refit at 6.4 seconds. Each crop keeps the same 704 × 620 pixels from the original 1080p picture.

The five-person gallery now rotates on a level tank hatch **inside** the parapet. Four timber sleepers transfer the load through the crosspieces to the original posts. The entry ladder has a gap through the bags. The ammunition store sits on a cross-brace underneath. Alternating stations put the feet and receivers at different depths. The bags use three darker canvas colours with dirt on their lower faces, folds and irregular wear. The department plate stays visible.

The short reel alone missed a crossing volley in wave nine. The extended run found seven clearance failures. The revised stance draws the grip in when a sleeve would cross another gun. The separate equipment test also caught the feet under the pans, the outer belt drum and the low corners of the shutters projecting beyond the footprint. The shoes now rake inwards. The belt returns above the footing and the shutter leaves are shorter. The original clearance limits still apply.

| Evidence | What the test actually covers |
|---|---|
| [Fit and operator sweep](checks/gate18.txt) | All nine steps, 1,784 release and traverse poses. The checks covered 99,086 fitting pairs and 1,219,632 operator pairs, with zero failures. |
| [Firing trace](checks/guns18.txt) | 2,076 shots and 5,784 burst poses, followed by the reel and the long wave-nine test. All 30,812 checks passed. Wave nine covered 672 flash poses at 20 Hz and 2,046 at 60 Hz. |
| [Gallery test](../../../test/survey/gallery.gd) | Tests actual mesh supports and both boot positions, the height and level of the step, station spacing and barrel direction. Traces compare the assigned cab and muzzle ray against adjacent gunners and cover. |

The gallery can traverse quickly as a close target crosses. A sampled test can still miss an intervening pose. The checks cover the tested configurations and traffic, without claiming perfect clearance in every possible placement.

## The four works

| Stop | Mechanical check | Sound and motion to listen for |
|---|---|---|
| [09 · The long siphon](../../../test/season/siphon_motion.gd) | Sampled 15,367 raised cells. Nearest fixed plant to a surveyed post centre was 1.379 m. Nearest plant to road centre was 1.341 m. Checked crank, piston, valve, wash and jet timing together. | The valve opens with a pressure release and shuts with the end of the wash. The return pump keeps turning. |
| [10 · First draw](../../../test/season/draw_visual_test.gd) | 7,727 checks. The hoist leads follow the clinic cage through 841 positions. The Shutter lorry raises its guides before extending the screen. Both lane directions, a shunt and stowing were checked. | The freight lift pins at the change of direction. Listen for the shutter catch as the shield reaches cover. |
| [11 · Wind registry](../../../test/season/registry_motion.gd) | 15 removable skids. Smallest distances to road centre and surveyed post centre were 2.26 m and 1.48 m. Checked moving cups, rotor, gust, filled cut and rake reset. The final build also stops the edge lines before the fork. | The wind rises with the drift. The rake clears the shoulder on its own cue. |
| [12 · Chain ferry](../../../test/season/ferry_motion.gd) | 4,425 poses. Tug eye and cart bow remain connected. The shortest tow was 0.291 m and articulation reached 16.7°. Ballast king reaches 0.9498 m against the 0.958 m kerb limit. This is the tightest fit. | The dredger closes its grab. Listen for the lifting chain and a different arrival sound for Ballast king. |

The shadowless presets used to bake movable stock into the ground. The new scenery leaves it out of the static batch. Stock moves clear of a proposed footing and stays clear after construction. The tests also check that the travelling gauge takes its rotor with it. The [sound check](../../../test/season/sound_test.gd) exercises an event per stop, held states, seeks and the return to a briefing. The four scores reuse existing campaign arrangements.

## Paint at equal light

[Same chassis, same light, same ground](Livery.png). The paint mask stays on the vehicle through moving joints, dust and damage. Glass, rubber, lamps and the clean officer finish stay separate. The [livery test](../../../test/concepts/livery_test.gd) passed 652 checks. Stops 13–16 below are paint studies only.

| Stop | Enamel and identification | Deposits |
|---|---|---|
| 09 | Ochre and verdigris, paired slanted bands | Sand along the lower doors |
| 10 | Clinic ivory and olive, high belt line | Brick dust and worn edges |
| 11 | Rust and yellow, paired vertical marks | Salt at panel lips and a tide line |
| 12 | Marine blue and signal orange, low stripe | Salt above, rust below |
| 13 | Pump green with straw-coloured slashes | Wet mud low down, moss in patches |
| 14 | Graphite and amber, broad diagonal marks | Soot below, frost on horizontal plates |
| 15 | Pale enamel and worn slate, narrow upper band | Red canyon dust |
| 16 | Blue-grey and brass, angular front mark | Broken dust along top edges in evening light |
