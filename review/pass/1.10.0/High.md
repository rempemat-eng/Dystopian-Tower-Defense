# Upper line · High on a hosted Mac

[Every frame and its render counts](High.json.gz) · [Code and independent verifier](../../../tools/highwatch/) · [Stops 9–12](../1.9.0/High.md)

The game plays eight real seconds of traffic starting at 24.1 seconds into each shift. Each row includes every frame in that measured interval. The probes follow real waves through the live camera and warm the same assets as play. They set High with shadows, 4× MSAA, 35° and 165% at 1920 × 1080, with VSync, frame limit and automatic step-down off. Each job runs The thaw line and Deadwater Pass on the same virtual Mac as its candidate. These two existing stops set the highest observed draw and geometry budgets in the original sweep. They differ slightly between jobs.

The pass limits are the local maximum calls, the local maximum primitives and a worst candidate frame no more than three times the candidate median. Absolute timings on a hosted Mac do not predict Matt’s M4 Max. He will have the full benchmark at 2.0.0.

| Stop | Wave | Calls / limit | Primitives / limit | Median ms | Worst ms | Spike |
|---|---:|---:|---:|---:|---:|---:|
| [beds](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927290) | 13 | 568 / 928 | 1,271,100 / 2,218,946 | 72.77 | 190.14 | 2.61× |
| [beds](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927290) | 26 | 853 / 928 | 1,748,716 / 2,218,946 | 79.64 | 162.09 | 2.04× |
| [gallery](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927054) | 14 | 813 / 941 | 1,416,606 / 2,218,252 | 155.97 | 457.27 | 2.93× |
| [gallery](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927054) | 27 | 898 / 941 | 2,005,741 / 2,218,252 | 161.81 | 254.00 | 1.57× |
| [zero](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927239) | 14 | 607 / 939 | 1,070,055 / 2,218,754 | 85.77 | 246.69 | 2.88× |
| [zero](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927239) | 28 | 758 / 939 | 1,357,004 / 2,218,754 | 96.88 | 222.75 | 2.30× |
| [taps](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652926670) | 15 | 570 / 939 | 784,266 / 2,219,508 | 102.14 | 298.59 | 2.92× |
| [taps](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652926670) | 30 | 828 / 939 | 1,357,008 / 2,219,508 | 160.14 | 287.21 | 1.79× |

## Development probes

The work log retains earlier paired captures including changes in timing and misses. The service times of the hosted Macs vary. A moving outlier without an associated change in scene complexity remains an uncertainty.

| Run | Stop | Worst midpoint | Worst final | Max / median |
|---|---|---:|---:|---:|
| [15aee4bf](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50147336023/job/154635427655) | beds | 204.6 ms | 256.3 ms | 1.90× |
| [15aee4bf](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50147370867/job/154635542615) | gallery | 421.4 ms | 424.1 ms | 2.05× |
| [15aee4bf](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50147400358/job/154635644145) | zero | 165.9 ms | 186.9 ms | 2.53× |
| [27d28373](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148055679/job/154637943098) | zero | 179.4 ms | 233.7 ms | 2.75× |
| [27d28373](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148055679/job/154637943605) | taps | 223.3 ms | 392.1 ms | 2.36× |
| [27d28373](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148055679/job/154637943723) | beds | 90.2 ms | 160.2 ms | 2.05× |
| [27d28373](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148055679/job/154637943763) | gallery | 279.8 ms | 446.4 ms | 2.24× |
| [d21ead1c](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148925007/job/154641006602) | gallery | 287.9 ms | 186.5 ms | 1.76× |
| [d21ead1c](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148948792/job/154641090486) | zero | 232.7 ms | 405.4 ms | 3.31× |
| [d21ead1c](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50148973346/job/154641177590) | taps | 181.4 ms | 276.4 ms | 2.35× |
| [94a1d7b2](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50149442799/job/154642830175) | beds | 201.6 ms | 234.1 ms | 2.53× |
| [47bf9ce8](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50150496427/job/154646635005) | zero | 205.5 ms | 443.5 ms | 4.79× |
| [47bf9ce8](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50150496427/job/154646635305) | gallery | 268.1 ms | 205.8 ms | 1.94× |
| [47bf9ce8](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50150496427/job/154646635338) | beds | 284.6 ms | 389.6 ms | 3.17× |
| [47bf9ce8](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50150496427/job/154646635354) | taps | 184.5 ms | 385.2 ms | 3.73× |
| [c14e1b0e](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652926670) | taps | 298.6 ms | 287.2 ms | 2.92× |
| [c14e1b0e](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927054) | gallery | 457.3 ms | 254.0 ms | 2.93× |
| [c14e1b0e](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927239) | zero | 246.7 ms | 222.8 ms | 2.88× |
| [c14e1b0e](https://github.com/rempemat-eng/Dystopian-Tower-Defense/actions/runs/50152302689/job/154652927290) | beds | 190.1 ms | 162.1 ms | 2.61× |

To repeat the numerical checks run `python3 tools/highwatch/budget.py review/pass/1.10.0/High.json.gz` from the repository root.

## What changed on the road

* The initial four finale tests submitted 968, 1,166, 874 and 996 calls in route order. Snow gallery sent 2.78 million primitives. Shared moving castings for the gunners, saw and rolling stock keep each pivot. Winter rigs cast shadows from a joined depth mesh on each hinge. The [moving comparison](depth/) covers the queue of 22. The colour pass retains the visible parts.
* A large update coincided with a Bowser arriving at Filter beds. The vehicle yard now prepares the next scheduled chassis out of sight between arrivals. It checks the vehicle identity again before handoff. Twelve handoffs, retries, changes in zoom and a recovery substitution are covered in [the regression](../../../test/season/berth_test.gd).
* In the previous four-stop run the worst final frames were 390, 206, 443 and 385 ms. In the final paired run they were 162, 254, 223 and 287 ms. The previous Kilometre zero and Tap street outliers spent 426 and 379 ms in rendering with little change in scene load. The measurements cannot pin either stall to an individual asset. Snow gallery and Tap street still ran close to the 3× limit at midpoint. The full intervals, including the slower controls, are retained above. These are sampled windows, not guarantees about the entire shift.
