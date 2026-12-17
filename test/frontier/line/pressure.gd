extends RefCounted
## Read-only sampler shared by both playback speeds. All clocks are
## combat tenths, including the approach from the outer entry.
var rows:=[]
var layout:={}
var current:Dictionary
var base:=0
var quiet:=0
var end:=0.
var before:=0

func start(g):
	base=g.ledger.spent
	before=g.scrap
	quiet=0
	end=g.map.distances.back()
	current={"name":g.dispatch().name,"brief":g.dispatch().get("brief",""),"reach":0.,"left":end,
		"idle":0,"longest":0,"empty":0,"peak":0,"purchases":[],"cash_in":before,"lead":""}

func sample(g):
	var contact:=false
	current.peak=maxi(current.peak,g.enemies.size())
	if g.enemies.is_empty():current.empty+=1
	for cab in g.enemies:
		var distance:float=maxf(0.,end-cab.distance)
		var start_at:float=g.map.lengths(cab.grade)[0]
		current.reach=maxf(current.reach,1.-distance/(end-start_at))
		if distance<current.left:
			current.left=distance
			current.lead=cab.type
		if contact:continue
		for t in g.towers:
			if g._valid(t,cab):
				contact=true
				break
	if contact:
		quiet=0
	else:
		quiet+=1
		current.idle+=1
		current.longest=maxi(current.longest,quiet)

func gate(e:Dictionary):
	current.reach=1.
	current.left=0.
	current.lead=e.type

func finish(g):
	current.reach=snappedf(100.*current.reach,.1)
	current.left=snappedf(current.left,.01)
	current.spent=g.ledger.spent-base
	current.received=g.scrap-before+current.spent
	for t in g.towers:
		var code:="%s %s"%[t.type,"Issue" if t.level==1 else ("Q" if t.branch==0 else "E")+str(t.level)]
		if layout.get(t.id,"")!=code:current.purchases.append(code)
		layout[t.id]=code
	rows.append(current)
