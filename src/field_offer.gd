extends RefCounted
## Shared input and preview contract for the road and the eastern depots.
## A model's level is not a purchase index: several purchases share a rig.

static func step(post:Dictionary)->int:
	return post.get("stage",post.get("level",0))

static func fork(post:Dictionary)->bool:
	return post.stage==3 if post.has("stage") else post.get("level",0)==1

static func branch(post:Dictionary,alternate:bool)->int:
	if fork(post):return int(alternate)
	return maxi(post.get("branch",-1),0)

static func accepts(post:Dictionary,code:int)->bool:
	if not post.has("stage"):return true
	if not post.upgrade_cost:return false
	return code in [KEY_Q,KEY_E] if fork(post) else code==KEY_U

static func preview(g,post:Dictionary,alternate:bool)->Dictionary:
	if not post or not post.upgrade_cost:return post
	var path:=branch(post,alternate)
	if post.has("stage"):return g.field_stats(post.type,post.stage+1,path)
	return g.tower_stats(post.type,post.level+1,path)

static func receipt(g,post:Dictionary,price:int)->String:
	var part:String=g.FieldRefits.part(g,post.type,post.stage,post.branch)
	return "%s  /  %s  %s  ·  %d scrap spent"%[g.tower_spec(post.type).name,g.FieldRefits.tag(post.stage,post.branch),part,price]

static func delta(post:Dictionary,next:Dictionary)->String:
	var parts:=PackedStringArray()
	var power:int=next.damage-post.damage
	if power:parts.append("%+d hit"%power)
	for stat in ["rate","range"]:
		if absf(next[stat]-post[stat])<.0001 or post[stat]<=0:continue
		var change:float=100.*(next[stat]/post[stat]-1.)
		var figure:="%+.1f"%change if absf(change)<.5 else "%+d"%roundi(change)
		var unit:="speed" if stat=="rate" else "reach"
		parts.append("%s%% %s"%[figure,unit])
	if next.get("hands",0)>post.get("hands",0):parts.append("+%d crew"%(next.hands-post.hands))
	return "   ".join(parts)

static func fitting(g,job:String,s:Dictionary)->String:
	return g.FieldRefits.tag(s.stage,s.branch)+"  "+g.FieldRefits.part(g,job,s.stage,s.branch)

static func heading(g,s:Dictionary)->String:
	return g.tower_spec(s.type).name+"  "+fitting(g,s.type,s)

static func title(g,job:String,s:Dictionary,split:bool,left:="Q",right:="E")->String:
	var side:=""
	if split:side=("LEFT · "+left if s.branch==0 else "RIGHT · "+right)+"   "
	return side+fitting(g,job,s)
