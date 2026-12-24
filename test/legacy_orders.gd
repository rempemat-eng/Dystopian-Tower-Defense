extends RefCounted
## Common orders for the ten-wave challenge, its 2× reload trace and the
## Salt Overtime opening. The campaign uses frontier/line/modes_runs.gd.
const Driver=preload("res://test/defense.gd")

# Salt. Keep pad 02 empty. Cover the return with a second Ratchet, then
# hire a Listening set on pad 07 for the Augers escaping the queue.
const CLOSED:="m2 v1 u2 u2 u1 r3 v3 u3 r4 v4 u4 x5 v5 u5 m6 v6 u6"

const CHALLENGES:=[Driver.PLANS.Air,Driver.QUARRY.Latch,CLOSED,Driver.COAST.Cable]

static func challenge(stop:int)->Driver:
	return pilot(CHALLENGES[stop])

static func pilot(plan:String)->Driver:
	var crew:=Driver.new(plan,true)
	if plan==CLOSED:
		# Spend crane receipts every 15 s from wave 3. Keep the
		# Spillway budget for the Listening set and final repairs.
		crew.field_orders=3
		crew.use_spills=false
	return crew
