extends RefCounted
## Each dispatch buys the next affordable item, using the same prices and
## placement reservations as a player. First number is a marked site,
## a string places a crew and a number orders its next upgrade.
const Book=preload("res://test/frontier/mill/register.gd")
const NAMES:=["Hand stamp","Knock off","Outside line","Late cover"]
const PLANS:=[
	[[2,"bell"],[3,"repeater"],[8,"repeater"],[2,0],[0,0],[2,0],[8,1],[0,0],[5,"sight"],[8,1],[3,0],[3,0],[5,0],[5,0],[7,"repeater"],[7,0],[7,0],[9,"winch"],[9,1],[9,1]],
	[[2,"bell"],[4,"repeater"],[8,"repeater"],[2,1],[4,0],[2,1],[4,0],[8,0],[8,0],[0,1],[0,1],[7,"comb"],[7,0],[7,0],[5,"mortar"],[5,0],[5,0],[6,"repeater"],[6,0],[6,0]],
	[[6,"sight"],[7,"repeater"],[0,0],[7,0],[0,0],[6,0],[7,0],[6,0],[8,"comb"],[8,0],[8,0],[1,"repeater"],[1,0],[1,0],[4,"winch"],[4,1],[4,1],[9,"mortar"],[9,0],[9,0]]]

static func issue(g,branch:int):
	# The grid order tests a crew change at the final whistle. It
	# deliberately trades damage at the gate for recovery on the bend.
	if branch==3:
		if g.wave<10:
			issue(g,0)
			return
		for t in g.towers.duplicate():
			if t.type=="repeater" and g._point(t).is_equal_approx(g.map.sites[8]):
				g.sell(t.id)
				g.build(g.map.sites[8],"comb")
				g.build(g.map.sites[9],"winch")
		return
	var wanted:={}
	for row in PLANS[branch]:
		var p:Vector2=g.map.sites[row[0]]
		var post:={}
		for t in g.towers:
			if g._point(t).is_equal_approx(p):post=t;break
		if row[1] is String:
			if not post and not g.build(p,row[1]):return
		else:
			wanted[row[0]]=wanted.get(row[0],1)+1
			if not post or post.level<wanted[row[0]] and not g.upgrade(post.id,row[1]):return

static func attend(g):
	if not g.rules.lock:
		var score:=[0,0]
		for e in g.enemies:
			if e.x>6. or e.x< (-25. if e.type=="press" else -16.) or e.z>5.:continue
			if e.type=="press":score[e.grade]+=9
			if e.type=="dray":score[e.grade]+=2
			score[e.grade]+=1
		if score[1-g.rules.open]>score[g.rules.open]:g.rules.transfer()
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.get("owner",-1)>=0 or g.contested(w):g.collect(w.id)
	if g.charged and g.wave>=5:
		for e in g.enemies:
			if e.grade==1 and e.x>=-13. and (e.type=="press" or e.type=="service" and e.get("service_left",0.)>.35):
				g.use_spill(g._point(e))
				break
