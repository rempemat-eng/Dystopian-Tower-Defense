extends RefCounted
const ROSTER:=["repeater","bore","comb","grit","nest","rack"]
const GOOD:=[
	[2,"bore"],[9,"nest"],[0,1],[9,0],[2,0],[3,"grit"],
	[4,"repeater"],[2,0],[9,0],[4,0],[5,"rack"],[5,0],[5,0],
	[10,"bore"],[10,1],[4,0],[10,1],[0,1],[7,"nest"],[7,0],[7,0],
	[3,1],[3,1],[12,"comb"],[12,0],[12,0],[6,"bore"],[6,1],[6,1],
	[1,"repeater"],[1,0],[1,0],[8,"nest"],[8,0],[8,0]]
const A:=[
	[0,"repeater"],[1,"mortar"],[0,1],[1,1],[2,0],[3,"grit"],
	[4,"watch"],[2,0],[1,1],[4,0],[5,"sight"],[5,0],[5,0],
	[10,"mortar"],[10,1],[4,0],[10,1],[0,1],[7,"nest"],[7,0],[7,0],
	[3,1],[3,1],[12,"watch"],[12,0],[12,0],[6,"sight"],[6,1],[6,1],
	[9,"repeater"],[9,0],[9,0]]
const B:=[
	[2,"bore"],[0,"nest"],[1,0],[2,1],[0,0],[3,"comb"],
	[4,"blade"],[2,1],[1,0],[4,0],[5,"rack"],[5,0],[5,0],
	[10,"bore"],[10,0],[4,0],[10,0],[0,0],[7,"nest"],[7,0],[7,0],
	[3,1],[3,1],[12,"comb"],[12,0],[12,0],[6,"bore"],[6,1],[6,1],
	[9,"blade"],[9,0],[9,0]]
const WEAK:=[[1,"repeater"],[0,0],[1,0],[2,"mortar"],[4,"nest"],[2,0],[4,0]]
const BERTH:={"a":2,"b":1}
const OPENERS:={"a":"nest","b":"pitch"}
# Lower works cannot hire on the upper hairpin. Keep a fast gun at
# the entry and split the near-portal defence between both lower turns.
const CHALLENGE:=[
	[2,"bore"],[14,"nest"],[0,1],[14,0],[2,0],[3,"grit"],
	[4,"repeater"],[2,0],[14,0],[4,0],[8,"rack"],[8,0],[8,0],
	[10,"bore"],[10,1],[4,0],[10,1],[0,1],[7,"nest"],[7,0],[7,0],
	[3,1],[3,1],[12,"comb"],[12,0],[12,0],[6,"bore"],[6,1],[6,1]]
