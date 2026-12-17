extends RefCounted
const ROSTER:=["repeater","nest","sight","ferry_hand","watch","capstan"]
const GOOD:=[
	[1,"nest"],[3,"watch"],[0,1],[1,1],[1,1],[0,1],
	[2,"ferry_hand"],[4,"sight"],[4,0],[5,"sight"],[6,"capstan"],[2,0],
	[2,0],[4,0],[9,"sight"],[9,0],[9,0],[5,1],
	[5,1],[7,"repeater"],[7,0],[7,0],[6,1],[6,1],
	[8,"repeater"],[8,0],[8,0]]
const A:=[
	[0,"repeater"],[3,"watch"],[0,1],[1,1],[1,1],[0,1],
	[2,"ferry_hand"],[4,"mortar"],[4,0],[5,"mortar"],[6,"capstan"],[2,0],
	[2,0],[4,0],[9,"mortar"],[9,0],[9,0],[5,1],
	[5,1],[7,"repeater"],[7,0],[7,0],[6,1],[6,1],
	[8,"repeater"],[8,0],[8,0]]
const B:=[
	[1,"repeater"],[0,1],[3,"watch"],[1,0],[2,"rack"],[0,1],
	[1,0],[2,0],[2,0],[6,"capstan"],[6,1],[6,1],
	[5,"mortar"],[5,0],[4,"winch"],[5,0],[4,0],[4,0],
	[3,0],[3,0],[8,"mortar"],[8,0],[8,0],[9,"rack"],
	[9,1],[9,1]]
const WEAK:=[[1,"repeater"],[0,0],[1,0],[2,"mortar"],[5,"sight"],[2,0],[5,0]]
const BERTH:={"a":1}
const OPENERS:={"a":"nest","b":"repeater"}
