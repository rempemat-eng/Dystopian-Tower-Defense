extends RefCounted
const Book=preload("res://src/regional/line/book.gd")
const Shifts=Book.Shifts
const Commission=preload("res://src/regional/line/commission.gd")
const Game=preload("res://src/game.gd")
const Locals=preload("res://test/frontier/relief/order.gd").DESKS

static func signed_book()->Book:
	var record:=Book.new(false)
	for id in Book.IDS:record.results[id]={Book.CAMPAIGN:Vector2i(2,14)}
	return record

static func fresh(index:int,record:Book):
	var mode:=Shifts.mode(index,3)
	var id:String=Book.IDS[index]
	var g
	if index<4:g=Game.new(index,mode)
	elif index<8:g=Locals[id].make(mode)
	else:g=load("res://src/regional/%s/register.gd"%id).make(mode)
	if not Commission.issue(g,record,index,false,true):return null
	Shifts.apply(g,index,3)
	return g
