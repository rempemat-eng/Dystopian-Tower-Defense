# Western dispatches · stops 01 to 04

Each stop uses one shopping order at all three difficulties. The driver starts with the crews issued on first arrival and no fitted training. It makes ordinary placement, refit, spill, equipment and salvage calls at quarter-second intervals. The tests require a positive reserve after ten dispatches and reconcile every scrap receipt. These are repeatable clears with rehearsed controls. First-time players still need to test the pace.

**Each cell shows water / scrap at the end of the dispatch.** Seconds count moving time at 1×, including the final convoy. The last column of receipts includes rewards and any repairs purchased before that convoy ended.

| Stop | Plan | What mattered |
|---|---|---|
| 01 Deadwater Pass | Second crossing | Stovepipe sees both trips through the junction. Tow hook takes on the back-to-back tankers. |
| 02 Limekiln Cut | Gravel chute | Change the fan bearing between dispatches. Stagger Stovepipe positions across the grades and add Pitch pot for the bridge queue. |
| 03 Salt Exchange | Assay turn | Save scrap for Long sight and work the yard crane before the Recovery flatbed reaches a wreck. |
| 04 Low Tide Works | Lower deck | Cloudburst covers the Gliders. Bottle rack covers the bridge approach, and the pump keeps Tenders out of the flooded shoulder. |

## Deadwater Pass

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| deadwater | Relief | Second crossing | 20/90 | 20/177 | 20/197 | 20/196 | 20/256 | 20/231 | 20/265 | 19/348 | 18/93 | 19/82 | won | 678 |
| deadwater | Standard | Second crossing | 20/90 | 20/153 | 20/179 | 20/184 | 19/244 | 18/227 | 17/279 | 16/350 | 15/107 | 16/52 | won | 781 |
| deadwater | Drought | Second crossing | 15/90 | 15/147 | 15/173 | 15/202 | 14/286 | 13/288 | 12/270 | 11/277 | 10/82 | 10/79 | won | 778 |

## Limekiln Cut

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| limekiln | Relief | Gravel chute | 20/92 | 20/225 | 20/212 | 20/209 | 19/249 | 18/220 | 17/284 | 16/264 | 13/115 | 9/58 | won | 739 |
| limekiln | Standard | Gravel chute | 20/92 | 20/219 | 20/206 | 20/203 | 18/243 | 17/214 | 16/278 | 15/234 | 10/85 | 7/166 | won | 755 |
| limekiln | Drought | Gravel chute | 15/92 | 15/237 | 15/242 | 15/257 | 14/212 | 13/294 | 12/358 | 11/350 | 6/75 | 4/73 | won | 765 |

## Salt Exchange

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| salt | Relief | Assay turn | 20/87 | 20/167 | 20/212 | 16/183 | 16/264 | 16/293 | 15/272 | 14/259 | 13/114 | 13/97 | won | 748 |
| salt | Standard | Assay turn | 20/87 | 20/173 | 20/218 | 16/189 | 16/270 | 15/293 | 14/273 | 10/242 | 9/109 | 11/32 | won | 763 |
| salt | Drought | Assay turn | 15/87 | 15/191 | 15/260 | 11/231 | 11/240 | 10/246 | 9/273 | 8/244 | 7/109 | 8/92 | won | 772 |

## Low Tide Works

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| coast | Relief | Lower deck | 20/103 | 20/203 | 20/250 | 19/233 | 19/197 | 19/298 | 19/259 | 18/382 | 17/103 | 18/6 | won | 787 |
| coast | Standard | Lower deck | 20/103 | 20/203 | 20/250 | 19/233 | 19/197 | 19/298 | 18/259 | 15/344 | 14/65 | 12/85 | won | 790 |
| coast | Drought | Lower deck | 15/103 | 15/197 | 15/280 | 15/184 | 15/195 | 15/177 | 14/228 | 11/273 | 8/143 | 8/88 | won | 779 |

## Where the order breaks

The Pass is forgiving. The same route of purchases finished with 16 water on Standard. The Cut drops to 7, with Gliders still taking a toll late. At the Works, an earlier order that put Tow hook on the return instead of funding Bottle rack let the Gate tug through on Standard and Drought despite reaching wave ten with 15 and 10 water. A full gauge at wave nine can still be misleading.

Run all twelve with `godot --headless -s test/frontier/line/west_matrix.gd`. Add `-- coast 2 detail` to replay just the Works on Drought and print purchases, individual leaks, salvage and spending. The [script](../../test/frontier/line/west_matrix.gd) lists the exact site and upgrade orders. The [dispatch checks](../../test/frontier/line/west_duty_test.gd) also verify vehicle introductions, both grades, Drought escorts, forecast capacity and separation from Classic.

## Selling the first Ratchet

