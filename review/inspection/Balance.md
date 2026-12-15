# Main 06 · Balance ledger

[Wave ledger and run totals (CSV)](Balance.csv) · 120 scripted runs · 1,098 waves played

Each stop has six active orders and four passive ones. The same ten orders run on every difficulty with stock fittings. The clear rates describe these strategies. Human play may differ.

## Clear rates

Each mode shows **active clears out of six** followed by **passive clears out of four**. Water and spare scrap are medians across active Standard wins. Salvage is the share of scrap that came from wrecks across those wins. The total includes opening stock and excludes sale refunds.

| Stop | Relief | Standard | Drought | Water | Spare scrap | Salvage |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Deadwater Pass | 6/6 · 2/4 | 6/6 · 0/4 | 4/6 · 0/4 | 11 | 53.5 | 36.2% |
| Limekiln Cut | 6/6 · 2/4 | 6/6 · 0/4 | 3/6 · 0/4 | 7 | 57 | 38.6% |
| Salt Exchange | 6/6 · 2/4 | 6/6 · 0/4 | 4/6 · 0/4 | 10.5 | 48.5 | 35.9% |
| Low Tide Works | 6/6 · 1/4 | 6/6 · 0/4 | 3/6 · 0/4 | 13 | 50 | 35.0% |

## Reading a shift

- **Bold orders** make decisions during waves, including salvage, Spillway calls, local equipment, late purchases and depot repairs. Passive orders shop only between waves. Relief starts the road crew automatically. Salt’s freight guard can clear loose loads even on passive orders.
- **Every order uses local crews.** A signed-out crew may stay unused. The gate Ratchet starts on the road even without a slot.
- Each wave cell gives **water / scrap** at the end of that wave, after any clear bonus and collections. A loss includes the last partial wave. A dash marks a wave the run never reached. Stars show the final rating.
- **Paid** is water spent on the Spillway. **Leaked** is water actually lost to vehicles, capped at the amount remaining. **Fixed** is water bought back at the depot. Opening water − paid − leaked + fixed gives the final reserve.
- Relief and Standard start with 20 water, Drought with 15. Relief gives one free spill per run. Every order starts with 160 scrap. Each repair restores one water and costs 80, then 125, then 180 scrap.
- The CSV has one row per wave played. Run totals appear once on the final row of each order. It also records wave names, vehicles that reached the depot, elapsed time, final crews, unfilled orders and every scrap source. Challenge runs are separate.

## 01 · Deadwater Pass

At the Pass, six local crews compete for five slots. Air and Plate sold the gate Ratchet and assigned Cloudburst to cover the two approaches. Glass and Yard cleared Standard without Stovepipe. Passive orders fell in waves 5–8.

Across the six active Standard runs, vehicles got through in **3** of 18 waves in the middle stretch (5–7) and **6** of 18 in the last stretch (8–10). Tow (4 water), Air (6 water), Sun (3 water) and Plate (8 water) cleared Drought.

| Order | Crew slots in dock order | Crews at the end of Standard |
| --- | --- | --- |
| **Tow** | Tow hook, Ratchet, Stovepipe, Road comb, Long sight | Ratchet ×2, Tow hook ×2, Stovepipe ×2 |
| **Air** | Long sight, Stovepipe, Cloudburst, Road comb, Ratchet | Long sight ×2, Stovepipe, Cloudburst, Road comb |
| **Glass** | Long sight, Ratchet, Road comb, Stovepipe, Tow hook | Ratchet ×2, Long sight ×3, Road comb ×2 |
| **Yard** | Tow hook, Ratchet, Long sight, Road comb, Stovepipe | Ratchet ×2, Tow hook, Long sight ×3, Road comb |
| **Sun** | Road comb, Ratchet, Stovepipe, Long sight, Tow hook | Ratchet ×2, Road comb, Stovepipe, Long sight ×2 |
| **Plate** | Stovepipe, Long sight, Cloudburst, Tow hook, Ratchet | Stovepipe ×3, Long sight, Cloudburst, Tow hook |
| Legacy | Tow hook, Stovepipe, Ratchet, Road comb, Long sight | Ratchet ×2, Tow hook, Stovepipe |
| Foundry | Stovepipe, Ratchet, Road comb, Tow hook, Long sight | Ratchet, Stovepipe ×2 |
| Twin | Stovepipe, Ratchet, Long sight, Road comb, Tow hook | Ratchet ×2, Stovepipe |
| Broker | Tow hook, Stovepipe, Long sight, Ratchet, Road comb | Ratchet, Tow hook, Stovepipe |

