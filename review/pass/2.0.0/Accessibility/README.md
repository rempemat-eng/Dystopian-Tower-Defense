# Reading the line

[Settings](Settings.png) • [Standard view](Play-standard.png) • [Colour and bar cues](Play-safe.png) • [Held radio call](Subtitles.png)

The four images come from Godot at 1920 × 1080. Compare the two Tap street build frames at Play. Both have one post from each department on the same ground. The second switches on colour-blind cues and the largest text option, with the interface still at 100%.

## Player controls

- **Colour-blind cues** adds a punch count to each department. Count the bars on the cards and stage tags, even in greyscale. The plate still shows the crew glyph and the gold border still means a final upgrade. Clothing, worn paint and the road keep their original colours. The post-tag visibility setting still applies.
- **Text size** raises the target font size in two steps, up to about 15% and 30% where line height and available width allow. Small stage numerals, long labels and compact rows keep their fitted size. **Interface size** scales the in-game bars separately.
- **Screen shake** starts off. Turning it off in play immediately clears the impact kick on all world layers. Traffic motion and gun recoil remain visible. Camera movement for positioning the map is unaffected.
- **Story subtitles** defaults to **Timed**. Each illustrated radio page advances after 5.6 seconds. **Hold** waits for a click, Space, Enter or Right on each page, with the words still visible. **Off** keeps the normal pace and hides the dialogue. Esc still jumps to credits. The two illustrated sequences use the same controls. Written route notes stay in the Ledger. Gameplay never stops to wait for a caption.
- Settings persist from the title and from a shift. A player can change the display in the yard and quit without returning to the map first.

| Department | Bars | Base ink | Stencil contrast |
| --- | ---: | --- | ---: |
| Gunnery | 1 | Oxide | 5.90∶1 |
| Road gang | 2 | Ochre | 11.55∶1 |
| Salvage | 3 | Deep green | 5.67∶1 |
| Signals | 4 | Sky blue | 9.35∶1 |

The ratios compare the flat symbol and backing colours using linear luminance. Brightness at an antialiased edge or on a particular display can differ. A physical Mac and colour-vision user review are still useful.

## Verification

- `godot --headless -s test/legibility_test.gd` passed 38 checks, including reload from a temporary profile, toggling the camera during recoil, all four department markings, both radio sequences, manual advance, credits and live yard changes. The capture waits for the rising gun mounts and the initial placement hint to finish before freezing both views.
- `godot --headless -s test/menu_grid_test.gd` passed 799,058 checks over 2,088 layouts. This exercises all three text settings at 80%, 100% and 150% interface sizes in four windows, including Matt’s 3456 × 2168.
- The shield test covered 198 crew fittings and 8,019 projected views. The safer backing now reaches the far seam of the shield so the old stencil cannot peek out beside the larger on-screen colour mark at Play.
- HUD (2,178 checks), Profile (122), Scene (163) and Camera (317) also passed. These include a real Stovepipe kick with movement enabled, dragging during the kick and keeping old settings after migration.
- To reproduce the images, use the same legibility test with a rendered 1920 × 1080 window and supply an absolute output directory after `--`.
