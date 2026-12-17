extends RefCounted
## A signed refit instruction is a goal, not a free jump in grade.
## Record one payment at a time. Revisit unfinished work two seconds
## later, then wait for the normal salvage check if cash has run out.
## The four-post novice visits only between waves and buys at most one
## increment per instruction. Archive films retain two-click refits.
var due:=-1
var now:=0

func visit(tick:=0):
	now=tick
	due=-1

func ready(tick:int,normal:bool)->bool:
	if due>=0:
		if tick<due:return false
	elif not normal:return false
	visit(tick)
	return true

func fit(g,id:int,side:int,full:=true)->bool:
	var post:Dictionary=g.tower_at(id)
	if not post:return false
	if g.line_contract<0 or not post.has("stage"):return g.upgrade(id,side)
	if due>=0:return false
	var stage:int=post.stage
	var key:int=0 if stage<3 else (side if stage==3 else post.branch)
	if not g.upgrade(id,key):return false
	due=now+20
	return not full or post.stage in [4,6]
