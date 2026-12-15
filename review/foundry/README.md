# Foundry · matching the reference

### Pitch pot · first lighting test

| Concept | Engine, rim samples only | Engine, panel samples and bounce |
|---|---|---|
| ![Original study](00-Reference.png) | ![First bake](01-Trim.png) | ![Revised bake](02-Panel.png) |

Open an image for the native pixels. The two right columns use the Godot crew mesh with the real world shader, sky bake, joints and shadow system on a neutral test floor. The left is the offline reference from the previous review. These are comparison renders. The scale figure belongs to the concept only. The camera is 29° above ground and 25° around the post. One source metre occupies 142 pixels in all three.

The first bake measured a cylinder at its trim bands. A dark seam spread across the whole tank. Sampling inside the panel and adding a warm return to the material allowed the front hose and enamel to separate. The brightest faces still look less softly lit than the offline reference. The hard outer edge of the cast shadow and the lighter concrete chips give away the real-time image.

| Matched equipment pixels | Median luma / 255 | Darkest tenth cutoff | Mean RGB under 20 |
|---|---:|---:|---:|
| Offline | 70.4 | 25.3 | 6.4% |
| First bake | 54.3 | 0.0 | 30.4% |
| Revised | 74.6 | 28.3 | 4.0% |

The mask covers 150,228 aligned pixels of the equipment. It excludes the figure and background. These figures help diagnose crushed black areas. Similar numbers alone cannot establish a visual match or readability at Play.
