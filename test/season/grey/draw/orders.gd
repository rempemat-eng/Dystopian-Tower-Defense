extends RefCounted
const ROSTER:=["repeater","mortar","sight","nest","ball","flak"]
const GOOD:=[
	[1,"nest"],[6,"repeater"],[0,0],[1,1],[3,"repeater"],[0,0],
	[1,1],[2,"flak"],[6,1],[3,0],[4,"sight"],[7,"mortar"],
	[9,"ball"],[4,0],[7,0],[4,0],[7,0],[3,0],
	[6,1],[2,1],[2,1],[8,"nest"],[8,0],[8,0],
	[5,"mortar"],[5,1],[5,1],[9,1],[9,1],[11,"sight"],
	[11,1],[11,1],[14,"nest"],[14,1],[14,1]]
const A:=[
	[1,"mortar"],[0,"repeater"],[1,0],[6,1],[6,1],[1,0],
	[3,"pitch"],[2,"nest"],[2,0],[3,1],[2,0],[3,1],
	[5,"winch"],[4,"mortar"],[4,0],[4,0],[0,0],[0,0],
	[7,"mortar"],[7,0],[7,0],[8,"mortar"],[8,0],[8,0],
	[9,"nest"],[9,1],[9,1]]
const B:=[
	[0,"repeater"],[8,"repeater"],[1,0],[0,0],[0,0],[1,0],
	[2,"winch"],[3,"pitch"],[3,0],[4,"nest"],[4,0],[4,0],
	[3,0],[5,"pitch"],[6,"pitch"],[6,0],[6,0],[7,"rack"],
	[7,0],[7,0],[9,"nest"],[9,0],[9,0],[2,1],
	[5,0],[5,0]]
const WEAK:=[[1,"repeater"],[2,"mortar"],[0,0],[3,"sight"],[2,1]]
const OPENERS:={"a":"repeater","b":"nest"}
const BERTH:={"a":6,"b":1}
