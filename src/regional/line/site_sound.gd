extends RefCounted
## Machinery follows physical transitions, not a wall-clock loop. A seek
## seeds the switches without playing all the events missed in between.
var previous:={}
var wave:=-1
var last_clock:=-1.

static func _store(a,tag:String,db:float):
	a._finish(tag)
	a._trim[a._clips[tag]]=db

func fit(a,site:String):
	var state:int=a._rng.state
	match site:
		"siphon":
			a._knock(0.,84.,.18,.45)
			a._plate(.019,382.,.29,.16)
			a._air(.036,1390.,.85,.42)
			a._air(.31,504.,.88,.29)
			_store(a,"stand_open",-5.)
			a._air(0.,617.,.24,.12)
			a._knock(.11,106.,.17,.33)
			_store(a,"stand_shut",-8.)
		"draw":
			for i in 4:a._plate(.041*i,502.-i*33.,.08,.11)
			a._knock(.18,163.,.135,.38)
			_store(a,"screen_pawl",-5.)
			a._plate(0.,266.,.18,.22)
			a._plate(.062,431.,.12,.21)
			_store(a,"landing_pin",-10.)
		"registry":
			for i in 5:a._air(.24*i,1500.+i*331.,.72,.19)
			a._tone(.11,525.,691.,.76,.027)
			_store(a,"salt_wind",-7.)
			a._air(0.,2590.,.59,.33)
			for i in 6:a._knock(.074*i,93.+7.*i,.1,.17)
			_store(a,"cut_drift",-6.)
		"ferry":
			a._horn(0.,122.,108.,.68,.20)
			a._horn(.035,181.,162.,.64,.14)
			_store(a,"tug_arrival",-6.)
			for i in 5:a._plate(.06*i,257.+132.*(i%3),.098,.13)
			a._knock(.27,109.,.14,.25)
			_store(a,"chain_stop",-8.)
			a._knock(.0,112.,.128,.28)
			a._air(.04,1690.,.36,.12)
			_store(a,"grab_shut",-10.)
	a._rng.state=state

func _flags(g,at:float)->Dictionary:
	var flags:={}
	match g.map.id:
		"siphon":
			flags[&"header"]="stand_open" if g.rules.open>0. else "stand_shut"
		"draw":
			flags[&"lift"]=[floori((at-3.5)/7.),"landing_pin"]
			for e in g.enemies:
				if e.type=="shutter":flags[e.id]=[e.screen>=.66,"screen_pawl"]
		"registry":
			if g.rules.drift():flags[&"wind"]="salt_wind"
			if g.rules.ploughed>0.:flags[&"rake"]="cut_drift"
		"ferry":
			var grab:=fposmod(at,18.6)/18.6
			flags[&"grab"]=[grab>=.105 and grab<.615,"grab_shut"]
			flags[&"lift"]=[g.rules.lifted,"chain_stop"]
			for e in g.enemies:
				if e.get("machine")=="ballast":flags[e.id]="tug_arrival"
				elif e.type=="ferry_cart":flags[e.id]="chain_stop"
			for post in g.towers:
				if post.type=="ferry_hand" and post.get("haul",0.)>0.:flags[-post.id]="chain_stop"
	return flags

func cues(g,at:float)->Array:
	var result:=[]
	var live:bool=g.phase=="wave"
	var current:=_flags(g,at) if live else {}
	if live and wave==g.wave and at>last_clock and at-last_clock<=.31:
		for key in current:
			var v=current[key]
			if v is Array:
				if previous.has(key) and previous[key][0]!=v[0]:result.append(v[1])
			elif previous.get(key)!=v:result.append(v)
	previous=current
	last_clock=at
	wave=g.wave if live else -1
	return result