### Deadwater Pass · Relief

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Tow** | 3★ | 20/120 | 20/184 | 20/195 | 20/257 | 20/205 | 20/245 | 19/235 | 18/301 | 17/79 | 18/42 | 4 | 0 | 2 |
| **Air** | 3★ | 20/63 | 20/185 | 20/190 | 20/246 | 20/251 | 19/312 | 18/280 | 17/262 | 16/113 | 17/67 | 5 | 0 | 2 |
| **Glass** | 3★ | 20/105 | 20/140 | 20/210 | 20/213 | 20/198 | 20/222 | 20/107 | 19/160 | 18/77 | 18/51 | 3 | 0 | 1 |
| **Yard** | 3★ | 20/120 | 20/207 | 20/207 | 20/254 | 20/194 | 20/297 | 20/254 | 19/248 | 18/179 | 19/33 | 3 | 0 | 2 |
| **Sun** | 3★ | 20/75 | 20/162 | 20/232 | 20/174 | 20/204 | 20/277 | 20/351 | 19/377 | 18/88 | 18/103 | 3 | 0 | 1 |
| **Plate** | 2★ | 20/135 | 20/166 | 20/211 | 20/185 | 20/168 | 19/177 | 18/85 | 17/33 | 16/102 | 16/26 | 5 | 0 | 1 |
| Legacy | Out W9 | 20/120 | 20/239 | 20/180 | 20/166 | 20/181 | 20/246 | 19/157 | 14/243 | 0/110 | — | 0 | 20 | 0 |
| Foundry | Out W10 | 20/155 | 20/177 | 20/197 | 20/160 | 20/179 | 20/201 | 20/289 | 20/292 | 20/216 | 0/220 | 0 | 20 | 0 |
| Twin | 2★ | 20/155 | 20/177 | 20/197 | 20/160 | 20/179 | 20/196 | 20/306 | 20/272 | 20/256 | 20/236 | 0 | 0 | 0 |
| Broker | 2★ | 20/120 | 20/141 | 20/211 | 20/233 | 20/266 | 20/256 | 20/230 | 20/303 | 17/211 | 17/363 | 0 | 3 | 0 |

### Deadwater Pass · Standard

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Tow** | 2★ | 20/120 | 20/199 | 20/204 | 20/269 | 19/199 | 18/238 | 17/353 | 16/321 | 13/101 | 11/16 | 6 | 5 | 2 |
| **Air** | 2★ | 20/63 | 20/203 | 20/208 | 20/264 | 19/257 | 16/326 | 13/314 | 12/302 | 11/132 | 12/50 | 6 | 4 | 2 |
| **Glass** | 2★ | 20/105 | 20/146 | 20/216 | 19/235 | 18/208 | 17/196 | 16/78 | 15/116 | 7/84 | 7/60 | 6 | 8 | 1 |
| **Yard** | 3★ | 20/120 | 20/192 | 20/195 | 20/248 | 19/163 | 18/267 | 17/351 | 16/385 | 9/179 | 10/57 | 6 | 6 | 2 |
| **Sun** | 3★ | 20/75 | 20/150 | 20/226 | 20/174 | 19/186 | 18/229 | 17/303 | 16/353 | 13/78 | 11/58 | 6 | 5 | 2 |
| **Plate** | 2★ | 20/135 | 20/160 | 20/205 | 20/179 | 19/162 | 16/167 | 15/57 | 14/182 | 13/92 | 13/48 | 6 | 2 | 1 |
| Legacy | Out W6 | 20/120 | 15/186 | 15/140 | 11/157 | 3/178 | 0/147 | — | — | — | — | 0 | 20 | 0 |
| Foundry | Out W8 | 20/155 | 20/93 | 20/174 | 19/149 | 18/253 | 16/188 | 13/202 | 0/140 | — | — | 0 | 20 | 0 |
| Twin | Out W8 | 20/155 | 20/93 | 20/174 | 19/149 | 18/253 | 16/188 | 16/132 | 0/137 | — | — | 0 | 20 | 0 |
| Broker | Out W5 | 20/120 | 20/99 | 20/121 | 14/212 | 0/148 | — | — | — | — | — | 0 | 20 | 0 |

