# Bringing a route book through Tap street

A clear of Chain ferry opens Filter beds. Clearing Filter beds opens Snow gallery and issues the Bore gun. It can return to earlier stops in a six-slot loadout. Kilometre zero and Tap street add no extra crew. The last two orders ask the player to reuse the kit against a split approach and a train with three separately breakable sections.

**Existing players.** A new edition-eight book goes to `user://main-06-v8.cfg` on the first saved change. Before that, Dustline reads the earlier twelve-stop book `main-06-v7.cfg`, or the eight-stop `main-06.cfg` if no edition-seven record exists. The previous file stays untouched. Opening an unfamiliar newer book or detecting an externally changed record blocks saving. Backups and interrupted writes retain the existing recovery checks.

**Stamps and replay.** A fresh Campaign star pays two stamps. Replaying pays only an improvement. The 12-stop migration fixture holds previous unlocks, paid crew ranks, settings, a Quay runner loadout, a Challenge clear, an Infinite record and the existing stamp balance. It replays Chain ferry, issues and trains the Bore gun, then reloads after each remaining clear. The final Challenge pays once. Infinite pays at waves 5, 10 and 15, with wave 20 raising the record only.

**The last shift.** The first successful Campaign receipt at Tap street banks the score before the [ending](ending/README.md). The gameplay clock and traffic sound pause. Escape goes to credits, and one further press goes back to Victory. Keep going resumes the same defence in Infinite. A replay, a Challenge win or another settlement notification cannot grant another first clear.

| Test | Scope |
|---|---|
| `test/frontier/line/return_book_test.gd` | Real disk round trips through isolated paths, recovery from legacy saves, no duplicate rewards, full refund and reset, earlier-file checksums, zoom and Continue through stop 16. |
| `test/frontier/line/return_route_test.gd` | Actual controller and buttons from The thaw line through Tap street, field cards, first placement, end-of-dispatch handover, input on the closing panels, Victory, route and title. |
| `test/frontier/line/route_test.gd` | All sixteen stops, dispatch text, locked contracts, pause and retry, contract selection, replay and Infinite loss after banking. |

Each script runs with `godot --headless -s` and the path above. The handover tests advance to the final dispatch directly. The [paid shifts](Balance.md) are independent full simulations from wave one.
