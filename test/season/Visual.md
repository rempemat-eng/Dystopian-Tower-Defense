# Detached field desk

Run from the isolated project **after mounting the same grey tree and applying the same siege patch as the reference simulation**. The four new stops, their models and the field desk stay outside the released eight-stop campaign. They do not load or write player progress.

* `godot --headless -s test/season/visual_test.gd` enters each stop, starts GOOD’s first dispatch, displays the opening seconds through the crew and scenery controllers, checks for traffic and posts and returns to the selector. This verifies script wiring. Headless mode measures no graphics.
* `godot -s test/season/route.gd` opens the detached desk. Select 1–4. Crew and upgrade controls match the campaign. Use U to step up, Q or E at the fork, then U again. Pause and choose Leave to return.
* `godot -s test/season/route.gd -- ferry /tmp/field-view 5 25 8 0` captures wave 5 at 25 seconds around (8, 0) at 1920×1080 in Fit and Play, with a matching clear frame. Use siphon, draw, registry or ferry and change the wave, time and focus as needed.
* `godot -s test/season/siege_frame.gd -- ferry /tmp/quay 7` records the first valid Quay runner discharge from wave 7 onwards. Use draw for the Wrecking ball.
* `godot -s test/season/route.gd -- draw bench smoke` checks the isolated geometry experiment. It compares stock and indexed static caster meshes. This short diagnostic cannot certify hardware or authorise a renderer change.
* The uncapped High comparison belongs to the separate highwatch harness. Re-run the original eight controls and all four displayed stops on the same physical Apple device. Hosted machines and CPU rendering remain diagnostic only.
