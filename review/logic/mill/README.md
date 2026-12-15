# Rag mill · Last impression

Standard, High, 35°. On the final whistle the Late cover order trades the gate Ratchet for a Road comb and a second recovery position. At 45.20 seconds, four road users are on the returns, three on the upper freight court and two on the common road. Ratchet 1 fired in the last 50 ms. The east tank holds 13 water and the crew has 298 scrap.

| Lens | With instruments | Clear |
|---|---|---|
| Fit | [Whole yard](Fit-HUD.png) | [Fit](Fit-Clear.png) |
| NW | [Upper court and blinds](NW-HUD.png) | [NW](NW-Clear.png) |
| NE | [Freight approach and tank](NE-HUD.png) | [NE](NE-Clear.png) |
| SW | [Rag shed and reel stores](SW-HUD.png) | [SW](SW-Clear.png) |
| SE | [Double return and merge](SE-HUD.png) | [SE](SE-Clear.png) |

Every PNG is a native 1920 × 1080 capture from the standalone game. The four corner views use 165% Play. Read 120-pixel cells from A1 at the upper left to I16 at the lower right. The unexposed drays retain canvas after passing the blinds. [Frame.json](Frame.json) contains actor cells, camera bounds and checksums. [Orders and clearance tests](../../frontier/mill/)

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/mill/play.gd -- /tmp/mill --grid 3 10 2712
python3 -B test/frontier/verify_grid.py /tmp/mill
```
