extends RefCounted
## Six winning intents. All but Plate use the five crews issued on the Pass.
## The letters and site IDs use test/defense.gd's normal shop commands.
const ORDERS={
	# Recovery crews and a second drum on the return crossing.
	"Tow":"w2 r4 v1 v3 u1 u3 v2 u2 r3 u4 u4 m9 u5 u5 w5 v6 u6 r14 u7",
	# Burst crews on both flight lines. Manual salvage for the challenge.
	"Air":"r2 u2 v1 r3 u1 u2 u3 u3 m9 v4 m4 u5 u5 u4 r14 v6",
	# Long sight on the junction and a second watch over the east cut.
	"Glass":"f2 u2 v1 u2 u1 r4 u3 u3 r3 v4 u4 f9 u5 u5 a5 u6 u6 r14",
	# No blast. Hold the high bank and concentrate on individual cabs.
	"Yard":"w3 v1 r2 u3 u1 u3 r4 v4 u4 f9 u5 u5 v2 u2 r17 v6 u6",
	# Road comb and Stovepipe hold back the queue on the south turn.
	"Sun":"a2 r4 v1 u3 u3 u1 m3 u4 u4 f5 u5 u5 r10 v6 u6 u2 u2 r14 u7",
	# Replay only. Return the starter, transfer a Cloudburst from the Cut.
	"Plate":"s1 m2 f3 x4 u2 v3 u2 u3 v4 u4 m5 u5 u5 w9 u6 u6",
	# Active with the reservoir left open. The same input policy is insufficient.
	"Bowl":"m11 v1 u2 r13 u1 u2 v3 m14 v4 f17 u5 u3 u4 u5 a1 u6",
	# Shopping between waves only. No local orders or collection.
	"Legacy":"w2 m11 r5 u2 v1 u3 a6 u3 u4 v5 f8 u6 u5 u1 u4 u6 u2 r9 v7 u7 m7 u8",
	"Broker":"w2 u2 v1 m11 u3 u3 u1 f7 u4 u4 r6 u5 u5 m8 v6 u6 u2",
	"Twin":"v1 m2 v2 u2 u1 r6 v3 u3 f7 u4 u4 m3 u5 u5 r8",
	"Foundry":"v1 m2 v2 u2 u1 m3 v3 u3 m6 v4 u4",
}
