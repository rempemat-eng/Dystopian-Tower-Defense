extends RefCounted
## Each order reads the same painted sites as the player. A numbered item
## orders the next fitting. Stop at the first line we cannot afford.
const NAMES:=["On the hook","Day book","Long quay","Slipway"]
const PLANS:=[
	[[1,"scale"],[6,"repeater"],[0,0],[1,0],[6,0],[0,0],[6,0],[1,0],[3,"mortar"],[3,0],[3,0],[7,"sight"],[7,0],[7,0],[5,"repeater"],[5,0],[5,0]],
	[[2,"scale"],[0,0],[6,"repeater"],[2,1],[0,0],[6,1],[2,1],[6,1],[3,"sight"],[3,1],[3,1],[5,"pitch"],[5,0],[5,0],[8,"repeater"],[8,0],[8,0],[10,"sight"],[10,0],[10,0]],
	[[0,0],[6,"sight"],[0,0],[6,0],[6,0],[1,"scale"],[1,0],[1,0],[2,"mortar"],[2,0],[2,0],[7,"repeater"],[7,0],[7,0],[5,"pitch"],[5,0],[5,0]],
	[[1,"scale"],[3,"repeater"],[0,1],[1,1],[3,0],[1,1],[3,0],[0,1],[6,"sight"],[6,0],[6,0],[5,"mortar"],[5,0],[5,0],[8,"sight"],[8,0],[8,0]]]

static func section(g,e)->int:
	return 2 if e.distance>=g.map.merge else e.grade

static func issue(g,branch:int,substitute:=false):
	var wanted:={}
	for row in PLANS[branch]:
		var p:Vector2=g.map.sites[row[0]]
		var post:={}
		for t in g.towers:
			if g._point(t).is_equal_approx(p):post=t;break
		if row[1] is String:
			var kind:String="repeater" if substitute and row[1]=="scale" else row[1]
			if not post and not g.build(p,kind):return
		else:
			wanted[row[0]]=wanted.get(row[0],1)+1
			if not post or (post.level<wanted[row[0]] and not g.upgrade(post.id,row[1])):return

static func attend(g):
	var cab:Dictionary=g.rules.passenger(g)
	if cab and g.rules.last_call!=g.wave:
		if cab.warning>0. or (g.wave<10 and cab.type=="sling" and g.rules.fraction<.75):
			g.rules.call_lift(g)
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.owner>=0 or g.contested(w):g.collect(w.id)
	if g.charged and g.wave>=4:
		for e in g.enemies:
			if g.inspection() and e.type!="shop":continue
			if e.x>2.65 and e.x<8. and e.type in ["sling","hauler","shop"]:
				g.use_spill(g._point(e))
				break
