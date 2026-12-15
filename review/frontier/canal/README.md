# Ropewalk · Lock 05

**A five-dispatch Standard pilot.** The Union's rope makers have kept the old canal's side-running transfer table working. The Board brings trains of empty water carts down the towpath before the public draw. Stop them reaching the east tank. An empty tank ends the shift.

[Whole stop](Ropewalk.png) · [Transfer table at Play](Transfer.png)

![The west approach, dry lock and east tank](Ropewalk.png)

## Try the crossing

From the repository root run `godot -s test/frontier/canal/play.gd`. This uses the common inland trial harness and the game's existing simulation. It opens a separate session. It has no campaign entry, profile, records or Continue.

The road ends at the west apron. The table carries one vehicle or articulated train sideways across the old lock, then returns empty. The queue cannot board until the last axle has cleared and the table is back. A broken Bowser on the table goes to the nearer bank.

* Put **6 · Line gang** on the west approach. Press **Space** to dispatch. A chain tractor carries two armoured water carts. Its total draw is five water, one for the cab and two per cart. Eight plates protect the train. A cable stroke unpins one cart, removes up to four plates and drops a recoverable load. One crew can work a tractor at a time. Against an ordinary Buggy the gang has no useful target.
* Pick a light cart up for **18 scrap** or leave it to slow the queue. Passing light traffic can increase its price. A Bowser can crush it.
* Press **F** once per dispatch. With a loose load near the west apron, the capstan hauls it up for up to 12 extra scrap. Otherwise the brake holds the next loaded crossing for 3.5 seconds. The button states which order will run.
* Select the gang and press **Q** for **Slack rope**. The cable slows the tractor and shields its dropped cart against one crush. **Last trolley** holds the tractor at the west bollards for another crossing. **E** chooses **Twin sheave** instead. Its second drum drops both carts. **Empty return** collects one nearby loose load as the deck returns.

![The transfer sled on the old lock bed](Transfer.png)

## Measured pilot runs

Water / scrap at the end of each dispatch. The two active orders put a Line gang on the west queue and a second Ratchet on the east bank. They use the same upgrade and recovery priorities to compare the forks. The control leaves the free gate crew alone.

| Order | Towpath toll | Two brass seals | Empty drums | Return stroke | The morning draw |
|---|---|---|---|---|---|
| Gate only | 11 / 196 | Lost · 0 / 200 | — | — | — |
| Last trolley | 20 / 107 | 14 / 164 | 14 / 143 | 6 / 187 | 6 / 174 |
| Empty return | 20 / 107 | 14 / 164 | 14 / 197 | 14 / 298 | 14 / 332 |

Run `godot --headless -s test/frontier/canal/pilot_test.gd -- --balance` to repeat the probes. The script checks 70 conditions including the moving deck, the reservation behind it, loss of a loaded tractor, both upgrades and repeated salvage orders.

**Open questions.** The first brake design held the tractor too late, outside the approach crew's range. Moving it to the bollards raised the first result from three to six water. Twin sheave still saves more water and earns much more scrap, so the brake needs a stronger use case before campaign balance. The pilot uses Buggy, Bowser and chain tractor traffic only. Detached loads reuse the regular road wreck, and cart handoff at the table is immediate. The ten-dispatch book, lock dredger, difficulty variants, account integration and independent grid review remain outside this prototype.
