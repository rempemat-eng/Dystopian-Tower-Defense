extends RefCounted
const ROSTER:=["repeater","nest","watch","sorter","mortar","bore"]
const GOOD:=[
	[1,"nest"],[3,"watch"],[0,1],[1,1],[1,1],[0,1],
	[2,"mortar"],[4,"bore"],[2,0],[4,1],[2,0],[5,"nest"],[5,0],[5,0],
	[6,"sorter"],[6,1],[6,1],[4,1],[9,"mortar"],[9,1],[9,1],[8,"repeater"],[8,0],[8,0],
	[10,"bore"],[10,0],[10,0],[12,"nest"],[12,1],[12,1]]
const A:=[
	[0,"repeater"],[3,"watch"],[0,1],[1,1],[1,1],[0,1],
	[2,"mortar"],[4,"sight"],[2,0],[4,0],[2,0],[5,"nest"],[5,1],[5,1],
	[6,"winch"],[6,1],[6,1],[4,0],[9,"mortar"],[9,1],[9,1],[8,"repeater"],[8,0],[8,0],
	[10,"sight"],[10,0],[10,0],[12,"nest"],[12,1],[12,1]]
const B:=[
	[0,"mortar"],[3,"watch"],[0,1],[1,1],[1,1],[0,1],
	[2,"nest"],[4,"rack"],[2,0],[4,1],[2,0],[5,"nest"],[5,1],[5,1],
	[6,"sorter"],[6,1],[6,1],[4,1],[9,"mortar"],[9,1],[9,1],[8,"repeater"],[8,0],[8,0],
	[10,"rack"],[10,0],[10,0],[12,"nest"],[12,1],[12,1]]
const WEAK:=[[1,"nest"],[0,0],[1,1],[2,"mortar"],[5,"watch"],[2,0],[5,0]]
const BERTH:={"a":1,"b":1}
const OPENERS:={"a":"nest","b":"repeater"}