### Deadwater Pass · Drought

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Tow** | 2★ | 15/120 | 15/200 | 15/206 | 15/260 | 14/208 | 13/266 | 12/297 | 11/257 | 7/136 | 4/86 | 6 | 7 | 2 |
| **Air** | 2★ | 15/63 | 15/203 | 15/208 | 15/264 | 14/257 | 11/344 | 8/332 | 7/227 | 6/69 | 6/102 | 6 | 4 | 1 |
| **Glass** | Out W9 | 15/105 | 15/146 | 15/216 | 14/235 | 13/202 | 12/208 | 11/135 | 8/183 | 0/49 | — | 5 | 10 | 0 |
| **Yard** | Out W9 | 15/120 | 15/192 | 15/196 | 15/256 | 14/190 | 13/313 | 12/301 | 8/332 | 0/60 | — | 5 | 10 | 0 |
| **Sun** | 2★ | 15/75 | 15/144 | 15/220 | 15/174 | 14/222 | 13/283 | 12/266 | 11/234 | 7/94 | 3/125 | 6 | 7 | 1 |
| **Plate** | 2★ | 15/135 | 15/154 | 15/199 | 15/242 | 14/279 | 11/322 | 10/87 | 9/200 | 8/134 | 8/119 | 6 | 2 | 1 |
| Legacy | Out W5 | 15/120 | 7/186 | 7/141 | 3/159 | 0/90 | — | — | — | — | — | 0 | 15 | 0 |
| Foundry | Out W8 | 15/155 | 15/93 | 15/174 | 14/149 | 13/253 | 11/188 | 11/202 | 0/112 | — | — | 0 | 15 | 0 |
| Twin | Out W8 | 15/155 | 15/93 | 15/174 | 14/149 | 13/253 | 11/188 | 11/132 | 0/89 | — | — | 0 | 15 | 0 |
| Broker | Out W5 | 15/120 | 15/101 | 15/125 | 1/211 | 0/89 | — | — | — | — | — | 0 | 15 | 0 |

## 02 · Limekiln Cut

Prism sells the gate Ratchet and puts Cloudburst over the scale. The two approaches still matter on the last wave, when a second pair of Gliders follows the Kiln rake. High and Bus cleared Standard without Stovepipe. Passive orders fell in waves 7–8.

Across the six active Standard runs, vehicles got through in **3** of 18 waves in the middle stretch (5–7) and **7** of 18 in the last stretch (8–10). Pier (6 water), Latch (2 water) and Prism (11 water) cleared Drought.

| Order | Crew slots in dock order | Crews at the end of Standard |
| --- | --- | --- |
| **Lift** | Tow hook, Stovepipe, Cloudburst, Ratchet, Pitch pot | Ratchet ×2, Tow hook, Stovepipe, Cloudburst, Pitch pot |
| **Pier** | Stovepipe, Road comb, Ratchet, Pitch pot, Tow hook | Ratchet ×2, Stovepipe ×3, Road comb |
| **Latch** | Stovepipe, Tow hook, Pitch pot, Long sight, Ratchet | Ratchet, Stovepipe ×2, Tow hook, Pitch pot, Long sight |
| **High** | Ratchet, Pitch pot, Long sight, Stovepipe, Tow hook | Ratchet ×4, Pitch pot ×2, Long sight |
| **Bus** | Ratchet, Long sight, Pitch pot, Stovepipe, Tow hook | Ratchet ×5, Long sight ×2 |
| **Prism** | Stovepipe, Cloudburst, Long sight, Pitch pot, Ratchet | Stovepipe ×2, Cloudburst, Long sight, Pitch pot |
| Needle | Ratchet, Long sight, Pitch pot, Stovepipe, Tow hook | Ratchet ×3 |
| Brake | Ratchet, Stovepipe, Long sight, Pitch pot, Tow hook | Ratchet ×2, Stovepipe |
| Blast | Stovepipe, Long sight, Road comb, Ratchet, Pitch pot | Ratchet, Stovepipe ×2 |
| Chain | Tow hook, Stovepipe, Cloudburst, Ratchet, Pitch pot | Ratchet, Tow hook, Stovepipe, Cloudburst |

