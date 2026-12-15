# Ropewalk · Lock keeper

Standard, High, 35°. The Tail race order is 30.05 seconds into dispatch ten with 11 water and 93 scrap. Seven ground vehicles are on the west approach, one occupies the crossing and one is on the east road. Posts 6 and 4 fired in the last 50 ms. The sky lane is separate.

| Lens | With instruments | Clear |
|---|---|---|
| Fit | [Whole lock](Fit-HUD.png) | [Fit](Fit-Clear.png) |
| NW | [West queue](NW-HUD.png) | [NW](NW-Clear.png) |
| NE | [Upper ropes and receiving apron](NE-HUD.png) | [NE](NE-Clear.png) |
| SW | [Towpath and winch shed](SW-HUD.png) | [SW](SW-Clear.png) |
| SE | [Lower landing and east bend](SE-HUD.png) | [SE](SE-Clear.png) |

Each PNG is a native 1920 × 1080 render from the standalone game. The four Play views stay at 165%. Read in 120-pixel cells from A1 at the upper left to I16 at the lower right. [Frame.json](Frame.json) records the crew and vehicle cells, checksums and camera footprints. [Field notes and balance](../../frontier/canal/)

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/canal/play.gd -- /tmp/canal --grid 4 10 1803
python3 -B test/frontier/verify_grid.py /tmp/canal
```
