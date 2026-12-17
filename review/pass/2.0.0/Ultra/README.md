# Ultra Challenge · Route desk

Clear Tap street, then press **U** on the Regional Line. Each of the four sets lists four stops. Pick a stop to see its three restrictions before choosing a crew. **R** opens a separate six-slot roster. The first clear locks those six until the contract ends. The Campaign crew list stays intact.

| Native frame | What to check |
|---|---|
| [Regional Line](01-Route.png) | The Ultra button appears next to the two route pages after stop 16. |
| [Contract preview](02-Preview.png) | See the forbidden ground, fixed firing order and final escort before starting. |
| [Opening](03-Opening.png) | The placement wash leaves the closed ground around both public taps empty. The current restriction is on the road briefing. |
| [Saved contract](04-Checkpoint.png) | The reserve and the six crews travel on the receipt. The next encounter starts with fresh ground, 20 reserve and its own scrap. |
| [Ledger seal](05-Seal.png) | The score combines the three encounters. A replay can improve the best seal. It cannot issue another star or stamp. |

The pictures exercise the live controllers with an isolated book. The receipt fixture runs the opening Tap street escort with deployed Gun nests so the impact card uses live combat. It sets the reserve to 10, 11 and 12 and advances to the spent tail of each fourth wave. The resulting 33 tests the sum, not a difficulty target. See [the paid traffic tests](../Ultra.md) for actual play results.

## Save and training checks

- Edition nine reads the signed eight- and twelve-stop ledgers and the sixteen-stop edition-eight ledger. An earlier client keeps its own copy. The first signed action writes the migrated book to `main-06-v9.cfg`. Settings remain in the shared player profile.
- An unfinished contract stores its next encounter, the six distinct active crews and the sum of previous reserves. Loading rejects a missing crew, benched job, duplicate, impossible reserve, corrupt score or a seal from a locked line. The seal and a later unfinished replay can coexist.
- Leaving a yard preserves completed encounters. Defeat ends the attempt, clears that contract’s checkpoint and permits a new roster. Wave retry and Infinite continuation stay out of Ultra.
- A fresh complete line offers 96 Campaign stamps, 32 Challenge stamps and 48 Infinite stamps. The 22 crews have one capstone each. Buying all three ranks and one capstone on every crew costs 132 stamps. Nine spell fittings cost another nine. This leaves 35 stamps, so a player who skips some Infinite records can still complete Training. Legacy paid results retain their value.
- The cap test tried another capstone on each crew, swapped the chosen perk, took every Infinite record to 105, replayed all 16 Ultra contracts twice and reopened the resulting book. No duplicate payout. Refunding Training returned 141 stamps without touching the 16 seals.

## Repeat the inspection

Run `godot --headless -s test/frontier/line/ultra_book_test.gd` for migration and the training ceiling. The fixture runs 817 checks in private per-process files. Run `godot --headless -s test/frontier/line/ultra_route_test.gd` for both live controller types. The route test runs 112 checks headless and another five checks when saving the frames. It uses Deadwater Pass and Tap street to cover entry, the roster, all three encounters, a return through the route screen, a direct advance, the seal, a failed replay and a blocked wave retry.

For native frames, use a display with room for a 1920 × 1080 window.

```sh
godot --windowed --resolution 1920x1080 -s test/frontier/line/ultra_route_test.gd -- "$PWD/review/pass/2.0.0/Ultra"
```
