# Glider · what survives at Play

[In a live wave, NW E11–F12](../maps/deadwater/NW-HUD.png) · [Native crop](../maps/deadwater/Flight.png) · [Open the native plate](Pilot.png) · [Opposite quarters](Glider.png)

![Eight headings on Medium at 165 percent](Pilot.png)

Read across from flying right, turning by 45° towards the camera, to flying left and finally turning away. The top row uses Standard 35°, the middle Overhead 48°, the bottom Low 29°. Each panel is a 220 × 220 crop from the game at Play 165%, Medium, 1920 × 1080. These are posed heading tests.

The original inspection showed the wheels under a closed wing. The sail hid the pilot on the crossing. The seat and grips came forward together and twin spars now frame a clear panel. Look for a sand-coloured helmet above a rust-orange coat, with both hands under the leading edge. The rear fan still hides the pilot when flying straight away from the camera. The rear quarters are marginal, especially at Low tilt. At Play, goggles and fingers are too small to resolve.

## Check against an empty helmet position

For each pose the test takes a second exposure with just the head assembly hidden. It counts pixels whose strongest channel differs by over 6.5%. This measures occlusion. It cannot tell whether a player recognises a face. The plate shows only the full model. Nothing is sharpened or enlarged.

| Tilt | Right | ↘ | Towards camera | ↙ | Left | ↖ | Away | ↗ |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Standard | 20 | 21 | 22 | 21 | 22 | 9 | 0 | 3 |
| Overhead | 21 | 21 | 19 | 23 | 22 | 11 | 0 | 11 |
| Low | 22 | 16 | 19 | 18 | 21 | 6 | 0 | 2 |

Run `godot --windowed --resolution 1920x1080 --audio-driver Dummy -s test/dry_road/pilot_proof.gd -- /tmp/pilot`. The five side and approach bearings must each expose at least twelve changed pixels at all three tilts. The seat change leaves the outside length, span and altitude unchanged.
