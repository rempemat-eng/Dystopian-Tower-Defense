extends "res://test/frontier/site.gd"
## The old bleach yard. Dusty greens and ochre ironwork sit against a field
## of bleached fibres. Undersides of the low sheds stay dark even at noon.
const Stock=preload("res://test/frontier/mill/stock.gd")
const Rules=preload("res://test/frontier/mill/shutters.gd")
const B=Stock.B
const Steel=Stock.YARD
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const RUST=Color("87503a")
const LIME=Color("c7b799")
const SLATE=Color("47473f")
const LINEN=Color("d9c9a9")
const TAR=Color("312e2b")
const OX=Color("774333")
const COOL=Color("486b5c")
const ASH=Color("8e8878")
var fittings:={}
var panels:=[]
var blades:=[]
var coat:=preload("res://src/traffic_paint.gd").new()
var gauge:MeshInstance3D
var last:=0.

func light(sun,camera):
	sun.position=Vector3(-10.5,12.2,7.)
	sun.light_color=Color("ffe2bf")
	sun.light_energy=1.16
	camera.environment.ambient_light_color=Color("c5cdc8")
	camera.environment.ambient_light_energy=.41

func _floor(b:B,map):
	var broad:=FastNoiseLite.new()
	broad.seed=1967
	broad.frequency=.132
	var dice:=RandomNumberGenerator.new()
	dice.seed=871
	for x in range(-34,34):
		for z in range(-23,23):
			var p:=Vector3(x,-.036,z)
			b.quad(p,p+X,p+X+Z,p+Z,ASH)
			for j in range(-6,0):
				var pos:Vector3=b.verts[j]
				var n:=broad.get_noise_2d(pos.x,pos.z)
				var pale:=clampf(.54+n*.44+pos.x*.006+broad.get_noise_2d(pos.x*6,pos.z*6)*.18,.02,1.)
				b.colors[j]=Color("745b4a").lerp(Color("b5a689"),pale)
	for i in 1500:
		var p:=Vector3(dice.randf_range(-29,29),-.031,dice.randf_range(-14,14))
		var dir:=(X*dice.randf_range(.048,.71)).rotated(Y,dice.randf_range(-.52,.52))
		var col:=Color("978469") if i%4 else LIME
		b.quad(p,p+dir,p+dir*.86+Z*.036,p+Z*.023,col)
		if i%4==0 and map.distance_to_road(Vector2(p.x,p.z))>1.75:
			b.block(p,Vector3(.114,.111,.088),.026,SLATE if i%3 else LIME,dice.randf())
	for i in 12:
		var x:=-29.+i*5.2
		var z:=-13.-dice.randf()
		var end:=Vector3(x,0,z)
		for n in 3:
			var hip:=end-X*dice.randf_range(.3,2.24)+Z*dice.randf_range(-.5,.63)
			b.block(hip,Vector3(dice.randf_range(2.2,5.8),dice.randf_range(.7,2.06),1.8),.43,Color("867365").darkened(dice.randf_range(0.,.25)),dice.randf_range(-.13,.11))
	for i in 4:
		var p:=Vector3(16.8+i*4.2,-.016,9.08+i*.227)
		b.quad(p,p+X*4.08,p+X*3.77+Z*5.51,p-X*.31+Z*5.34,Color("53716b").lightened(.022*i))
		for k in 21:
			var q:=p+Z*dice.randf_range(.041,4.51)+X*dice.randf_range(.35,3.28)
			b.line(q+Y*.002,q+Y*.002+X*dice.randf_range(.31,.77),.031,Color("71847a"))
		b.beam(p,p+X*4.12,.14,.18,LINEN)
		b.beam(p,p-X*.31+Z*5.3,.18,.19,ASH)
	for p in [Vector3(-9.,-.021,11.2),Vector3(6.41,-.021,-11.33)]:
		for sign_:float in [-1.,1.]:
			var a:Vector3=p+Z*.275*sign_
			_FDWear.new(true).tracks(b,[Vector2(a.x-6.,a.z),Vector2(a.x,a.z+.7),Vector2(a.x+4.2,a.z+.6)],-.019,LIME,Color("816850"),int(p.x*32.))

