extends RefCounted
const Book=preload("res://test/frontier/thaw/register.gd")
const NAMES:=["Backwash","Cold return","Gate watch","Two pits"]
const PLANS:=[
	[[4,"condenser"],[0,0],[0,0],[8,"sight"],[4,0],[4,0],[8,1],[8,1],[5,"repeater"],[5,1],[5,1],[9,"repeater"],[9,0],[9,0],[7,"mortar"],[7,0],[7,0],[3,"repeater"],[3,1],[3,1]],
	[[0,0],[3,"condenser"],[0,0],[6,"sight"],[3,1],[6,0],[3,1],[6,0],[8,"repeater"],[8,1],[8,1],[9,"repeater"],[9,1],[9,1],[4,"mortar"],[4,0],[4,0],[1,"winch"],[1,1],[1,1]],
	[[0,0],[8,"sight"],[0,0],[8,1],[5,"repeater"],[8,1],[5,0],[5,0],[10,"repeater"],[10,1],[10,1],[4,"winch"],[4,0],[4,0],[3,"mortar"],[3,1],[3,1],[1,"repeater"],[1,0],[1,0]],
	[[6,"mortar"],[0,0],[0,0],[6,0],[6,0],[3,"mortar"],[3,0],[3,0],[8,"sight"],[8,1],[8,1],[9,"repeater"],[9,0],[9,0],[4,"repeater"],[4,0],[4,0]]]

static func section(_g,e)->int:
	return 0 if e.segment<8*18 else (1 if e.segment<16*18 else 2)

static func issue(g,branch:int):
	var stages:={}
	for row in PLANS[branch]:
		var site:Vector2=g.map.sites[row[0]]
		var post:={}
		for t in g.towers:
			if g._point(t).is_equal_approx(site):post=t;break
		if row[1] is String:
			if not post and not g.build(site,row[1]):return
		else:
			stages[row[0]]=stages.get(row[0],1)+1
			if not post or (post.level<stages[row[0]] and not g.upgrade(post.id,row[1])):return

static func attend(g,steady:=false,hold_oil:=false):
	if not steady and not g.rules.lock:
		var waiting:=[0,0]
		for e in g.enemies:
			var bank:int=g.rules.bank(e)
			if bank<0:continue
			waiting[bank]+=1+(4 if e.type in ["flush","boiler"] else 0)
		if waiting[g.rules.hot]>waiting[1-g.rules.hot]:g.rules.divert(g)
	for w in g.wrecks.duplicate():
		if w.value>=26 or g.contested(w):g.collect(w.id)
	if not hold_oil and g.charged and g.wave>=5:
		for e in g.enemies:
			if e.get("working",false) and (e.type=="boiler" or not g.inspection()):
				if g.use_spill(g._point(e)):break
