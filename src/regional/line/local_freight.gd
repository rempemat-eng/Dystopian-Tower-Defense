extends RefCounted
## Carry a local load without replacing the running map, its traffic,
## challenge or wave book. One letter can mean different jobs by district.
const Back=preload("res://src/regional/return/duty.gd")
const Second=preload("res://src/regional/relief/duty.gd")
const ROSTER:={
	"coast":{"n":Second.NEW.capstan},
	"canal":{"p":Back.PINCH,"n":Second.NEW.decant},
	"mill":{"l":Back.CARRIER,"n":Second.NEW.decant},
	"dock":{"n":Second.NEW.capstan},
	"thaw":{"n":Second.NEW.grit}
}

static func apply(g):
	if g.map.id not in ROSTER or g.freight:return
	var manifest:Dictionary=ROSTER[g.map.id]
	# The short contracts already own their dispatch letters and rules.
	for code in manifest:
		if code in g.convoy:return
	g.convoy.merge(manifest.duplicate(true))
	g.freight=Jobs.new()

class Jobs:
	func step(g):
		match g.map.id:
			"canal":
				Back.Buffers.bolt_from_lock(g)
				Second.Extra.unroll(g)
			"mill":
				Back.Sorting.unroll_felt(g)
				Second.Extra.unroll(g)
			"thaw":Second.Winter.skate(g)
			"dock":
				var van:Dictionary=g.rules.passenger(g)
				if van.get("tied",false) and g.rules.fraction<1.:
					van.tied=false
					g.rules.held=maxf(g.rules.held,1.6)

	func after_move(g):
		if g.map.id=="dock":
			Second.Harbour.set_hulls(g)
		elif g.map.id=="coast":
			# The same floats shield the van only on a live flooded stretch.
			# It stays in its lane. Only Tenders use the passing channel.
			for e in g.enemies:
				if e.type!="raft":continue
				var bank:int=g.rules.pocket(g,e)
				e.shielded=not e.moored and bank>=0 and g.rules.flooded(bank)

	func can_target(g,t:Dictionary,e:Dictionary)->bool:
		if g.line_contract>=0:return true
		if t.type=="repeater":
			if e.get("unfolded",false):return false
			if e.type=="sled" and Second.Winter.snow(g,e):
				return g._in_range(t,e,Second.Winter.SPRAY_RANGE)
		if e.get("shielded",false):return t.type in ["mortar","capstan"]
		if e.get("cover",0.)>0.:return t.type in ["mortar","sorter"]
		return true
