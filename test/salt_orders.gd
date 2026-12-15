extends RefCounted
## A replay signs out its own deck. All six stay within Salt’s initial issue.
# Overlap the gate and return straight, with Pitch pot at Pad 04.
const FUSE:="p3 v1 u1 u2 u2 r1 v3 u3 b2 u4 u4 x5 u5 u5 f4 u6"
# A strip on the return leg holds traffic for Long sight across the pans.
const CARGO:="a2 v1 u1 u2 u2 f1 u3 u3 r3 v4 u4 w5 u5 u5 f4 v6 u6 r6"
# Keep Pad 02 open for the challenge. Work the lower bend from Pad 03.
const BALLAST:="m2 v1 u2 u2 u1 r3 u3 u3 a6 v4 u4 x5 u5 u5 m4 v6 u6"
# Store bursts at the top bend and call the lower turn from the middle.
const POINTS:="v1 u1 b3 u2 u2 m2 u3 u3 x5 v4 u4 n1 u5 u5 r4 v6"
# Cover the assay turn with Stovepipe and the exit with Tow hook.
const PRESS:="m3 u1 u2 u2 u1 x1 u3 u3 w4 u4 u4 f5 v5 u5 f2 v6 u6"
# Sell the gate nest and put a Long sight crew on the first straight.
const RAY:="s1 m3 f0 u2 u2 v3 x1 u3 u4 u4 f5 v5 u5 w2 u6 u6"

# Four paired controls use the identical order book without the crane,
# salvage, repairs, targeting changes or Spillway.
const ORDERS={
	"Fuse":FUSE, "Cargo":CARGO, "Ballast":BALLAST,
	"Points":POINTS, "Press":PRESS, "Ray":RAY,
	"Mirror":CARGO, "Turnout":POINTS, "Siding":PRESS, "Flint":RAY,
}