func _pad(b:B,start:Vector3,w:float,h:float,columns:int,rows:int,seed_:int):
	# Pour bays stop at the road shoulder. Cold joints and patch colour
	# show where the bleach yard grew out into the basin.
	var dx:=X*(w/columns)
	var dz:=Z*(h/rows)
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_
	for i in columns:
		for j in rows:
			var a:=start+dx*i+dz*j-Y*.022
			var tint:=Color("8e8170").darkened(rng.randf_range(.02,.18))
			b.quad(a,a+dx,a+dx+dz,a+dz,tint.darkened(.18))
			var x:=dx-X*.029
			var z:=dz-Z*.022
			b.quad(a+Y*.002,a+x+Y*.002,a+x+z+Y*.002,a+z+Y*.002,tint)
			for n in 4:
				var q:=a+dx*rng.randf_range(.04,.72)+dz*rng.randf_range(.05,.72)+Y*.004
				b.triangle(q,q+dx*.11,q+dz*.039,tint.lightened(.113))
			if rng.randf()<.29:
				var u:=a+dx*rng.randf_range(.11,.59)+Y*.006
				for k in 6:
					var v:=u+dz*rng.randf_range(.032,.112)+dx*rng.randf_range(-.047,.089)
					b.line(u,v,.011,TAR)
					u=v

func _receiving(b:B):
	# Through loadout lane above the pipe culvert. The gate opens into
	# the plant, leaving room behind the tap for the Board's haulers.
	var p:=Vector3(24.69,0,.92)
	for sign_:float in [-1.,1.]:
		var foot:=p+Z*sign_*1.542
		b.block(foot+Y*.093,Vector3(.66,.254,.48),.048,ASH)
		b.beam(foot,foot+Y*2.12,.176,.162,COOL)
		b.beam(foot+Y*1.46,foot+Y*2.08-Z*sign_*.45,.067,.091,DULL)
		for k in 4:
			var bar:=foot+Y*(.32+k*.249)
			b.beam(bar,bar+Y*.121,.187,.173,LINEN)
		var beyond:=foot+X*4.36
		b.fence(foot,beyond,4)
		b.beam(beyond,beyond+Y*2.095,.162,.133,DULL)
		b.beam(foot+Y*2.08,beyond+Y*2.08,.169,.152,COOL)
	b.beam(p-Z*1.7+Y*2.09,p+Z*1.7+Y*2.09,.171,.175,COOL)
	b.roof(p+X*2.2+Y*2.36-Z*1.73,Z*3.52-Y*.193,4.71,[RUST,OX,TAR,COOL,SLATE])
	var at:=p+X*1.458+Z*1.793+Y*2.254
	b.block(at,Vector3(2.35,.52,.095),.024,COOL)
	Steel._stamp(b,at+Z*.057,X*.989,Y*.133,"WATER 06")
	# Cast-iron neck between weighbridge and cistern.
	b.pipe(p+Z*1.76,p+Z*1.76+Y*1.73,.097,SLATE)
	b.pipe(p+Z*1.76+Y*1.718,p+Y*1.718,.093,SLATE)
	b.pipe(p+Y*1.73,p+Y*1.58,.117,OX)
	b.supply(p+Z*1.76+Y*.63,Vector3(23.17,.63,5.66),.103,0.,COOL)

