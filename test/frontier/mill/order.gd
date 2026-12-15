extends RefCounted
## Both rosters share a starter dispatch. One invests on the approach,
## the other closes a second lane with a nearby repeater.
const Book=preload("res://test/frontier/mill/register.gd")

static func issue(g,branch:int):
	if g.wave==1:
		g.build(g.map.sites[2],"bell")
		g.build(g.map.sites[3],"repeater")
		g.build(g.map.sites[8],"repeater")
	else:
		g.upgrade(2,branch)
		if g.wave>=3:
			if g.towers.size()<5:g.build(g.map.sites[5 if branch==0 else 4],"sight" if branch==0 else "repeater")
			for key in ([1,5,3,4] if branch==0 else [3,4,1,5]):
				if g.tower_at(key):g.upgrade(key,0)
			if g.wave==5 and g.scrap>=115:g.build(g.map.sites[7],"sight")

static func attend(g):
	if not g.rules.lock:
		var score:=[0,0]
		for e in g.enemies:
			if e.x>8. or e.x< -18.:continue
			if e.type=="press":score[e.grade]+=4
			if e.type=="dray":score[e.grade]+=2
			score[e.grade]+=1
		if score[1-g.rules.open]>score[g.rules.open]:g.rules.transfer()
	for w in g.wrecks.duplicate():
		if w.value>=26 or w.get("owner",-1)>=0:g.collect(w.id)
