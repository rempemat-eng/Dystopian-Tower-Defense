# Main 06 · Union watches

[21 posts and 63 builds](../roster/Crews.png) · [51 field cards, examples](guide/) · [Crew training](trees/) · [Before and after balance](Balance.md) · [Campaign grid](../logic/)

The first four crews and all signed orders stay intact. The new posts become optional at their respective stops. Swap one into an existing slot with **R**. Q and E spend scrap on a single field refit path. Training follows the crew between shifts. All paid tiers on the selected training path apply together, regardless of which field refit you take. A 24-star line pays two extra stamps so completing every duty and challenge covers all 126 nodes. Existing saves receive the bonus from their records.

|Post|Arrival|Use|Refits|
|---|---|---|---|
|20 · [Blade crew](guide/BladeCrew.png) · 116 scrap|05 · Ropewalk. Quarry hands follow the cart trains to the lock.|Set the boom at the verge. During the 0.53 s wind-up the truck has to stay within 3.36 m. A miss costs a cycle. The blade takes three plates or hits a bare cab for 92. It cannot reach aircraft or the upper span.|Twin kerf cuts five plates. Through cut hits the cab as the last plate falls. Long bar reaches another 0.55 m and drops in 0.34 s. Back stroke clips one neighbour within 1.2 m.|
|21 · [Gun nest](guide/GunNest.png) · 96 scrap|02 · Limekiln Cut. Two grades bring light cabs to the weighbridge together.|Three hands take one vehicle each. A lone truck gets only one hand. Plate deflects the light hits. Ratchet is still the better solo pursuit crew.|Fourth chair and Full gallery add a fourth and fifth operator. The last refit covers Gliders. Long shift keeps three heavier seats. At Night relief every third hit per hand can take one plate.|

## Paid alternatives

One full shift per row. Each cell is water left / spare scrap. No training. Each shift buys both upgrades on the indicated side, using only the crews unlocked on arrival. The [runner](../../test/frontier/line/extra_runs.gd) takes the map ID, mode 0–2 and path 0–1. These are scripted checks and they do not model first-time play.

|Stop|Mode|Path|1|2|3|4|5|6|7|8|9|10|Result|
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| Limekiln Cut | Relief | Q | 20/92 | 20/225 | 20/212 | 20/209 | 19/249 | 18/220 | 17/284 | 16/252 | 13/90 | 10/61 | won |
| Limekiln Cut | Relief | E | 20/92 | 20/225 | 20/212 | 20/209 | 19/249 | 18/220 | 17/284 | 16/252 | 13/90 | 11/66 | won |
| Limekiln Cut | Standard | Q | 20/92 | 20/219 | 20/206 | 20/203 | 18/243 | 17/214 | 16/278 | 15/228 | 12/66 | 9/61 | won |
| Limekiln Cut | Standard | E | 20/92 | 20/219 | 20/206 | 20/203 | 18/243 | 17/214 | 16/278 | 15/228 | 12/66 | 9/79 | won |
| Limekiln Cut | Drought | Q | 15/92 | 15/237 | 15/242 | 15/257 | 14/212 | 13/294 | 12/388 | 11/362 | 8/124 | 6/159 | won |
| Limekiln Cut | Drought | E | 15/92 | 15/237 | 15/242 | 15/257 | 14/212 | 13/294 | 12/388 | 11/362 | 8/124 | 6/135 | won |
| Ropewalk | Relief | Q | 17/109 | 17/190 | 17/187 | 17/201 | 17/322 | 17/265 | 17/289 | 17/263 | 17/236 | 17/17 | won |
| Ropewalk | Relief | E | 17/109 | 17/190 | 17/187 | 17/201 | 17/322 | 17/265 | 17/289 | 17/263 | 17/236 | 17/17 | won |
| Ropewalk | Standard | Q | 20/116 | 17/190 | 17/187 | 17/201 | 17/340 | 17/265 | 17/289 | 17/263 | 17/236 | 17/17 | won |
| Ropewalk | Standard | E | 20/116 | 17/190 | 17/187 | 17/201 | 17/340 | 17/265 | 17/289 | 17/263 | 17/236 | 17/17 | won |
| Ropewalk | Drought | Q | 15/116 | 15/215 | 15/230 | 15/262 | 15/271 | 15/197 | 15/288 | 15/281 | 15/246 | 14/16 | won |
| Ropewalk | Drought | E | 15/116 | 15/215 | 15/230 | 15/262 | 15/271 | 15/197 | 15/288 | 15/281 | 15/246 | 14/16 | won |

**Limits.** The nest cannot replace the first blast position in the Gravel chute opening. Those runs lost by wave 5 on Standard. It earns a place at the merge behind a working defence. The scripted Drought pilot still carries excess scrap there. At Ropewalk the two saw paths give identical final reserves on this order, even though their damage totals differ. A separate test exercises plate removal, flying and elevated targets, misses, sweep contacts and seat independence. The scripted results establish viability, not parity or a human playtest.

## On the road · 35° Play

|Shift|Before placement|After placement|In traffic|
|---|---|---|---|
|Limekiln Cut · Night freight · Drought|[Empty](action/Nest-Before.png)|[Staffed](action/Nest-After.png)|[Crossfire at the merge](action/Nest-Play.png)|
|Ropewalk · Line under load · Standard|[Empty](action/Blade-Before.png)|[Staffed](action/Blade-After.png)|[Spool](action/Blade-Spool.png) · [Contact](action/Blade-Play.png) · [Lift](action/Blade-Lift.png)|
