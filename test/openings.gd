extends SceneTree
const Game=preload("res://src/game.gd")
var Map := preload("res://src/map.gd").new()
const Defense=preload("res://test/defense.gd")
## Additional parameter sweep. Run with -s test/openings.gd -- rounded
const openings={
	"intro":"m2 v1 u2 r5 u1 u2 v3 m7 v4 f8 u5 u3 u4 u5 a3 u6",
	"turns":"m2 v1 u2 r8 u1 u2 v3 u3 m6 v4 u4",
	"bend":"m2 v1 u2 r8 u2 v3 u1 u3 m6 v4 u4",
	"valley":"m6 v1 u2 r8 u1 u2 v3 u3 m2 v4 u4",
	"watch":"u1 u1 m2 r8 v3 u2 u2 u3 m6 v4 u4",
	"rear":"r8 v2 m2 u3 u3 u1 u1 u2 m6 v4 u4",
	"mark":"w2 m6 v1 u3 u3 r8 v4 u1 u2 u4",
	"cross":"m2 v1 u2 r5 u1 u2 v3 m8 v4 u4 u3",
	"split":"m2 v1 u2 r8 u2 v3 r5 v4 u1 u3 u4"
}
var failures=0
func _initialize():
	quit(1)
	var args=OS.get_cmdline_user_args()
	if not "noplayer" in args:
		for latency in [1.5,1.0,2.0]: play("intro",latency,"rounded" in args)
	if not "nopassive" in args:
		for key in openings: play(key,0.0,"rounded" in args)
	quit(1 if failures else 0)
func play(plan,delay,rounded):
	var d=Defense.new(openings[plan],false)
	var g=d.g
	var income=[]
	var water=[]
	var bank=[]
	var taps=[]
	var clicks=0
	var hook=0
	var tow=0
	var rams=0
	var boss={}
	var paid=[]
	var summary={}
	var spills=0
	var f=int(round(delay*4))
	var ready=0
	var frames=0
	for wave in range(1,11):
		if delay:
			for w in g.wrecks.duplicate():
				if g.collect(w.id): clicks+=1
		buy(d,rounded)
		paid.append(g.ledger.spent)
		if not g.start_wave():
			failures+=1
			break
		var tick=0
		var by_type={}
		while g.phase=="wave" and tick<660:
			if delay:
				if tick>0 and tick%60==0 and wave>=9: buy(d,rounded)
				for w in g.wrecks.duplicate():
					if not d.births.has(w.id): d.births[w.id]=frames
					if not w.hooked and frames>=ready and frames-d.births[w.id]>=f and g.collect(w.id):
						clicks+=1
						ready=frames+3
						break
			for e in g.enemies:
				if e.type!="boss": continue
				boss=e
				if delay and e.warning>0 and e.warning<=1 and g.charged and g.use_spill(Vector2(e.x,e.z)):spills+=1
			g.step(.25)
			frames+=1
			tick+=1
			for e in g.events:
				if e.kind=="hook":hook+=1
				elif e.kind=="tow":tow+=1
				elif e.kind=="rush":rams+=1
				elif e.kind=="leak":
					by_type[e.type]=by_type.get(e.type,0)+1
			g.events.clear()
		if g.phase=="wave":failures+=1;break
		if by_type: summary[wave]=by_type
		income.append(g.ledger.salvage)
		water.append(g.water)
		bank.append(g.scrap)
		taps.append(clicks)
		if g.phase!="build": break
	var l=g.ledger
	if delay and (g.phase!="won" or g.water<5 or g.water>12):
		failures+=1
		push_error("Opening falls outside the expected water band")
	if not delay and (g.phase!="lost" or g.wave>8):
		failures+=1
		push_error("Passive order reached the final two waves")
	print("Wave end cash ",bank)
	if g.scrap!=Game.START_SCRAP+l.bounty+l.tags+l.salvage+l.waves+l.sales-l.spent or (not delay and l.salvage!=0) or g.pickups.saved!=clicks:
		failures+=1
		push_error("Incorrect ledger")
	print("%s delay=%s result=%s water=%s leaks=%s spent=%s clicks=%d salvage=%d tags=%d cash=%d spills=%d hooks=%d tows=%d crush=%d theft=%d boss=%s rams=%d"%[plan,delay,g.phase,water,summary,paid,clicks,l.salvage,l.tags,g.scrap,spills,hook,tow,g.pickups.crushed,g.pickups.stolen,"none" if not boss else "%.1fm/%dhp"%[boss.distance,maxi(0,boss.hp)],rams])
	if delay: print("  Cumulative clicks %s manual %s"%[taps,income])
func buy(d,rounded):
	if not rounded:
		d.buy()
		return
	while d.orders:
		var q=d.orders[0]
		var n=int(q.substr(1))
		if q[0] in ["u","v"]:
			if not d.g.upgrade(n,int(q[0]=="v")):break
		elif not d.g.build(Map.ground(Map.screen(Map.sites[n]).round()),Defense.TYPES[q[0]]): break
		d.orders.remove_at(0)
