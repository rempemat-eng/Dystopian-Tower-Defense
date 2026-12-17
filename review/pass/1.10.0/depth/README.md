# The winter gallery · one frozen pose

[Original shadows](Before.png) · [Joint shadows](Depth.png) · [All hosted timings](../High.md)

![Original and revised shadows at native scale](Shadow.png)

The inspection camera stays at Play 165%, High and 1920 × 1080. This is the paid order reconstructed at 30.9 seconds into wave 27 with eight posts and 22 moving vehicles. The simulation then stops. Both exposures are from that one pose. The left crop uses the visible meshes for both passes. The right uses the original visible meshes with a separate shadow draw for the moving chain tyres, cabs and machinery on 18 vehicles. The same live joint transforms and damage creases drive both meshes. Sub-texel shadow details can differ.

| Shadow pass | Calls | Primitives |
|---|---:|---:|
| Original | 995 | 2,580,271 |
| Joint castings | 865 | 1,943,967 |

3,014 of 2,073,600 pixels (0.145%) changed by more than five levels in any channel. The same full-resolution colour meshes draw at every zoom. The figures in this comparison are a single frozen Linux OpenGL frame. Only the paired hosted Mac runs count towards admission.

[Baking the depth mesh](../../../../tools/powder/)
