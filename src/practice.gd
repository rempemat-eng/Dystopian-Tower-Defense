extends RefCounted
## A crew keeps its ranks and one capstone for the whole shift. Conditions use
## the target as it was when acquired, before its load is changed.
const STOCK:={}
static func matches(e:Dictionary,group:String)->bool:
	match group:
		"kite":return preload("res://src/flight.gd").airborne(e)
		"heavy":return e.type in ["hauler","boss","crawler","chain","press","shop","boiler"]
		"jam":return e.jammed
		"clear":return not e.jammed
		"plate":return e.armor>0
		"dispatch":return e.type in ["dray","buggy"]
		"freight":return e.type in ["sling","hauler"]
		"axles":return e.type in ["pinch","bike"]
		"roll":return e.type in ["carrier","hauler"]
		"unfold":return e.get("unfolded",false) or (e.type=="hauler" and e.jammed)
		"shield":return e.get("shielded",false) or e.get("afloat",false) or absf(e.weave)>.6
		"full":return not e.jammed and e.velocity>=e.speed
	return e.type==group

static func factor(m:Dictionary,group:String,e:Dictionary)->float:
	return m.yes if matches(e,group) else m.no

static func duration(t:Dictionary,e:Dictionary,seconds:float)->float:
	if not t.has("practice"):return seconds
	var m:Dictionary=t.practice
	seconds+=m.get("hold",0.)
	if m.has("duration"):return seconds*(2. if matches(e,m.duration) else .5)
	return seconds*.5 if m.has("short") else seconds

static func brake(t:Dictionary,standard:float)->float:
	return t.practice.get("brake",standard) if t.has("practice") else standard

static func mark(t:Dictionary,e:Dictionary)->float:
	if not t.has("practice"):return .3
	var m:Dictionary=t.practice
	if m.has("mark"):return m.get("bonus",0.)+factor(m,m.mark,e)
	return m.get("bonus",.3)

# A crossing earns one arrival shot. Use the same rounding and order
# of operations on the card, in hand and after a refit at the far slip.
static func landing_damage(s:Dictionary,arrived:bool)->int:
	var perk:Dictionary=s.get("practice",{})
	var shells:=2 if arrived and s.get("arrival_double",false) else 1
	return roundi(s.damage*shells*perk.get("on_landing" if arrived else "on_bank",1.))

# Always start with fresh, unmodified refit terms. Repeated previews and
# live upgrades must never compound a fitted reach, rate, hit or refund.
static func panel(s:Dictionary,key:String,m:Dictionary)->Dictionary:
	s.practice=m
	s.range=snappedf(s.range*m.get("range_factor",1.)+m.get("reach",0.),.0001)
	s.rate*=m.get("cycle",1.)
	s.damage=roundi(s.damage*m.get("hit",1.))
	s.base_damage=s.damage
	s.radius=s.get("radius",0.)+m.get("spread",0.)
	var low:=1.
	var high:=1.
	if m.has("victim"):
		low=minf(m.yes,m.no)
		high=maxf(m.yes,m.no)
	elif m.has("primary"):
		low=minf(m.primary,m.get("secondary",1.))
		high=maxf(m.primary,m.get("secondary",1.))
	elif m.has("direct"):
		low=minf(1.,m.direct)
		high=maxf(1.,m.direct)
	elif m.has("steady"):
		low=m.opening
		high=m.steady
	if key=="sight":
		if m.has("focus"):
			low*=minf(m.focus[0],minf(1.5*m.focus[1],2.*m.focus[2]))
			high*=maxf(m.focus[0],maxf(1.5*m.focus[1],2.*m.focus[2]))
		else:high*=2.
	if key=="watch":
		var bonus:="+%d%%"%roundi(100.*m.get("bonus",.30))
		if m.has("mark"):bonus="+%d–%d%%"%[roundi(100.*(m.no+m.get("bonus",0.))),roundi(100.*(m.yes+m.get("bonus",0.)))]
		s.summary="Mark %s   /   %.2f m"%[bonus,s.range]
	s.min_damage=roundi(s.damage*low)
	s.max_damage=roundi(s.damage*high)
	if key=="ferry_hand":
		var arrival:=landing_damage(s,true)
		var stationed:=landing_damage(s,false)
		s.min_damage=mini(arrival,stationed)
		s.max_damage=maxi(arrival,stationed)
	if key=="mortar":s.max_damage=roundi(s.max_damage*1.35)
	return s
