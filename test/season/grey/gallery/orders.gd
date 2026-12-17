extends RefCounted
const ROSTER:=["repeater","bore","comb","grit","nest","rack"]
# Overlap across the return instead of spending both guns before the portal.
const GOOD:=[
	[2,"bore"],[10,"nest"],[0,1],[10,0],[2,0],[3,"grit"],
	[4,"repeater"],[2,0],[10,0],[4,0],[20,"rack"],[20,0],[20,0],
	[7,"bore"],[7,1],[4,0],[7,1],[0,1],[18,"nest"],[18,0],[18,0],
	[3,1],[3,1],[12,"comb"],[12,0],[12,0],[6,"bore"],[6,1],[6,1]]
const A:=[
	[0,"repeater"],[6,"mortar"],[0,1],[6,1],[2,0],[3,"grit"],
	[4,"watch"],[2,0],[6,1],[4,0],[20,"sight"],[20,0],[20,0],
	[10,"mortar"],[10,1],[4,0],[10,1],[0,1],[7,"nest"],[7,0],[7,0],
	[3,1],[3,1],[12,"watch"],[12,0],[12,0],[1,"sight"],[1,1],[1,1]]
const B:=[
	[2,"bore"],[0,"repeater"],[3,0],[2,1],[0,0],[10,"comb"],
	[4,"blade"],[2,1],[3,0],[4,0],[20,"flak"],[20,0],[20,0],
	[6,"bore"],[6,0],[4,0],[6,0],[0,0],[7,"repeater"],[7,0],[7,0],
	[10,1],[10,1],[12,"comb"],[12,0],[12,0],[18,"bore"],[18,1],[18,1]]
const WEAK:=[[1,"repeater"],[0,0],[1,0],[2,"mortar"],[4,"nest"],[2,0],[4,0]]
const BERTH:={"a":2,"b":3}
const OPENERS:={"a":"nest","b":"pitch"}
const CHALLENGE:=GOOD
