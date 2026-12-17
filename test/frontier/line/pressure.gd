extends RefCounted
## Read-only sampler shared by both playback speeds. All clocks are
## combat tenths, including the approach from the outer entry.
var rows:=[]
var layout:={}
var tick:=0
var paid:=0
var hires:=0
var upgrades:=0
var branch_choices:=0
var signature:=0
var stages:={}
var classic:=false
var current:Dictionary
var base:=0
var quiet:=0
var end:=0.
var before:=0

func start(g):
	base=g.ledger.spent
	before=g.scrap
	tick=0
	paid=base
	classic=g.line_contract<0 or not g.has_method("field_stats")
	if not classic:
		for t in g.towers:layout[t.id]=t.stage
	quiet=0
	end=g.map.distances.back()
	current={"name":g.dispatch().name,"brief":g.dispatch().get("brief",""),"reach":0.,"left":end,
		"idle":0,"longest":0,"empty":0,"peak":0,"purchases":[],"receipts":[],"cash_in":before,"lead":""}

func meta()->Dictionary:
	return {"hires":hires,"upgrades":upgrades,"branches":branch_choices,"signatures":signature,"stages":stages}

# Sample the cash register before an absence control temporarily removes
# the crew. WEAK may finish a goal between waves, paying each part.
# Receipts carry tenths, post ID, current stage, branch and exact scrap.
func purchases(g):
	if classic or g.ledger.spent==paid:return
	var left:int=g.ledger.spent-paid
	var work:Dictionary
	for t in g.towers:
		if not layout.has(t.id):
			hires+=1
			var price:int=g.tower_spec(t.type).cost
			left-=price
			current.purchases.append(t.type+" Issue")
			current.receipts.append([tick,t.id,1,-1,price])
			layout[t.id]=1
		if t.stage==layout[t.id]:continue
		assert(not work and t.stage>layout[t.id])
		work=t
	if work:
		for step in range(layout[work.id]+1,work.stage+1):
			var side:int=-1 if step<=3 else work.branch
			var cost:int=g.field_stats(work.type,step,maxi(0,side)).stage_cost
			left-=cost
			current.purchases.append(work.type+" "+g.stage_label(step,side))
			current.receipts.append([tick,work.id,step,side,cost])
			upgrades+=1
			branch_choices+=int(step==4)
			signature+=int(step==6)
		layout[work.id]=work.stage
	assert(left==0)
	paid=g.ledger.spent

func sample(g):
	purchases(g)
	tick+=1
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
		# The driver samples before each 0.1 s step. The first sample
		# therefore measures t=0, regardless of the playback speed.
		if not current.has("first"):current.first=snappedf((tick-1)*.1,.1)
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
	stages.clear()
	for t in g.towers:
		if classic:
			var code:="%s %s"%[t.type,"Issue" if t.level==1 else ("Q" if t.branch==0 else "E")+str(t.level)]
			if layout.get(t.id,"")!=code:current.purchases.append(code)
			layout[t.id]=code
		else:stages[t.id]=[t.type,t.stage,t.branch]
	rows.append(current)
