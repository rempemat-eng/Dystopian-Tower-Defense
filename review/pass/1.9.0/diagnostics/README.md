# First visible draws and first damage

[09 · The long siphon](siphon.md) · [10 · First draw](draw.md) · [11 · Wind registry](registry.md) · [12 · Chain ferry](ferry.md)

These are draw **onsets**, measured separately from the hosted Mac runs. A headless replay followed the GOOD dispatch at High, Play 165%, 35° and 1920 × 1080 centred. It recorded when each material, vertex layout, batch type and shadow combination first entered the camera frustum. The sampling interval is 0.1 s. The last wave runs from the first dispatch to the last vehicle, with the same 24.1–32.1 s comparison window as the Mac test.

## What changed

The [first preflight](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50136110385) started with vehicles already moving but often **outside** the camera. Loading a cab alone could leave its visible paint, exhaust and impact draws cold. Examples from the centre view follow. Times here are seconds into the midpoint comparison window.

- **The long siphon** first exposes its wash sheet and seven spray jets at +6.4 s. Those are local map effects even when the foreman casts no spells. The towing lines can enter at +6.8 s.
- **First draw** exposes the two regional cab layouts at +0.3 s, stack heat at +0.7 s, the hanging armour panel at +1.4 s and gallery flash at +3.7 s. These are close to the early hosted draw stalls at +0.30, +0.64, +1.48 and +3.57 s.
- **Wind registry** brings several new draws into view in the first second, including regional paint, the Auger's spoil, exhaust and a Road boss with factory paint.
- **Chain ferry** opens with a populated view. Its first new material in the midpoint window is the loose armour panel on a damaged Runner.

The [revised preflight](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50137091704) uses the two paint layouts, real light and shadow settings, exhaust, water, spray and damage draws before combat. The survey tracks shader resource IDs, so it can distinguish one shared shader from a new one for each cab. It cannot see backend pipeline compilation directly. The timing matches support a first-draw diagnosis. They do not establish the cause of every outlier.

## What the complete finale adds

Each stop used one shared regional enamel shader (`runtime#253703869`) across its cabs. Wind registry's other generated shader is blowing salt. All four locations showed the placement material at 0.0 s after the intervening waves were simulated without rendering. A normal player will have seen it during a previous purchase.

Stop | Additional first visible signatures in the finale, seconds from dispatch | GOOD reserve
---|---|---:
09 | Glider shadow 12.6, wing paint 14.9, Auger spoil 22.3 | 16
10 | Glider shadow 11.5, wing paint 13.9, Auger spoil 33.3, factory cab paint 38.3 | 14
11 | Glider shadow 16.5, wing paint 18.8 | 16
12 | Pile head placement 0.0, gun flash 5.6, working lines 14.6 | 15

The wing paints use an existing program with cast shadows disabled. First draw also shows why an eight-second window alone cannot assess a full dispatch. The last two signatures appeared after the timed window ended.

## First damage on a donor

Seventeen bodies, including the Breaker, Auger and each part of Last draw, lacked a stored hinge. A first dent could read the mesh and scan 34,698–141,660 vertices during combat. Those 17 sockets now use the **exact same vertex** as the old search. The Breaker uses its pressed wheel arch mesh and detached tanks retain their own sockets. No triangles, shadow casters or animations were removed.

In a separate headless Linux check, the median call to attach the first loose plate over those 17 bodies cost **0.034 ms** with the baked positions and **23.895 ms** with the lookup deliberately cleared immediately afterwards. These are individual CPU operations on a shared worker, not Mac frame times. The regular profile test also checks the hinge positions against the geometric search across 41 assembly paths including regional skins, loose loads and shared donors.

## Reading and reproducing the sweep

A visible bounding box is a candidate draw. Another surface may hide it. This sweep excludes canvas items, shadow-only visibility outside the camera and pipeline variants chosen by the driver. A new signature can reappear in another window without a fresh compile. `std` gives the standard material's shading mode, transparency, culling and vertex tint as Godot enum numbers. `body` carries positions, normals, tangents and colours. `UV pair` adds both texture channels. `indexed body` includes the second UV and indices. `water` is indexed positions plus UV. `runtime` names generated shader source by hash.

The mounted data comes from `1521105d`. To reproduce that historical layout after cutover, mount the source and overlay from that revision, then copy the current `tools/highwatch` into the stage. Use an imported checkout with Godot 4.7.2. The tool reads the existing import cache and runs each stop in a fresh process. The destination must be outside the checkout.

```sh
godot --headless -s test/frontier/line/profiles_test.gd -- emit-hinges
stage=$(mktemp -d)/field
python3 tools/film/field.py --local "$stage"
cp -R tools/highwatch "$stage/tools/"
for site in siphon draw registry ferry
do
    godot --path "$stage" --headless --resolution 1920x1080 -s tools/highwatch/frustum.gd -- "$site"
done
```

The first number in each `NEW` row is tenths of a second after the current `SCAN` start. `SHADER` counts distinct material programs seen for that source. `CLOSED` requires the reference dispatch to win the finale.
