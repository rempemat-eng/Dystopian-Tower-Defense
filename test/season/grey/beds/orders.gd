extends RefCounted
const ROSTER:=["repeater","nest","mortar","winch","watch","blade"]
const GOOD:=[
	[1,"nest"],[2,"mortar"],[10,"watch"],[0,0],[1,0],[1,0],[0,0],
	[4,"repeater"],[3,"blade"],[2,0],[3,0],[2,0],[4,0],
	[5,"nest"],[5,1],[5,1],[6,"watch"],[6,0],[7,"winch"],[8,"mortar"],
	[8,1],[3,0],[4,0],[6,0],[8,1],[7,0],[7,0],[9,"repeater"],[9,1],[9,1]]
const A:=[
	[0,"repeater"],[2,"mortar"],[10,"watch"],[0,0],[1,1],[1,1],[0,0],
	[3,"repeater"],[4,"pitch"],[2,0],[2,0],[4,0],[3,0],
	[5,"pitch"],[5,1],[5,1],[6,"repeater"],[6,0],[7,"rack"],[8,"watch"],
	[8,1],[3,0],[4,0],[6,0],[7,0],[7,0],[8,1],[9,"repeater"],[9,0],[9,0]]
const B:=[
	[0,"repeater"],[1,"nest"],[10,"watch"],[0,0],[1,1],[0,0],[1,1],
	[4,"sight"],[3,"pitch"],[2,0],[3,0],[2,0],[4,0],
	[5,"nest"],[5,1],[5,1],[6,"watch"],[6,0],[7,"pitch"],[8,"mortar"],
	[8,1],[3,0],[4,0],[6,0],[8,1],[7,0],[7,0],[9,"sight"],[9,0],[9,0]]
const WEAK:=[[1,"repeater"],[2,"mortar"],[0,0],[4,"repeater"],[1,1]]
const OPENERS:={"a":"nest","b":"mortar"}
const BERTH:={"a":1,"b":2}