### Limekiln Cut · Relief

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lift** | 1★ | 20/122 | 17/203 | 17/275 | 17/192 | 17/205 | 16/236 | 15/246 | 14/284 | 13/129 | 7/115 | 5 | 9 | 1 |
| **Pier** | 1★ | 20/92 | 20/225 | 20/210 | 20/207 | 19/247 | 18/218 | 17/282 | 16/262 | 13/60 | 9/151 | 5 | 7 | 1 |
| **Latch** | 1★ | 20/92 | 20/160 | 20/210 | 20/181 | 19/188 | 18/288 | 17/61 | 16/160 | 13/72 | 10/95 | 5 | 7 | 2 |
| **High** | 2★ | 20/87 | 20/143 | 20/203 | 20/165 | 20/251 | 19/280 | 18/277 | 1/267 | 1/116 | 3/51 | 3 | 16 | 2 |
| **Bus** | 3★ | 20/87 | 20/143 | 20/203 | 20/190 | 20/192 | 19/250 | 18/219 | 17/242 | 16/154 | 17/88 | 5 | 0 | 2 |
| **Prism** | 3★ | 20/137 | 20/186 | 20/242 | 20/163 | 20/228 | 19/310 | 18/63 | 17/133 | 16/138 | 17/53 | 5 | 0 | 2 |
| Needle | Out W10 | 20/87 | 20/125 | 20/149 | 20/170 | 20/171 | 20/185 | 20/191 | 12/220 | 1/186 | 0/112 | 0 | 20 | 0 |
| Brake | 2★ | 20/87 | 20/125 | 20/149 | 20/170 | 20/176 | 20/180 | 20/136 | 20/192 | 14/233 | 14/190 | 0 | 6 | 0 |
| Blast | 1★ | 20/92 | 20/231 | 20/180 | 20/165 | 19/175 | 17/175 | 16/129 | 16/147 | 14/158 | 7/206 | 0 | 13 | 0 |
| Chain | Out W8 | 20/122 | 20/172 | 20/197 | 20/217 | 20/263 | 20/127 | 20/174 | 0/127 | — | — | 0 | 20 | 0 |

### Limekiln Cut · Standard

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lift** | 1★ | 20/122 | 17/190 | 17/250 | 17/167 | 16/174 | 15/199 | 14/316 | 13/229 | 12/103 | 7/75 | 6 | 9 | 2 |
| **Pier** | 1★ | 20/92 | 20/219 | 20/204 | 20/201 | 18/241 | 17/212 | 16/276 | 15/232 | 10/122 | 6/75 | 6 | 9 | 1 |
| **Latch** | 1★ | 20/92 | 20/160 | 20/210 | 20/187 | 18/194 | 17/257 | 16/165 | 15/130 | 10/153 | 7/70 | 6 | 9 | 2 |
| **High** | 2★ | 20/87 | 20/149 | 20/209 | 20/171 | 19/255 | 18/161 | 17/269 | 6/243 | 5/92 | 5/44 | 6 | 10 | 1 |
| **Bus** | 3★ | 20/87 | 20/149 | 20/209 | 20/196 | 19/198 | 18/256 | 17/225 | 14/234 | 13/146 | 14/21 | 6 | 2 | 2 |
| **Prism** | 2★ | 20/137 | 20/180 | 20/236 | 20/233 | 19/222 | 12/289 | 11/129 | 10/100 | 9/105 | 10/44 | 6 | 6 | 2 |
| Needle | Out W7 | 20/87 | 20/89 | 17/164 | 14/147 | 11/142 | 8/126 | 0/107 | — | — | — | 0 | 20 | 0 |
| Brake | Out W8 | 20/87 | 20/89 | 17/164 | 17/149 | 14/144 | 14/133 | 11/139 | 0/178 | — | — | 0 | 20 | 0 |
| Blast | Out W7 | 20/92 | 20/159 | 20/119 | 20/144 | 7/239 | 6/191 | 0/112 | — | — | — | 0 | 20 | 0 |
| Chain | Out W8 | 20/122 | 17/124 | 17/95 | 14/185 | 11/157 | 11/168 | 11/131 | 0/119 | — | — | 0 | 20 | 0 |

### Limekiln Cut · Drought

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lift** | Out W8 | 15/122 | 10/219 | 10/279 | 10/214 | 9/239 | 8/282 | 7/314 | 0/244 | — | — | 4 | 11 | 0 |
| **Pier** | 1★ | 15/92 | 15/237 | 15/240 | 15/255 | 14/210 | 13/292 | 12/374 | 11/366 | 6/90 | 6/51 | 6 | 5 | 2 |
| **Latch** | 1★ | 15/92 | 15/160 | 15/228 | 15/224 | 13/249 | 12/250 | 11/129 | 10/87 | 5/92 | 2/20 | 6 | 9 | 2 |
| **High** | Out W10 | 15/87 | 15/167 | 15/245 | 15/225 | 14/179 | 13/257 | 12/254 | 11/257 | 10/66 | 0/99 | 6 | 11 | 2 |
| **Bus** | Out W10 | 15/87 | 15/167 | 15/227 | 15/232 | 14/252 | 13/241 | 12/333 | 4/374 | 3/64 | 0/139 | 6 | 11 | 2 |
| **Prism** | 3★ | 15/137 | 15/198 | 15/272 | 15/211 | 14/282 | 13/258 | 12/126 | 11/125 | 10/103 | 11/22 | 6 | 0 | 2 |
| Needle | Out W5 | 15/87 | 15/89 | 7/162 | 4/145 | 0/87 | — | — | — | — | — | 0 | 15 | 0 |
| Brake | Out W7 | 15/87 | 15/89 | 7/162 | 7/147 | 1/142 | 1/131 | 0/81 | — | — | — | 0 | 15 | 0 |
| Blast | Out W5 | 15/92 | 15/159 | 15/119 | 15/144 | 0/209 | — | — | — | — | — | 0 | 15 | 0 |
| Chain | Out W8 | 15/122 | 12/125 | 12/96 | 9/187 | 3/159 | 3/171 | 3/131 | 0/91 | — | — | 0 | 15 | 0 |

