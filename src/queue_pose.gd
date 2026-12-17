extends RefCounted
## The driver edges out to see around the next load. This is presentation
## travel within a lane. Never change the station, collision gap, shoulder
## state, attack range, timing or spill test to make a cab more visible.
const LIGHT={"bike":.213,"buggy":.164,"pinch":.173,"sled":.163}
const RATE=.91

static func step(g):
	for e:Dictionary in g.enemies:
		if not LIGHT.has(e.type):continue
		var tangent:=Vector2.from_angle(e.angle)
		var cross:=tangent.orthogonal()
		var previous:float=e.get("sightline",0.)
		var amount:=0.
		var weave:float=e.get("weave",0.)
		if absf(weave)<.57 and not e.get("afloat",false):
			# Ease around a bend without flipping sides at its apex.
			# Positive Z faces the camera. On a north/south straight,
			# keep the kerb chosen on entry.
			var preferred:float=signf(previous) if previous else (1. if e.id%2 else -1.)
			if absf(cross.y)>.38:preferred=signf(cross.y)
			for other:Dictionary in g.enemies:
				if other.id==e.id or g.airborne(other) or other.get("burrowed",false):continue
				var separation:float=other.distance-e.distance
				if absf(separation)>3.65 or not g._shares_road(e,other):continue
				var delta:=Vector2(other.x-e.x,other.z-e.z)
				if delta.length_squared()>13.32 or absf(other.height-e.height)>.55:continue
				var side:=delta.dot(cross)
				var along:=delta.dot(tangent)
				var half:float=(g._span(e)+g._span(other))*.5
				if absf(along)<half+.15 and absf(side)>.43:
					# Leave the shoulder rider or returning tender its lane.
					if preferred*side>0.:preferred=-preferred
				if separation>0. and along>.2 and absf(side)<.89:
					var pressure:=1.-smoothstep(.36,1.24,separation-half)
					if LIGHT.has(other.type):pressure*=.68 if e.id%2 else .18
					amount=maxf(amount,pressure)
			amount*=LIGHT[e.type]*preferred
			if weave!=0.:
				# Hand over to the real shoulder manoeuvre.
				amount*=1.-smoothstep(.03,.48,absf(weave))
		var result:=move_toward(previous,amount,g.TICK*RATE)
		if absf(weave)>.01:
			var room:=maxf(0.,float(LIGHT[e.type])-absf(weave))
			result=clampf(result,-room,room)
		if result or previous:e.sightline=result