func _vessel(b:B,p:Vector3,r:float,h:float,paint:Color):
	b.pipe(p-Y*.04,p+Y*.135,r*1.06,SLATE,24)
	b.pipe(p+Y*.12,p+Y*h,r,paint,28)
	for f:float in [.14,.53,.94]:
		b.pipe(p+Y*h*f,p+Y*(h*f+.096),r+.023,OX,26)
	b.pipe(p+Y*h,p+Y*(h+.41),r+.028,paint.lightened(.12),29,r*.26)
	b.pipe(p+Y*(h+.39),p+Y*(h+.48),r*.28,TAR,18)
	for i in 10:
		var d:=(r*X).rotated(Y,i*TAU/10)
		b.beam(p+d,p+d+Y*h,.041,.058,paint.darkened(.22))
	for sign_:float in [-1.,1.]:
		b.pipe(p+Z*(r+.05)+X*.175*sign_,p+Z*(r+.05)+X*.175*sign_+Y*(h+.2),.025,SLATE)
	for j in range(1,int(h/.196)+1):
		var rung:=p+Y*.196*j+Z*(r+.05)
		b.pipe(rung-.18*X,rung+.18*X,.021,ASH)

func _sawtooth(b:B,p:Vector3,r:Vector2,number:String):
	var w:=r.x
	var z:=r.y
	b.block(p+Y*.11,Vector3(w*2.,.38,z*2.),.09,ASH)
	b.block(p+Y*1.22,Vector3(w*1.95,2.08,z*1.95),.09,OX)
	var stock:=[Color("716c60"),Color("726457"),Color("716c60"),Color("834f39"),Color("727575"),Color("62695f")]
	for j in 3:
		var ridge:=p+Y*3.11+Z*(z*(1.-j*2./3.))
		var sill:=ridge-Y*.844
		b.quad(sill-X*w,ridge-X*w,ridge+X*w,sill+X*w,Color("414846"))
		b.roof(ridge,Vector3(0,-.87,-z*.676),2.*w+.14,stock)
		for i in 14:
			var side:=X*(w*(i*2./13.-1.))
			b.beam(sill+side,ridge+side,.059,.049,ASH)
		for side:float in [-1.,1.]:
			var tip:=X*w*side
			b.triangle(ridge+tip,sill+tip,sill+tip-Z*z*.68,ASH)
	var gate:=p+Z*z
	for i in 11:
		var at:=gate+X*w*(i/5.-1.)
		b.beam(at,at+Y*2.32,.102,.116,DULL)
	b.block(gate+Y*.987,Vector3(2.28,1.99,.23),.031,COOL)
	for i in 14:b.line(gate+Y*(.099+.132*i)-X*1.086+Z*.131,gate+Y*(.099+.132*i)+X*1.086+Z*.131,.043,DULL)
	b.block(gate+Y*2.076,Vector3(2.77,.481,.26),.013,TAR)
	Steel._stamp(b,gate+Y*2.076+Z*.138,X*1.06,Y*.152,number)
	b.beam(gate-X*1.59+Y*.31,gate+X*1.59+Y*.31,.626,.077,RUST)
	b.pipe(p-X*w*.75-Y*.01,p-X*w*.75+Y*4.8,.364,OX,17,.267)
	b.pipe(p-X*w*.75+Y*4.54,p-X*w*.75+Y*4.804,.315,TAR,17)

const DULL=Color("524e40")
func _rolls(b:B,p:Vector3,stack:=0):
	b.block(p,Vector3(2.73,.241,1.53),.04,TAR)
	for i in 4:
		var a:=p-X*.875+X*i*.572+Y*.416
		b.pipe(a-Z*.576,a+Z*.576,.281,LINEN.darkened(.044*(i%3)),18)
		b.pipe(a+Z*.56,a+Z*.59,.106,OX,10)
		for sign_:float in [-1.,1.]:
			b.pipe(a+Z*.34*sign_,a+Z*.34*sign_+Z*.05,.288,SLATE,14)
	for j in [-1,1]:
		b.beam(p+X*j*1.156-Z*.746,p+X*j*1.156+Z*.746,.131,.25,OX)
	for j in stack:
		var roll:=p-X*.591+X*j*.574+Y*.904
		b.pipe(roll-Z*.53,roll+Z*.621,.281,LINEN.darkened(.09*(j%2)),18)
		b.pipe(roll+Z*.613,roll+Z*.638,.098,SLATE,10)
		for sign_:float in [-1.,1.]:
			b.pipe(roll+Z*.39*sign_,roll+Z*.39*sign_+Z*.04,.286,COOL,14)

