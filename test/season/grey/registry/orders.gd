extends RefCounted
const ROSTER:=["repeater","mortar","nest","sight","comb","winch"]
const GOOD:=[
	[1,"mortar"],[5,"nest"],[0,0],[1,1],[5,0],[0,0],[1,1],[5,0],
	[2,"repeater"],[4,"sight"],[4,0],[2,1],[4,0],[2,1],
	[10,"sight"],[10,0],[10,0],[8,"mortar"],[8,0],[8,0],
	[14,"repeater"],[14,0],[14,0],[6,"nest"],[6,1],[6,1],[7,"repeater"],[7,0],[7,0]]
const A:=[
	[4,"mortar"],[5,"repeater"],[0,0],[5,0],[4,1],[0,0],
	[4,1],[5,0],[1,"mortar"],[2,"nest"],[2,0],[1,0],
	[2,0],[1,0],[3,"winch"],[3,0],[3,0],[14,"repeater"],
	[14,0],[14,0],[6,"repeater"],[6,1],[6,1],[10,"mortar"],
	[10,0],[10,0],[7,"nest"],[7,0],[7,0]]
const B:=[
	[4,"pitch"],[5,"repeater"],[0,0],[5,0],[4,1],[0,0],
	[4,1],[5,0],[1,"mortar"],[2,"nest"],[2,0],[1,0],
	[2,0],[1,0],[3,"watch"],[3,0],[3,0],[14,"flak"],
	[14,0],[14,0],[6,"flak"],[6,1],[6,1],[10,"mortar"],
	[10,0],[10,0],[7,"nest"],[7,0],[7,0]]
const OPENERS:={"a":"repeater","b":"mortar"}
