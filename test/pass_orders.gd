extends RefCounted
## Six first-visit orders. Each signs out five of the six crews from the Pass.
## The letters and site IDs use test/defense.gd's normal shop commands.
const ORDERS={
	# Recovery crews and a second drum on the return crossing.
	"Tow":"w2 r4 u1 v3 u1 u3 v2 u2 m5 u4 u4 w3 v5 u5 m9 u6 u6",
	# Sell the gate, open with Long sight and put Cloudburst across both flights.
	"Air":"s1 f2 u2 m3 x4 u2 u3 u3 v4 u4 f9 u5 u5 a14 u6 u6 m5",
	# Two sight lines through the crossing, plus one over the eastern cut.
	"Glass":"f2 u2 v1 u2 u1 r4 v3 u3 f3 v4 u4 f9 u5 u5 a5 u6 u6 a14",
	# No blast. Mark the north turn, then hold the east return with a strip.
	"Yard":"w3 v1 r4 v3 u1 u3 f2 v4 u4 f5 u5 u5 f9 u6 v2 u2 a6 u6",
	# Road comb and Stovepipe hold back the queue on the south turn.
	"Sun":"a2 r4 v1 u3 u3 u1 m3 u4 u4 f9 u5 u5 f10 v6 u6 u2 u2",
	# Sell the gate and stagger two pits around the crossing. Cover both with Cloudburst.
	# Put the third pit at the reservoir entrance before calling recovery to the far bend.
	"Plate":"s1 m2 f3 x4 u2 v3 u2 u3 v4 u4 m5 u5 u5 m7 w9 u6",
	# Active with the reservoir left open. The same input policy is insufficient.
	"Bowl":"m11 v1 u2 r13 u1 u2 v3 m14 v4 f17 u5 u3 u4 u5 a1 u6",
	# Shopping between waves only. No local orders or collection.
	"Legacy":"w2 m11 r5 u2 v1 u3 a6 u3 u4 v5 f8 u6 u5 u1 u4 u6 u2 r9 v7 u7 m7 u8",
	"Broker":"w2 u2 v1 m11 u3 u3 u1 f7 u4 u4 r6 u5 u5 m8 v6 u6 u2",
	"Twin":"v1 m2 v2 u2 u1 r6 v3 u3 f7 u4 u4 m3 u5 u5 r8",
	"Foundry":"v1 m2 v2 u2 u1 m3 v3 u3 m6 v4 u4",
}