func _drying(b:B,w:Vector3,index:int):
	var length:=w.y-w.x
	var line:=Vector3(w.x,0,w.z+(1.55 if index==2 else -1.55))
	var bays:=ceili(length/2.85)
	var step:=length/bays
	var trim:=OX if index==2 else COOL
	var wall:=B.new()
	for i in bays+1:
		var foot:=line+X*i*step
		b.block(foot+Y*.127,Vector3(.232,.35,.247),.032,SLATE)
		b.beam(foot,foot+Y*1.05,.112,.117,DULL)
		b.beam(foot+Y*.73,foot+Y*1.008+X*.29,.066,.053,RUST)
		if i==bays:continue
		var pivot:=X*i*step
		for k in 11:
			var q:=pivot+X*(.12+k*(step-.23)/11.)
			var h:=.591+sin(i*5.44+k)*.037
			wall.block(q-Y*h*.5,Vector3(step/11.,h,.043),.01,LINEN.darkened(.068+absf(.086*sin(k*.4+i*.18))))
		wall.beam(pivot-Y*.59,pivot-Y*.59+X*step,.049,.081,trim)
	var lintel:=line+Y*1.061
	b.beam(lintel,lintel+X*length,.162,.16,trim)
	for j in [-1,1]:b.pipe(lintel+Z*.094*j,lintel+Z*.094*j+X*length,.033,ASH)
	var post:=lintel+Y*.02+Z*.166-X*.27
	b.block(post,Vector3(1.39,.436,.04),.018,TAR)
	Steel._stamp(b,post+Z*.028,X*.587,Y*.119,["SORT","TURN","COURT"][index])
	var shutter:=Stock.paint(wall,"Dry",self,lintel-Y*.098)
	panels.append(shutter)
	# The semaphore is a physical companion to the timber head rail.
	# Level means shut, raised means a clear shot from this row.
	b.beam(lintel+X*.974,lintel+X*.974+Y*.529,.066,.072,DULL)
	var blade:=B.new()
	blade.block(-X*.334,Vector3(.757,.161,.058),.041,LINEN)
	for j in 2:
		var q:=-X*(.207+.249*j)
		blade.block(q,Vector3(.114,.166,.071),.014,trim)
	blade.pipe(-Z*.106,Z*.088,.087,SLATE,10)
	blades.append(Stock.paint(blade,"Semaphore",self,lintel+X*.974+Y*.516+Z*.061))