## 03 · Salt Exchange

Compare Cargo with Mirror and Points with Turnout. Each pair buys in the same order. The active order calls the crane, collects wrecks by hand and opens the Spillway. Fuse and Cargo cleared Standard without Stovepipe. Passive orders fell in wave 8.

Across the six active Standard runs, vehicles got through in **4** of 18 waves in the middle stretch (5–7) and **6** of 18 in the last stretch (8–10). Cargo (8 water), Points (3 water), Press (8 water) and Ray (3 water) cleared Drought.

| Order | Crew slots in dock order | Crews at the end of Standard |
| --- | --- | --- |
| **Fuse** | Pitch pot, Ratchet, Bottle rack, Cloudburst, Long sight, Road comb | Ratchet ×2, Pitch pot, Bottle rack, Cloudburst, Long sight |
| **Cargo** | Road comb, Long sight, Ratchet, Tow hook, Stovepipe, Cloudburst | Ratchet ×3, Road comb, Long sight ×2, Tow hook |
| **Ballast** | Stovepipe, Ratchet, Road comb, Cloudburst, Tow hook, Long sight | Ratchet ×2, Stovepipe ×2, Road comb, Cloudburst |
| **Points** | Bottle rack, Stovepipe, Cloudburst, Night watch, Ratchet, Road comb | Ratchet, Bottle rack, Stovepipe, Cloudburst, Night watch |
| **Press** | Stovepipe, Cloudburst, Tow hook, Long sight, Ratchet, Road comb | Ratchet, Stovepipe, Cloudburst, Tow hook, Long sight ×2 |
| **Ray** | Stovepipe, Long sight, Cloudburst, Tow hook, Ratchet, Road comb | Stovepipe, Long sight ×2, Cloudburst, Tow hook |
| Mirror | Road comb, Long sight, Ratchet, Tow hook, Stovepipe, Cloudburst | Ratchet, Road comb, Long sight |
| Turnout | Bottle rack, Stovepipe, Cloudburst, Night watch, Ratchet, Road comb | Ratchet, Bottle rack |
| Siding | Stovepipe, Cloudburst, Tow hook, Long sight, Ratchet, Road comb | Ratchet, Stovepipe, Cloudburst |
| Flint | Stovepipe, Long sight, Cloudburst, Tow hook, Ratchet, Road comb | Stovepipe, Long sight, Cloudburst |

### Salt Exchange · Relief

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Fuse** | 2★ | 20/57 | 20/184 | 20/221 | 20/287 | 20/191 | 19/275 | 18/294 | 17/319 | 16/170 | 15/81 | 5 | 1 | 1 |
| **Cargo** | 2★ | 20/77 | 20/222 | 20/213 | 20/146 | 20/238 | 19/184 | 18/208 | 17/203 | 16/61 | 18/126 | 4 | 0 | 2 |
| **Ballast** | 3★ | 20/87 | 20/167 | 20/212 | 16/189 | 16/193 | 15/194 | 14/249 | 13/256 | 12/126 | 13/56 | 5 | 4 | 2 |
| **Points** | 2★ | 20/152 | 20/192 | 20/189 | 20/189 | 20/380 | 19/231 | 18/274 | 17/209 | 16/111 | 16/28 | 4 | 0 | 0 |
| **Press** | 3★ | 20/87 | 20/167 | 20/212 | 16/183 | 16/257 | 16/286 | 15/255 | 14/242 | 13/103 | 14/25 | 4 | 4 | 2 |
| **Ray** | 2★ | 20/132 | 20/162 | 20/207 | 16/178 | 14/176 | 13/214 | 12/219 | 11/216 | 10/91 | 10/120 | 4 | 7 | 1 |
| Mirror | Out W10 | 20/77 | 20/204 | 20/171 | 20/195 | 20/235 | 20/277 | 20/204 | 20/209 | 20/195 | 0/203 | 0 | 20 | 0 |
| Turnout | 2★ | 20/152 | 20/168 | 20/304 | 20/261 | 20/308 | 20/247 | 20/118 | 17/290 | 16/156 | 13/270 | 0 | 7 | 0 |
| Siding | Out W10 | 20/87 | 20/143 | 20/164 | 16/276 | 16/167 | 16/172 | 16/217 | 16/189 | 16/261 | 0/225 | 0 | 20 | 0 |
| Flint | 3★ | 20/132 | 20/138 | 20/159 | 16/271 | 14/176 | 13/255 | 11/178 | 11/246 | 11/224 | 11/271 | 0 | 9 | 0 |

