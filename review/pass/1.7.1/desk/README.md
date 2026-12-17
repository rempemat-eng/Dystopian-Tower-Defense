# Buying upgrades during a shift

Spend scrap on a post for this shift. Spend stamps at Training to improve a crew across stops. The five ticks on the post count purchases this shift. Press **U** for the first two upgrades, choose **Q** or **E** for the third, then use **U** to finish that branch.

## Deadwater Pass

Compare the [previous Ratchet](Before.png) with the same opening post below. These are native 1920 × 1080 captures with no training. The capture script sets the starting balance to 500 scrap, freezes traffic and uses the live purchase action. The gold price buys the next fitting. Sell shows the refund for the post as it stands.

| Current fitting | Next purchase | Cost | Balance | Sell |
|---|---|---:|---:|---:|
| [Issue · Belt gun](Issue.png) | II · Belt reel | 16 | 500 | 45 |
| [II · Belt reel](II.png) | III · Gun shield | 21 | 484 | 55 |
| [III · Gun shield](Fork.png) | Q1 · Feed drum or E1 · Side deck | 28 | 463 | 69 |
| [Q1 · Feed drum](Q1.png) | Q2 · Twin feed | 46 | 435 | 87 |
| [Q2 · Twin feed](Q2.png) | Q3 · Double clutch | 89 | 389 | 117 |
| [Q3 · Double clutch](Cap.png) | Fully upgraded | — | 300 | 175 |

## Dry Dock 12

Compare the [previous Checkweigher](EastBefore.png) with the [issued Weighing jaw](Checkweigher.png) on the same quay. This temporary profile has three training ranks. Buying [II · Test weights](Rank3.png) costs 16 scrap and brings the balance from 221 to 205. The upgrade count moves from 0/5 to 1/5 while all three white training stripes stay in place. The next fitting is III · Dial face for 20 scrap. The Sell refund rises from 51 to 61.

[Capture script](../../../../test/frontier/line/upgrades_capture.gd) · [Pointer checks on both branches](../../../../test/frontier/line/yard_order_test.gd)