func _yard_details(b:B,map):
	# A second patch of pouring bays under the east stacks and tyre
	# marks leading off the west gate give both paper stores access.
	_pad(b,Vector3(6.33,0.,-7.3),4.16,2.81,3,2,77)
	_pad(b,Vector3(-21.43,0.,9.51),6.52,1.83,4,2,184)
	for lane in [[Vector2(-17.64,-2.52),Vector2(-18.61,.12),Vector2(-18.34,7.45),Vector2(-18.09,9.77)],
			[Vector2(16.85,-1.83),Vector2(19.11,-3.03),Vector2(22.87,-3.82),Vector2(23.45,-5.56)]]:
		for side in [-.38,.38]:
			var points:=[]
			for point in lane:points.append(point+Vector2(side,-side*.23))
			_FDWear.new(true).tracks(b,points,-.012,LIME,Color("67584d"),106+int(side*40))
	for i in map.SPILL_SITES:
		# Slotted flushing drains are flush with the asphalt. The
		# twin enamel tabs say where a Spillway order lasts longer.
		var p:Vector2=map.road[i]
		var axis:Vector2=map.road[i-1].direction_to(map.road[i+1])
		var along:=Vector3(axis.x,0,axis.y)
		var n:=along.cross(Y)
		var at:=Vector3(p.x,.044,p.y)
		b.line(at-n*.82,at+n*.82,.422,TAR)
		for j in 13:
			var grate:=at+n*(j*.127-.756)+Y*.004
			b.line(grate-along*.19,grate+along*.19,.072,ASH.darkened(.22 if j%4 else .31))
		for side:float in [-1.,1.]:
			var edge:=at+n*.896*side
			b.line(edge-along*.29,edge+along*.29,.143,Color("639b8e"))
			for s:float in [-1.,1.]:
				var lip:=at+along*.221*s
				b.line(lip+n*.177*side,lip+n*.773*side,.047,LINEN)
	# The receiving spout is behind the approach line. Bed the last
	# six metres of the collection lane in load-bearing iron slats.
	for i in 21:
		var slat:=Vector3(24.46+i*.231,.028,.925)
		b.beam(slat-Z*1.217,slat+Z*1.217,.224,.058,SLATE if i%4 else DULL)
		for side:float in [-1.,1.]:
			var shoulder:=slat+Z*.956*side+Y*.031
			b.line(shoulder-X*.105,shoulder+X*.105,.077,LIME)
	# A walkway and low hand rail break up the settling cells.
	for i in 7:
		var foot:=Vector3(16.78+1.459*i,-.013,9.073+.079*i)
		b.block(foot+Y*.061,Vector3(.249,.164,.247),.038,ASH)
		b.pipe(foot,foot+Y*.504,.037,COOL)
		if i<6:
			for h:float in [.244,.499]:
				b.pipe(foot+Y*h,foot+Y*h+Vector3(1.459,0,.079),.027,COOL if h<.3 else RUST)
	# A low loading apron gives stack trucks access across the flat
	# return without a pole or structure encroaching on the running lane.
	for at in [Vector3(8.47,.007,-4.36),Vector3(-18.25,.007,9.61),Vector3(-11.98,.007,4.55)]:
		for j in 6:
			var a:Vector3=at+X*(j*.412-1.12)
			b.line(a,a+X*.164+Z*.191,.099,Color("b6a584"))

func build_site(map):
	var b:=B.new()
	_floor(b,map)
	_pad(b,Vector3(-25.4,0.,-7.31),7.9,2.41,6,2,61)
	_pad(b,Vector3(-26.6,0.,-2.),8.02,13.74,6,7,92)
	_pad(b,Vector3(-13.56,0.,3.79),15.87,3.43,8,2,42)
	_pad(b,Vector3(19.21,0.,-10.26),10.33,20.81,6,13,891)
	_pad(b,Vector3(-14.05,0.,-7.48),19.92,2.79,14,2,361)
	_receiving(b)
	_yard_details(b,map)
	for row in map.SCENERY:
		var p:=Vector3(row[1].x,0,row[1].y)
		match row[0]:
			"pulp","mill":_sawtooth(b,p,row[2],"B 12" if row[0]=="mill" else "RAG 06")
			"press","stacks":_rolls(b,p,3 if p.x<-5. else (1 if p.x<0. else 0))
			"water":
				_vessel(b,p,1.64,2.77,COOL)
				b.supply(p+Y*.68,p+Y*.68-X*3.09,.113,0.,COOL)
				b.pipe(p+Y*.68-X*3.09,p-X*3.09,.128,COOL)
				var board:=p-Z*1.12-X*2.31
				b.block(board+Y*1.05,Vector3(.715,2.15,.243),.057,SLATE)
				Steel._stamp(b,board+Y*1.86+Z*.129,X*.298,Y*.077,"WATER")
				var dial:=B.new()
				dial.block(Y*.749,Vector3(.324,1.47,.052),.01,Stock.MAIN.lightened(.4))
				gauge=Stock.paint(dial,"Level",self,board+Y*.146+Z*.149)
			"service":b.bay(p,[RUST,OX,ASH,SLATE,RUST] if p.x< -12. else [COOL,SLATE,DULL,RUST])
			"paper":
				_rolls(b,p-X*1.42,2)
				_rolls(b,p+X*1.45)
	for i in 3:_drying(b,Rules.WINDOWS[i],i)
	_vessel(b,Vector3(-23.39,0,9.12),1.42,2.356,RUST)
	_vessel(b,Vector3(13.86,0,10.27),1.12,1.84,ASH)
	b.fence(Vector3(19.,0.,-11.44),Vector3(28.,0.,-11.67),5)
	b.supply(Vector3(-23.39,.55,9.12),Vector3(-23.389,.55,5.73),.106,0.,ASH)
	b.supply(Vector3(13.86,.71,10.27),Vector3(17.4,.71,10.27),.123,0.,COOL)
	b.pipe(Vector3(17.4,.71,10.27),Vector3(17.4,-.03,10.27),.124,COOL)
	fixed_surface.add_child(b.finish("BleachCourt"))