### Salt Exchange · Standard

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Fuse** | 2★ | 20/57 | 20/166 | 20/227 | 20/147 | 19/191 | 18/275 | 15/290 | 14/333 | 12/159 | 12/89 | 6 | 3 | 1 |
| **Cargo** | 2★ | 20/77 | 20/222 | 20/213 | 20/146 | 19/238 | 18/184 | 17/214 | 16/239 | 15/99 | 11/47 | 6 | 4 | 1 |
| **Ballast** | 2★ | 20/87 | 20/167 | 20/212 | 16/189 | 15/193 | 14/194 | 13/249 | 12/262 | 7/110 | 8/40 | 6 | 8 | 2 |
| **Points** | 1★ | 20/152 | 20/192 | 20/189 | 20/189 | 19/368 | 18/219 | 15/258 | 13/182 | 12/96 | 10/49 | 6 | 6 | 2 |
| **Press** | 3★ | 20/87 | 20/173 | 20/218 | 16/189 | 16/263 | 15/286 | 14/267 | 10/236 | 9/100 | 11/48 | 4 | 7 | 2 |
| **Ray** | 2★ | 20/132 | 20/168 | 20/213 | 16/184 | 14/182 | 12/214 | 11/207 | 10/210 | 9/73 | 10/122 | 4 | 7 | 1 |
| Mirror | Out W8 | 20/77 | 20/144 | 20/121 | 20/177 | 20/182 | 20/178 | 9/194 | 0/70 | — | — | 0 | 20 | 0 |
| Turnout | Out W8 | 20/152 | 20/114 | 20/196 | 20/105 | 20/206 | 19/166 | 7/268 | 0/97 | — | — | 0 | 20 | 0 |
| Siding | Out W8 | 20/87 | 20/89 | 20/171 | 16/132 | 14/229 | 13/173 | 11/180 | 0/63 | — | — | 0 | 20 | 0 |
| Flint | Out W8 | 20/132 | 20/84 | 20/166 | 16/127 | 14/224 | 13/168 | 11/193 | 0/141 | — | — | 0 | 20 | 0 |

### Salt Exchange · Drought

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Fuse** | Out W9 | 15/57 | 15/184 | 15/263 | 15/201 | 14/275 | 13/359 | 10/242 | 9/245 | 0/33 | — | 5 | 10 | 0 |
| **Cargo** | 1★ | 15/77 | 15/222 | 15/231 | 15/182 | 14/292 | 13/197 | 12/316 | 11/328 | 10/56 | 8/47 | 6 | 3 | 2 |
| **Ballast** | Out W9 | 15/87 | 15/167 | 15/212 | 11/201 | 10/223 | 9/242 | 8/183 | 7/234 | 0/91 | — | 5 | 10 | 0 |
| **Points** | 1★ | 15/152 | 15/210 | 15/219 | 15/219 | 14/232 | 13/255 | 10/312 | 5/254 | 4/110 | 3/51 | 6 | 7 | 1 |
| **Press** | 1★ | 15/87 | 15/191 | 15/260 | 11/231 | 11/233 | 10/239 | 9/270 | 8/241 | 7/89 | 8/67 | 5 | 4 | 2 |
| **Ray** | 2★ | 15/132 | 15/186 | 15/255 | 11/139 | 9/242 | 7/216 | 6/303 | 4/341 | 3/97 | 3/144 | 5 | 9 | 2 |
| Mirror | Out W7 | 15/77 | 15/162 | 15/139 | 15/195 | 15/200 | 14/194 | 0/141 | — | — | — | 0 | 15 | 0 |
| Turnout | Out W8 | 15/152 | 15/114 | 15/196 | 15/123 | 15/242 | 13/237 | 6/154 | 0/46 | — | — | 0 | 15 | 0 |
| Siding | Out W8 | 15/87 | 15/89 | 15/171 | 11/132 | 9/229 | 8/173 | 6/198 | 0/76 | — | — | 0 | 15 | 0 |
| Flint | Out W8 | 15/132 | 15/84 | 15/166 | 11/127 | 9/242 | 8/186 | 6/157 | 0/43 | — | — | 0 | 15 | 0 |

