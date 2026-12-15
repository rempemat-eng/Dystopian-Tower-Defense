# Ropewalk · Duty

Every cell shows **water / scrap** at the end of the dispatch. The last numeric columns count carts cut and simulated seconds at 1×, rounded to the nearest second. The runner checks for a stranded transfer after 180 seconds per dispatch, audits the scrap ledger every dispatch and fails if a passive Standard or Drought control wins.

| Mode | Active clears | Passive clears | Water in active clears |
|---|---:|---:|---|
| Relief | 4 / 5 | 0 / 5 | 12, 13, 16, 13 |
| Standard | 4 / 5 | 0 / 5 | 8, 8, 16, 9 |
| Drought | 2 / 5 | 0 / 5 | 6, 4 |

**A** collects loose loads every 0.2 seconds, uses the capstan on the first loose load in reach and spills on a boss warning. **P** leaves traffic alone, including between-wave cleanup. Both follow the same buying order at each break. Neither buys water, sells or uses mid-wave purchases. The final receipt includes scrap paid out after the last chance to spend it. Each order hires the new crew so these runs compare the two cable heads and the timing of support, without establishing whether the gang is essential.

* **Bollards** takes Slack rope, upgrades the starter first, then brings Stovepipe to the approach.
* **Empty return** uses both cable heads on one shaft, adds the Bottle rack west and covers the landing with Long sight.
* **East watch** upgrades the east Ratchet first, puts Long sight at the bend and adds Stovepipe on the landing.
* **Yard shift** tries Side deck and Slack rope on the west with a second Long sight branch. Its weakness is the dredger. Too much of its damage depends on having a second target in line.
* **Tail race** saves the starter upgrades for last. Most of its fire is concentrated around the final bend, after the table has released its load.

## Limits

The buying-only Tail race holds seven water going into the last Relief dispatch and fails there. The other four Relief controls run dry by the fifth dispatch. Every passive Standard order runs dry on four and every passive Drought order on two. That common early cliff on hard duty deserves another look with first-time players.

Drought rewards early investment on the exit bank. Both of the Drought clears use Twin sheave, leaving less evidence for Slack rope on hard duty. All active scripts can deny the dredger its loose load more reliably than a human. The theft and brake interactions are tested separately. A west-heavy defence clears traffic before it crosses, shortening the shift considerably. On Standard the same book lasts 421 seconds for Bollards and 746 for Tail race. The second Bowser on Drought also supplies more salvage when stopped, which helps explain the substantial late receipts.

Reproduce with `godot --headless -s test/frontier/canal/balance.gd`. Append `-- 1A4` to replay just the Standard order used in the grid frames.

## Relief

| Run | Order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Carts | Seconds |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---:|---:|
| 0A0 | Bollards | 17/100 | 14/164 | 14/158 | 12/205 | 12/349 | 12/283 | 12/222 | 12/304 | 12/292 | 12/165 | won | 33 | 373 |
| 0A1 | Empty return | 17/100 | 13/167 | 13/254 | 13/281 | 13/333 | 13/184 | 13/399 | 13/174 | 13/258 | 13/225 | won | 64 | 380 |
| 0A2 | East watch | 17/100 | 17/171 | 17/162 | 17/244 | 17/246 | 17/252 | 17/250 | 17/302 | 17/376 | 16/207 | won | 61 | 559 |
| 0A3 | Yard shift | 17/100 | 14/164 | 14/158 | 14/244 | 14/251 | 14/278 | 14/292 | 14/241 | 14/310 | 0/312 | lost | 33 | 360 |
| 0A4 | Tail race | 17/100 | 13/167 | 13/254 | 13/231 | 13/388 | 13/279 | 13/379 | 13/206 | 13/295 | 13/176 | won | 64 | 715 |
| 0P0 | Bollards | 17/52 | 11/97 | 8/105 | 0/87 | — | — | — | — | — | — | lost | 12 | 164 |
| 0P1 | Empty return | 17/52 | 11/97 | 10/108 | 5/108 | 0/61 | — | — | — | — | — | lost | 29 | 228 |
| 0P2 | East watch | 17/52 | 11/97 | 8/99 | 2/95 | 0/97 | — | — | — | — | — | lost | 24 | 232 |
| 0P3 | Yard shift | 17/52 | 11/97 | 8/105 | 0/67 | — | — | — | — | — | — | lost | 12 | 158 |
| 0P4 | Tail race | 17/52 | 14/115 | 13/126 | 9/115 | 8/125 | 8/108 | 8/136 | 8/247 | 7/229 | 0/141 | lost | 61 | 708 |

