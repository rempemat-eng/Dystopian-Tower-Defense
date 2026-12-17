extends RefCounted
## Counter-rotating rake bridges for the silt and sand beds. A travelling
## shoe rides the ring at each end. The toothed scrapers clear the floor.
const B=preload("res://src/fieldworks.gd")
const Steel=preload("res://src/yard_steel.gd")
const K=preload("res://src/regional/regions/site_kit.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const SAND:=Color("c6a062")
const IRON:=Color("383c38")
const EMERALD:=Color("3b6761")
const SALT:=Color("968f76")
const POWDER:=Color("ada583")
const OXIDE:=Color("8a5033")
const SUMP:=Color("262f28")
const RING:=3.54
const ARM:=3.43
const FLOAT:=.516

static func basin(b:B,water:B,p:Vector3,first:bool)->MeshInstance3D:
	var paint:=OXIDE if first else EMERALD
	var border:=Vector3(3.91,0.,4.04)
	var foot:=p-Y*.023
	water.quad(foot-border,foot+Vector3(border.x,0.,-border.z),foot+border,foot+Vector3(-border.x,0.,border.z),Color.WHITE)
	for side:float in [-1.,1.]:
		b.block(p+X*3.995*side+Y*.049,Vector3(.231,.258,8.45),.04,SALT)
		b.block(p+Z*4.13*side+Y*.049,Vector3(7.847,.265,.27),.042,SALT)
		# Tooth plates and a tar line show the height of the last wash.
		for i in 19:
			var notch:=p+Z*3.979*side+Y*.059+X*(i-9)*.403
			b.box(notch,Vector3(.382,.176,.053),IRON)
			for j in 6:
				b.block(notch+X*(j-2.5)*.061-Z*.032*side,Vector3(.027,.185,.026),.005,paint.lightened(.064*cos(i+j)))
			b.block(notch+Z*.167*side+Y*.125,Vector3(.396,.055,.266),.014,POWDER.darkened(.073+.068*sin(2*i)))
		for j in 8:
			var foot_:=p+X*3.965*side+Z*(j-3.5)*1.12
			b.block(foot_+Y*.19,Vector3(.213,.045,.206),.015,IRON)
			b.pipe(foot_+Y*.19,foot_+Y*.58,.019,B.ZINC)
		for level:float in [.389,.579]:
			var base:=p+X*3.965*side+Y*level
			b.pipe(base-Z*3.98,base+Z*3.98,.016,B.ZINC)
	var rim:=p+Y*.206
	for k in 56:
		var a:=X.rotated(Y,TAU*k/56.)
		var e:=X.rotated(Y,TAU*(k+1)/56.)
		b.beam(rim+a*RING,rim+e*RING,.134,.075,IRON)
		b.beam(rim+a*RING+Y*.045,rim+e*RING+Y*.045,.081,.024,SALT)
		if k%4==0:
			var shoe:=rim+a*RING
			b.pipe(shoe-Y*.272,shoe-Y*.027,.102,paint,9)
			b.pipe(shoe-Y*.069,shoe-Y*.027,.141,IRON,10)
	var centre:=p+Y*.12
	b.pipe(p-Y*.06,centre,.55,SUMP,22)
	b.pipe(centre,centre+Y*.256,.426,paint,22)
	for h in [.105,.322,.368]:b.pipe(p+Y*h,p+Y*(h+.04),.471,IRON,18)
	var rake:=B.new()
	var span:=ARM+.18
	for side:float in [-1.,1.]:
		var beam:=side*Z*.196
		rake.beam(beam-X*span,beam+X*span,.071,.161,paint)
		for k in 26:
			var lug:=beam+X*(k-12.5)*.264+Z*side*.04
			rake.pipe(lug,lug+Z*side*.013,.018,B.ZINC,6)
		for level:float in [.307,.482]:
			var rail:=beam+Y*level
			rake.pipe(rail-X*ARM,rail+X*ARM,.016,SAND,6)
		for k in range(-5,6):
			var leg:=beam+X*(k*.685)
			rake.pipe(leg,leg+Y*.484,.019,B.ZINC,6)
		var end:=X*RING*side
		rake.block(end-Y*.055,Vector3(.314,.122,.429),.025,IRON)
		rake.pipe(end-X*.042,end+X*.042,.09,B.RUST,12)
		for s:float in [-1.,1.]:
			var hub:=end+Z*.125*s-Y*.15
			rake.pipe(hub-X*.047,hub+X*.047,.105,IRON,12)
			rake.pipe(hub-X*.053,hub+X*.053,.047,SALT,10)
	for k in 49:
		var bar:=X*(k-24)*.144+Y*.066
		rake.beam(bar-Z*.178,bar+Z*.178,.13,.033,POWDER.darkened(.21+.073*sin(3*k)))
		if k%2 and absi(k-24)>=5 and absi(k-24)<23:
			var scraper:=X*(k-24)*.144
			rake.pipe(scraper+Y*.059,scraper-Y*.565,.025,paint,5)
	rake.pipe(-Y*.135,Y*.36,.298,IRON,18)
	rake.pipe(Y*.14,Y*.38,.326,SAND,18)
	rake.pipe(Y*.37,Y*.46,.359,IRON,16)
	rake.pipe(Y*.463,Y*.663,.182,paint,14)
	rake.pipe(Y*.654,Y*.694,.218,B.ZINC,14)
	for i in 10:
		var lug:=X.rotated(Y,TAU*i/10.)*.262
		rake.pipe(lug+Y*.46,lug+Y*.487,.021,B.ZINC,6)
	# The outlet end carries a small covered inspection gearbox.
	rake.block(X*2.85+Y*.182,Vector3(.528,.222,.314),.035,paint)
	for i in 7:
		var vane:=X*(2.67+.06*i)+Y*.307
		rake.beam(vane-Z*.142,vane+Z*.142,.029,.041,B.ZINC)
	var node:=rake.finish("Silt rake" if first else "Sand rake")
	node.position=p+Y*FLOAT
	return node