## 04 · Low Tide Works

Active shifts pump the first bank where a Tender goes afloat. Standpipe crews use their ordinary pulses. No order spends reserve water on a surge. Jetty cleared Standard without Stovepipe. Passive orders fell in waves 7–8.

Across the six active Standard runs, vehicles got through in **0** of 18 waves in the middle stretch (5–7) and **9** of 18 in the last stretch (8–10). Cable (2 water), Sluice (2 water) and Beacon (7 water) cleared Drought.

| Order | Crew slots in dock order | Crews at the end of Standard |
| --- | --- | --- |
| **Lock** | Stovepipe, Cloudburst, Ratchet, Bottle rack, Road comb, Standpipe | Ratchet ×2, Stovepipe, Cloudburst, Bottle rack, Road comb |
| **Jetty** | Standpipe, Ratchet, Long sight, Stovepipe, Tow hook, Cloudburst | Ratchet ×3, Standpipe, Long sight ×2 |
| **Cable** | Stovepipe, Tow hook, Ratchet, Long sight, Standpipe, Cloudburst | Ratchet ×3, Stovepipe, Tow hook, Long sight |
| **Sluice** | Stovepipe, Pitch pot, Ratchet, Long sight, Standpipe, Tow hook | Ratchet ×3, Stovepipe, Pitch pot, Long sight |
| **Beacon** | Stovepipe, Long sight, Cloudburst, Tow hook, Ratchet, Standpipe | Stovepipe, Long sight ×2, Cloudburst, Tow hook |
| **Relay** | Stovepipe, Cloudburst, Ratchet, Long sight, Road comb, Standpipe | Ratchet ×2, Stovepipe, Cloudburst, Long sight, Road comb |
| Lee | Stovepipe, Cloudburst, Long sight, Bottle rack, Road comb, Ratchet | Ratchet, Stovepipe, Cloudburst |
| Ferry | Standpipe, Ratchet, Long sight, Bottle rack, Stovepipe, Tow hook | Ratchet ×2, Standpipe |
| Quay | Stovepipe, Cloudburst, Long sight, Bottle rack, Standpipe, Ratchet | Stovepipe, Cloudburst, Long sight |
| Skiff | Long sight, Pitch pot, Ratchet, Standpipe, Stovepipe, Tow hook | Ratchet, Long sight ×2 |

### Low Tide Works · Relief

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lock** | 1★ | 20/103 | 20/191 | 20/238 | 19/221 | 19/173 | 19/269 | 19/230 | 18/341 | 17/62 | 12/9 | 3 | 7 | 2 |
| **Jetty** | 2★ | 20/108 | 20/230 | 20/222 | 20/279 | 20/217 | 19/329 | 18/336 | 16/284 | 14/175 | 13/40 | 5 | 4 | 2 |
| **Cable** | 3★ | 20/103 | 20/191 | 20/244 | 20/241 | 20/189 | 19/278 | 18/214 | 17/310 | 15/92 | 13/76 | 5 | 3 | 1 |
| **Sluice** | 3★ | 20/103 | 20/191 | 20/248 | 20/283 | 20/176 | 19/276 | 18/198 | 17/309 | 15/92 | 14/73 | 5 | 2 | 1 |
| **Beacon** | 3★ | 20/148 | 20/210 | 20/167 | 20/152 | 20/223 | 20/189 | 20/140 | 19/105 | 15/145 | 16/70 | 3 | 3 | 2 |
| **Relay** | 1★ | 20/103 | 20/203 | 20/262 | 19/257 | 19/209 | 18/186 | 17/224 | 16/196 | 15/79 | 11/68 | 5 | 5 | 1 |
| Lee | Out W10 | 20/103 | 20/167 | 20/196 | 19/179 | 19/203 | 19/221 | 16/254 | 16/289 | 16/280 | 0/278 | 0 | 20 | 0 |
| Ferry | 1★ | 20/108 | 20/224 | 20/216 | 20/249 | 20/187 | 20/269 | 20/252 | 18/236 | 13/188 | 7/246 | 0 | 13 | 0 |
| Quay | Out W10 | 20/148 | 20/162 | 20/306 | 20/183 | 20/203 | 20/309 | 20/215 | 20/288 | 18/239 | 0/284 | 0 | 20 | 0 |
| Skiff | Out W10 | 20/118 | 20/175 | 20/278 | 20/180 | 20/212 | 20/309 | 18/264 | 12/241 | 4/193 | 0/81 | 0 | 20 | 0 |

