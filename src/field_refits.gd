extends RefCounted
## The shift ledger. The rig level controls the branch machinery, never the
## price. Training applies once after the untrained part list is complete.
const RIG := [0,1,1,1,2,2,3]
const SHARED := ["","Issue","II","III"]

static func label(stage:int,branch:int)->String:
	if stage<1 or stage>6:return ""
	if stage<=3:return SHARED[stage]
	return ("E" if branch==1 else "Q")+str(stage-3)

static func prices(issue:int,first:int,second:int)->Array[int]:
	# Keep the first contract intact. Put the premium on the final mechanism.
	# Rounding belongs here, so buying in pieces never loses a scrap.
	var start:=roundi(first*.25)
	var next:=roundi(first*.33)
	var split:=first-start-next
	var midway:=maxi(split+1,roundi(second*.44))
	return [0,issue,start,next,split,midway,second-midway+roundi(second*.29),0]

static func _between(low:Dictionary,high:Dictionary,share:float)->void:
	for key in ["range","rate"]:
		low[key]=snappedf(lerpf(low[key],high[key],share),.001)
	var hit:=roundi(lerpf(low.damage,high.damage,share))
	low.damage=hit
	low.base_damage=hit
	low.min_damage=hit
	low.max_damage=hit

static func panel(g,job:String,stage:int,side:int)->Dictionary:
	if stage<1 or stage>6 or (stage>3 and side not in [0,1]):return {}
	# No flavour of the eventual fork may leak into II or III.
	var branch:=side if stage>3 else 0
	var start:Dictionary=g._stock_stats(job,1,0)
	if not start:return {}
	var first:Dictionary=g._stock_stats(job,2,branch)
	var cost:=prices(g.tower_spec(job).cost,start.upgrade_cost,first.upgrade_cost)
	var initial_cycle:float=first.rate
	var rig:int=RIG[stage]
	var s:=start
	if stage in [2,3]:
		var other:Dictionary=g._stock_stats(job,2,1)
		for key in ["range","rate","damage"]:
			first[key]=maxf(start[key],minf(first[key],other[key]))
		_between(s,first,.33 if stage==2 else .67)
	elif stage>=4:
		var last:Dictionary=g._stock_stats(job,3,branch)
		s=last if stage==6 else first
		if stage==5:_between(s,last,.5)
	# Support crews have no opening hit. Barely an extra handspan of
	# reach is hard to feel, so improve the reset between interventions.
	if stage>1 and not s.damage:
		var cadence:float=g._stock_stats(job,1,0).rate
		s.rate=maxf(s.rate,cadence*[0.,1.,1.06,1.12,1.14,1.21,1.24][stage])
		if stage>=5 and branch==0:
			s.rate=maxf(s.rate,initial_cycle*(1.06 if stage==5 else 1.1))
	if stage in [2,3,5]:
		if job=="mortar":s.max_damage=roundi(s.damage*g.JAM_MULTIPLIER)
		if job=="sight":s.max_damage=s.damage*2
		if job=="watch":s.summary="Mark +30%%   /   %.2f m"%s.range
	# Cut sustained output at the top of the two most common lines.
	# Keep the new player's first post and introductory drills unchanged.
	if job in ["repeater","mortar"] and stage>=5:
		s.rate=snappedf(s.rate*(.982 if stage==5 else .962),.001)
	if job in ["blade","nest"]:
		s.rate=snappedf(s.rate*1.06,.001)
	var paid:=0
	for i in range(1,stage+1):paid+=cost[i]
	s.stage=stage
	s.level=rig
	s.branch=branch if stage>3 else -1
	s.stage_cost=cost[stage]
	s.paid=paid
	s.upgrade_cost=cost[stage+1]
	s.refund=paid*65/100
	return s
