extends RefCounted
const Duty=preload("res://test/frontier/return/duty.gd")
const Canal=preload("res://test/frontier/canal/definition.gd")
const Mill=preload("res://test/frontier/mill/register.gd")
const PLAN:={
	"mill":[["sorter",1],["sight",6],["bell",2],[2,1],["repeater",8],[1,0],[2,1],[1,0],[5,1],[5,1],[3,0],[3,0],["mortar",3],[6,0],[6,0]],
	"canal":[["block",3],["gang",1],["repeater",6],[1,0],[2,1],[2,1],[1,0],[4,1],[4,1],[3,1],[3,1],["sight",9],[5,0],[5,0]]}
# Give the gate another damage post early. The first order spends that
# stock weighing loads instead. Both contracts are open to either mode.
const CHECK:={
	"mill":[["sorter",1],["repeater",8],["repeater",3],[1,0],[3,1],[2,0],[3,1],[2,0],[1,0],["sight",6],[4,0],[4,0],[5,1],[5,1]],
	"canal":[["block",3],["gang",1],["repeater",6],[1,0],[4,1],[1,0],[2,0],[4,1],[2,0],["sight",9],[3,1],[3,1],[5,0],[5,0]]}
# On the short Drought shift, watch the far arrival instead of trying
# to hold both courts. Keep the last unit of water for the press.
const OUTSIDE:=[["sorter",1],["repeater",8],["sight",6],[1,0],[1,0],[3,1],[3,1],[2,1],[2,1],["repeater",3],[4,1],[4,1]]
var outside:=false
var left:=[]
var g
var action_count:=0
func _init(site:String,mode:int,branch:=1,matched:=false):
	g=Canal.make(mode) if site=="canal" else Mill.make(mode)
	Duty.commission(g)
	left=(PLAN if branch or matched else CHECK)[site].duplicate(true)
	outside=site=="mill" and mode==2 and not branch and not matched
	if outside:left=OUTSIDE.duplicate(true)
	for p in left:
		if p[0] is int and p[0]==2:p[1]=branch

func buy():
	g.clear_yard()
	while left:
		var p:Array=left[0]
		if p[0] is String:
			if not g.build(g.map.sites[p[1]],p[0]):break
		elif not g.upgrade(p[0],p[1]):break
		left.pop_front()

func attend():
	# At the break in a group there is enough time to spend money. In
	# Drought there is not enough water to wait for the next dispatch.
	if outside and g.wave==4 and g.charged:
		for e in g.enemies:
			if e.type=="press" and e.x>12.7:g.use_spill(g._point(e))
	action_count+=1
	if g.mode==2 and action_count%60==0:
		buy()
		for t in g.towers:
			if t.type=="sight":g.set_priority(t.id,"strongest")
	if g.map.id=="canal":
		if g.rules.prize(g):g.rules.wind(g)
		for e in g.enemies:
			if e.type=="boss" and e.warning>0. and g.charged:g.use_spill(g._point(e))
	else:
		var count:=[0,0]
		for e in g.enemies:
			if e.type=="press" and e.x<6.:count[1]+=12
			elif e.type=="dray" and e.x<6.:count[e.grade]+=1
			if g.charged and not (outside and g.wave==3) and (e.type=="service" and e.get("service_left",0.)>0. or e.type=="press" and e.armor>0):
				g.use_spill(g._point(e))
		if count[1-g.rules.open]>count[g.rules.open]:g.rules.transfer()
	for w in g.wrecks.duplicate():g.collect(w.id)