### Low Tide Works · Standard

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lock** | 1★ | 20/103 | 20/191 | 20/238 | 19/221 | 19/173 | 19/275 | 18/236 | 17/317 | 16/228 | 10/52 | 4 | 7 | 1 |
| **Jetty** | 3★ | 20/108 | 20/221 | 20/213 | 20/270 | 19/220 | 18/196 | 17/318 | 15/236 | 13/139 | 14/6 | 6 | 2 | 2 |
| **Cable** | 3★ | 20/103 | 20/197 | 20/250 | 20/241 | 19/201 | 18/278 | 17/244 | 16/238 | 14/88 | 13/11 | 6 | 3 | 2 |
| **Sluice** | 2★ | 20/103 | 20/197 | 20/254 | 20/289 | 19/194 | 18/288 | 17/186 | 16/285 | 14/98 | 12/77 | 6 | 3 | 1 |
| **Beacon** | 3★ | 20/148 | 20/204 | 20/251 | 20/311 | 20/217 | 19/183 | 18/134 | 17/120 | 12/125 | 13/48 | 5 | 4 | 2 |
| **Relay** | 2★ | 20/103 | 20/215 | 20/274 | 20/154 | 19/211 | 18/182 | 17/220 | 16/216 | 15/99 | 13/96 | 6 | 2 | 1 |
| Lee | Out W7 | 20/103 | 20/113 | 18/201 | 17/180 | 17/126 | 17/121 | 0/104 | — | — | — | 0 | 20 | 0 |
| Ferry | Out W7 | 20/108 | 20/113 | 18/136 | 18/127 | 18/133 | 9/224 | 0/36 | — | — | — | 0 | 20 | 0 |
| Quay | Out W8 | 20/148 | 20/108 | 20/198 | 8/105 | 8/126 | 8/111 | 5/138 | 0/172 | — | — | 0 | 20 | 0 |
| Skiff | Out W7 | 20/118 | 20/106 | 20/131 | 20/227 | 16/179 | 16/174 | 0/103 | — | — | — | 0 | 20 | 0 |

### Low Tide Works · Drought

| Order | Result | W1 | W2 | W3 | W4 | W5 | W6 | W7 | W8 | W9 | W10 | Paid | Leaked | Fixed |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Lock** | Out W10 | 15/103 | 15/185 | 15/268 | 14/275 | 14/169 | 14/216 | 13/296 | 10/218 | 7/82 | 0/46 | 4 | 12 | 1 |
| **Jetty** | Out W9 | 15/108 | 15/224 | 15/216 | 15/273 | 14/223 | 13/187 | 9/336 | 4/268 | 0/84 | — | 5 | 10 | 0 |
| **Cable** | 1★ | 15/103 | 15/203 | 15/262 | 15/283 | 14/261 | 13/214 | 12/269 | 11/271 | 7/132 | 2/62 | 6 | 9 | 2 |
| **Sluice** | 1★ | 15/103 | 15/203 | 15/260 | 15/319 | 14/248 | 13/196 | 12/258 | 11/266 | 7/89 | 2/6 | 6 | 9 | 2 |
| **Beacon** | 1★ | 15/148 | 15/234 | 15/197 | 15/218 | 15/200 | 14/309 | 13/179 | 12/122 | 11/130 | 7/6 | 5 | 6 | 3 |
| **Relay** | Out W10 | 15/103 | 15/203 | 15/262 | 14/287 | 13/199 | 12/200 | 11/239 | 10/271 | 7/109 | 0/144 | 6 | 11 | 2 |
| Lee | Out W7 | 15/103 | 15/113 | 15/203 | 14/182 | 14/128 | 14/123 | 0/111 | — | — | — | 0 | 15 | 0 |
| Ferry | Out W6 | 15/108 | 15/113 | 15/138 | 15/129 | 14/134 | 0/175 | — | — | — | — | 0 | 15 | 0 |
| Quay | Out W8 | 15/148 | 15/108 | 15/198 | 3/105 | 3/126 | 3/111 | 1/139 | 0/144 | — | — | 0 | 15 | 0 |
| Skiff | Out W7 | 15/118 | 15/106 | 15/131 | 14/226 | 12/180 | 12/175 | 0/84 | — | — | — | 0 | 15 | 0 |
