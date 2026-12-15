# Deadwater Pass · grid check 01

[Northwest](NW-Clear.png) · [Northwest with HUD](NW-HUD.png) · [Southeast](SE-Clear.png) · [Southeast with HUD](SE-HUD.png) · [Original frame record](../../logic/deadwater/Frame.json)

Wave 9, Dust ceiling. Standard tilt, 165% Play, tick 3804. Each cell covers 120 × 120 native pixels. Letters run down the image, numbers across.

| Cells | What the original frame showed | Change |
| --- | --- | --- |
| NW C7, D3–4, H10, G15–16 · SE F4–5, E13–14 | Five striped arms across faint service tracks. Both views show the same lift-pump arm. | Removed all five arms and their placement exclusions. Darker compacted gravel and worn wheel paths mark the approaches to the bore, weigh office, repair bay, lift pumps and mill. The routes remain reserved for access. |
| SE D4 | Crew 4 fired at vehicle 371. At 0.15 s into its 0.42 s flight the Stovepipe shot projected from (427, 406) to (417, 393). Its white tip and straight tail resembled a fixed lever. | A small tapered streak follows the flight direction. The broken wake curves through previous positions. |
| NW G14 · SE E4 | Oil at road sample 218 overlapped the broken lip of an asphalt repair. The combined silhouette looked like a figure. | Repairs cover the stain. Remaining oil spreads sideways with less contrast. |
| NW D11–E12 | Glider 394 was airborne. Its centre projected 191 px above its ground point, but the still gave little sense of height. | The Glider banks as it turns, levels out at the deck, and casts a wing shadow closer to the aircraft along the local sun bearing. |
| NW A1–16 · SE I1–16 | Broad rock faces lost surface detail along the rim. | Irregular beds and cross joints wrap the sandstone faces and hold their position as the camera tilts. |
| SE H6 | The 06 lid marked one end of the buried pressure main. Its mate stood across the road. | Both crossings now have paired shutoff wheels and bolted collars turning down into the ground. The southern valves moved back about a quarter metre for shoulder clearance. |

The geometry tests check the two stretches of asphalt, the six service approaches, and a minimum 1.45 m from each road centreline to raised valve hardware. The effects test checks the curved wake and clamps it at launch.

The action is unchanged. Both replays have the same state hash, `7bbcd39684e408b75c5ffa83132bddb86256fbd8baaca085922d6949d2ce426e`, with 26 vehicles and 12 water. The camera and output resolution match the grid. These frames isolate the road and grid fixes, before the crew paint and receiving stands. The original forty inspection images remain in place.

## Check by cell

Each link opens the original on the left and the fix on the right. The four-pixel gutter is the only added material. [The crop tool](../../../test/grid_pairs.gd) reloads each saved pair and checks both halves against their 1920 × 1080 sources. Open at actual size to inspect the surface detail.

| Finding | Native pairs |
| --- | --- |
| Stray booms | [NW C7](NW-B6-D8.png) · [NW D3–4](NW-C2-E5.png) · [NW H10](NW-G9-I11.png) · [NW G15–16](NW-F14-H16.png) · [SE F4–5](SE-E3-G6.png) · [SE E13–14](SE-D12-F15.png) |
| Apparent post | [SE D4, at the east edge of the box](SE-C3-E5.png) |
| Apparent pedestrian | [NW G14, on the left of the centre stripe](NW-F13-H15.png) |
| Altitude | [NW D11–E12, including the shadow on the far side of the road](NW-D10-G13.png) |
| Rock faces | [North rim](NW-A3-A6.png) · [South rim](SE-I11-I14.png) |
| Buried main | [SE H6, below the queue](SE-G5-I7.png) |

![Stain beside the centre stripe and the approach to the lift pump](NW-F13-H15.png)

![Shutoff wheel at the buried main](SE-G5-I7.png)

```sh
godot --headless -s test/grid_pairs.gd -- deadwater pass NW:B6-D8 NW:C2-E5 NW:G9-I11 NW:F14-H16 SE:E3-G6 SE:D12-F15 SE:C3-E5 NW:F13-H15 NW:D10-G13 NW:A3-A6 SE:I11-I14 SE:G5-I7
```
