extends RefCounted
## First-visit shifts only. Prism sells the gate watch and covers the
## Gliders from the scale. High and Bus have no blast coverage.
const ORDERS={
	# Lay in the Pitch pot at the scale before finishing the return watch.
	"Lift":"w1 v1 u1 m2 u3 u3 x5 u4 u4 v2 u2 r14 u5 p11 u6 u5 u6 w3",
	"Pier":"m1 u2 v1 u2 m2 u1 u3 u3 m3 v4 u4 a11 u5 u5 r4 v6 u6",
	"Latch":"m1 v1 u2 w2 v3 u2 u1 p11 u4 u4 m3 u5 u5 f14 u6 u6",
	"High":"r2 v1 v2 u2 u1 p1 u3 u3 f3 v4 u4 r14 v5 u5 p11 u6 u6 r9",
	"Bus":"v1 r2 v2 u1 u2 r1 v3 u3 f3 v4 u4 f14 u5 u5 r5 u6 u6 r11 v7",
	"Prism":"s1 m2 x1 u2 u2 u3 u3 m3 u4 u4 f5 u5 u5 p11 u6 u6 x4 u7",
	# Compare passive orders to their active counterparts where possible.
	# Needle matches Bus. Chain follows Lift to the first handover. Both rely on automatic recovery where available.
	"Needle":"v1 r2 v2 u1 u2 r1 v3 u3 f3 v4 u4 f14 u5 u5 r5 u6 u6 r11 v7",
	"Brake":"r2 v1 v2 u2 u1 m1 u3 u3 f3 v4 u4 r14 v5 u5 p11 v6 u6",
	"Blast":"m2 u2 v1 u2 m3 v3 u3 u1 f5 u4 u4 a1 u5 u5",
	"Chain":"w1 v1 u1 m2 u3 u3 x5 u4 u4 v2 u2 r14 u5 u5 p11 u6 u6 w3",
	# Gauge sets a constant crew for the fan bearing comparisons.
	# Ridge closes its books after the fourth emplacement.
	"Gauge":"m1 v1 u2 w2 v3 u2 u1 x5 v4 u4 m3 u5 u5 f14 u6 u6",
	"Ridge":"m1 u2 v1 u2 m2 u3 u3 u1 m3 v4 u4",
}