func _update_body(key:int,style:String,level:int,branch:int)->Node3D:
	var body:Node3D=fittings.get(key)
	if body and (body.get_meta("level")!=level or body.get_meta("style")!=style or body.get_meta("branch")!=branch):
		body.free()
		body=null
	if not body:
		body=Stock.station(level,branch) if style=="bell" else Stock.convoy(style,key)
		body.set_meta("level",level)
		body.set_meta("style",style)
		body.set_meta("branch",branch)
		fittings[key]=body
		add_child(body)
		coat.surface(body)
	body.set_meta("seen",true)
	return body

func sync_local(g,time:float):
	var delta:=maxf(0.,time-last)
	last=time
	gauge.scale.y=maxf(.001,float(g.water)/g.starting_water())
	for i in panels.size():
		var raised:bool=g.rules.open==int(i==2)
		# Retract into a top roller to leave the island clear at Play.
		var dest:float=.081 if raised else 1.
		blades[i].rotation.z=lerpf(-.926,0.,dest)
		panels[i].scale.y=move_toward(panels[i].scale.y,dest,5.2*delta) if time>0. else dest
	for body in fittings.values():body.set_meta("seen",false)
	for t in g.towers:
		if t.type!="bell":continue
		var rig:=_update_body(-t.id,t.type,t.level,t.branch)
		rig.position=Vector3(t.x,.02,t.z)
		var hit:float=t.get("sounded",0.)
		rig.get_node("Bell").rotation.z=.75*sin((.43-hit)*14.)*minf(1.,hit*4.)
	for e in g.enemies:
		if e.type not in ["dray","service","press"]:continue
		var rig:=_update_body(e.id,e.type,0,0)
		rig.rotation.y=-e.angle
		rig.position=Vector3(e.x,.004*sin(e.distance*5.31),e.z)
		for item in rig.get_children():
			if item.has_meta("wheel"):item.rotation.z=-e.distance/item.get_meta("wheel")
		match e.type:
			"service":
				var left:float=e.get("service_left",0.)
				for key in ["FeedHose","SpareHose"]:rig.get_node(key).rotation.z=left*4.
				rig.get_node("Work").rotation.z=-1.07 if left>0. else .11
			"press":
				for i in 4:
					var pad:=rig.get_node("Felt%d"%i)
					pad.position.y=move_toward(pad.position.y,1.238-i*.18 if i<e.armor else 1.391,delta*4.3)
					pad.visible=pad.position.y<1.368
				for key in ["Front","Rear"]:rig.get_node(key).rotation.z=e.distance*.97
			"dray":
				rig.get_node("Canvas").rotation.z=-.09 if g.rules.closed(e) else -.71
				rig.get_node("Wrap").visible=e.get("wrapped",false)
	for key in fittings.keys():
		if not fittings[key].get_meta("seen"):
			fittings[key].queue_free()
			fittings.erase(key)
