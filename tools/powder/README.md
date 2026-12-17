# Depth casters for the winter gallery

The album of chained wheels, sprung bodies and masked riders costs nearly a million triangles **again** in the gallery’s depth atlas at the heaviest queue. We keep every camera-facing triangle. Only the directional shadow uses a lighter casting. One vertex stream per rig carries the part index. Its depth shader transforms each point by its original joint and applies the same damage crease. Moving tools, steering and the sprung frame still cast at their live angles. Fine tread and seam shadows can differ by a texel. Close-up materials and visible treads use the original meshes.

Rebuild when changing the four donor meshes. Use a disposable checkout with imported assets and Godot 4.7.2. Run these commands from the project root with numpy and fast-simplification 0.2.0 available in the Python environment.

```sh
mkdir -p casts
godot --headless -s tools/powder/pieces.gd
python3 tools/powder/fold.py casts
godot --headless -s tools/powder/pack.gd
```

Keep only `src/regional/gallery/powder_casts.res` from this bake. The simplifier is a build tool and is not required at runtime.