These four additional Standard controls sell the starting Ratchet for 45 scrap before the first convoy. None of the orders recruits one again. They use the same driver and first-issue roster. No workshop training is fitted.

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| deadwater | Standard | Tandem | 20/135 | 20/184 | 20/213 | 20/228 | 19/189 | 18/237 | 17/411 | 16/242 | 15/137 | 16/59 | won | 808 |
| limekiln | Standard | Upper siding | 20/137 | 20/143 | 20/322 | 20/229 | 19/206 | 18/273 | 8/357 | 7/281 | 6/109 | 7/144 | won | 795 |
| salt | Standard | Ray | 20/132 | 20/168 | 20/213 | 16/184 | 16/193 | 14/225 | 13/222 | 12/225 | 11/91 | 11/117 | won | 737 |
| coast | Standard | Gantry | 20/148 | 20/210 | 20/213 | 20/197 | 19/249 | 18/187 | 17/237 | 16/284 | 15/144 | 16/41 | won | 771 |

Tandem pairs Stovepipe with Tow hook at the junction. Ray replaces the watch with a pit on the assay turn, then buys Long sight to cover the straight. Ray lost four water to the first flight before Cloudburst came online and still closed with the same reserve as the original Salt order.

Upper siding held both grades until wave seven, when two Runners, two Buggies and a Bowser broke through. Those five cost nine water. The Spillway took the tenth, leaving eight. No further vehicles broke through, and the final seven water matched the original Cut run.

Gantry put a second Stovepipe at the approach to the bridge and used Cloudburst against the flights. No vehicle reached the depot. Six spills and two paid repairs account for the change from 20 water to 16. That is four more water than the original Works order. Every western stop therefore has a demonstrated Standard clear without Ratchet, though Stovepipe still appears in all eight Standard lines here.

Repeat all four with `godot --headless -s test/frontier/line/west_matrix.gd -- all 1 sold`.

| Plan | Order |
|---|---|
| Tandem | `s1 m2 w3 u2 u2 v3 u3 m4 u4 u4 m5 u5 u5 w6 v6 u6 a1 u7` |
| Upper siding | `s1 m1 u2 u2 x5 u3 u3 m2 v4 u4 m3 u5 u5 p11 u6 u6` |
| Ray | `s1 m3 f0 u2 u2 v3 x1 u3 u4 u4 f5 v5 u5 w2 u6 u6` |
| Gantry | `s1 m1 u2 u2 x2 v3 u3 m6 u4 u4 b7 u5 u5 h8 u6` |


## Leaving Stovepipe behind

These are additional Standard runs. The Cut, Exchange and Works use their first-issue crews. **Crosscut is a return visit.** It needs Long sight after the Cut. The controller starts buying in the field from wave six for this series, except on Salt where it keeps the original wave nine rule. All purchases use actual receipts. No practice is fitted.

| Site | Difficulty | Plan | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | Result | Seconds |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|---:|
| deadwater | Standard | Crosscut | 20/85 | 20/160 | 20/190 | 20/179 | 19/174 | 18/102 | 17/91 | 16/150 | 2/58 | 3/77 | won | 753 |
| limekiln | Standard | Second watch | 20/87 | 20/149 | 20/211 | 20/198 | 19/200 | 18/63 | 17/122 | 16/98 | 15/61 | 16/74 | won | 757 |
| salt | Standard | Rangefinder | 20/77 | 20/222 | 20/213 | 20/146 | 19/245 | 18/191 | 17/225 | 16/222 | 15/103 | 12/51 | won | 775 |
| coast | Standard | Quay rack | 20/108 | 20/239 | 20/231 | 20/288 | 19/244 | 18/177 | 17/46 | 11/113 | 7/81 | 3/31 | won | 863 |

| Stop | What failed | What changed |
|---|---|---|
| Pass | The opening four-crew orders I tried without a pit lost around waves eight and nine. | Two Long sight posts covered the second passage on a return visit. Even so, wave nine left only two water. |
| Cut | Replacing all three pits at their old sites lost on wave eight. | Move to the grade entries, take the second Ratchet branch and buy earlier. This all-Ratchet order holds 16 water. The seven-water clear without Ratchet shows another route, but this result makes the grade entries a priority for human testing. |
| Exchange | A straight swap to Long sight on Pad 03 lost on wave eight. | Road comb on Pad 02 creates time to hit the turn from Pad 01. Keep a Tow hook for loose scrap. |
| Works | A second rapid crew on the far side of the bridge let the tug through on wave ten. | Standpipe opens at the return. A Bottle rack can then cover the quay. This is a close clear, with three water left. |

Repeat the second set with `godot --headless -s test/frontier/line/west_matrix.gd -- all 1 flat`. The driver checks the actual posts, available crew keys, spending and ten waves. The unsuccessful experiments above used the same game rules. The table reports the successful orders. It does not measure win rate.