## Standard

| Run | Order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Carts | Seconds |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---:|---:|
| 1A0 | Bollards | 20/107 | 14/164 | 14/158 | 11/177 | 8/303 | 8/237 | 8/291 | 8/258 | 8/247 | 8/190 | won | 33 | 421 |
| 1A1 | Empty return | 20/107 | 14/172 | 14/154 | 13/279 | 12/324 | 11/318 | 9/369 | 9/231 | 8/381 | 8/195 | won | 64 | 446 |
| 1A2 | East watch | 20/107 | 17/171 | 17/162 | 17/244 | 17/246 | 17/252 | 17/250 | 17/302 | 17/376 | 16/207 | won | 61 | 621 |
| 1A3 | Yard shift | 20/107 | 17/171 | 14/158 | 14/244 | 14/251 | 14/278 | 11/274 | 11/223 | 11/293 | 0/295 | lost | 33 | 388 |
| 1A4 | Tail race | 20/107 | 14/172 | 14/154 | 14/236 | 14/393 | 14/284 | 14/219 | 13/209 | 11/294 | 9/171 | won | 64 | 746 |
| 1P0 | Bollards | 17/52 | 9/95 | 1/70 | 0/23 | — | — | — | — | — | — | lost | 12 | 160 |
| 1P1 | Empty return | 17/52 | 9/95 | 1/84 | 0/28 | — | — | — | — | — | — | lost | 19 | 170 |
| 1P2 | East watch | 17/52 | 9/95 | 6/79 | 0/29 | — | — | — | — | — | — | lost | 16 | 212 |
| 1P3 | Yard shift | 17/52 | 9/95 | 3/72 | 0/25 | — | — | — | — | — | — | lost | 11 | 167 |
| 1P4 | Tail race | 17/52 | 9/95 | 1/84 | 0/19 | — | — | — | — | — | — | lost | 19 | 170 |

## Drought

| Run | Order | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Carts | Seconds |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---:|---:|
| 2A0 | Bollards | 15/107 | 6/164 | 6/176 | 3/225 | 0/290 | — | — | — | — | — | lost | 17 | 210 |
| 2A1 | Empty return | 15/107 | 9/178 | 6/160 | 2/285 | 1/348 | 1/217 | 0/231 | — | — | — | lost | 46 | 318 |
| 2A2 | East watch | 15/107 | 9/182 | 9/191 | 9/291 | 9/311 | 9/248 | 9/236 | 9/256 | 8/336 | 6/360 | won | 61 | 683 |
| 2A3 | Yard shift | 15/107 | 9/182 | 9/194 | 9/298 | 9/323 | 9/263 | 6/288 | 6/351 | 6/290 | 0/201 | lost | 33 | 411 |
| 2A4 | Tail race | 15/107 | 9/178 | 9/178 | 9/278 | 9/298 | 9/247 | 9/315 | 8/323 | 6/426 | 4/258 | won | 64 | 815 |
| 2P0 | Bollards | 12/52 | 0/56 | — | — | — | — | — | — | — | — | lost | 5 | 95 |
| 2P1 | Empty return | 12/52 | 0/56 | — | — | — | — | — | — | — | — | lost | 5 | 95 |
| 2P2 | East watch | 12/52 | 0/56 | — | — | — | — | — | — | — | — | lost | 5 | 95 |
| 2P3 | Yard shift | 12/52 | 0/56 | — | — | — | — | — | — | — | — | lost | 5 | 95 |
| 2P4 | Tail race | 12/52 | 0/56 | — | — | — | — | — | — | — | — | lost | 5 | 95 |
