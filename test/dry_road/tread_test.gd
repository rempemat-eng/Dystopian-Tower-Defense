extends SceneTree
## Exercise the packed bodies against the turning envelope of the driven
## tyres. The shaft and spindle intentionally enter the centre of a hub.
const Car=preload("res://src/line_vehicle.gd")
const Stock=preload("res://src/trial_fleet.gd")
const Event={"x":0.,"z":0.,"angle":0.,"id":1,"hp":24,"max_hp":48,"distance":.933,"hook":-1,"tow":-1}
var failed:=0
var checks:=0

func check(ok:bool,msg:String):
	checks+=1
	if ok:return
	failed+=1
	if failed<14:push_error(msg)

static func inspect(van:Car,trial:Stock.Drive=null)->Dictionary:
	var trike:=van.key=="bike"
	var points:PackedVector3Array=van.bed.paint.mesh.surface_get_arrays(0)[0]
	var frame:=PackedVector3Array()
	var chain:=0
	var loose:=0
	for v in points:
		if trike:
			if v.x>.326 and v.y>.678 and v.y<1.458:frame.append(v)
		elif v.x>.485 and v.y>1.09 and v.y<2.1 and absf(v.z)>.9:
			frame.append(v)
			if v.x>3.30 and v.x<3.96 and v.z>1.386 and v.z<1.444 and v.y>1.858 and v.y<2.08:
				if v.y<1.931:loose+=1
				elif v.y>1.986 and v.y<2.075:chain+=1
	# Check every surveyed metal point against the full crown and the
	# taper at the tread edges. Test acceleration, braking and both tilts.
	var tightest:=INF
	var worst:=Vector3.ZERO
	var poses:=0
	var wheels:=0
	for j in van.parts("wheel"):
		var hub:Vector3=j.pivot
		if hub.x<0 or (not trike and absf(hub.z)<1.1):continue
		wheels+=1
		var r:float=j.radius
		var w:=.43 if trike else .427
		for a:float in [-1.,0.,1.]:
			for b:float in [-1.,0.,1.]:
				for impact:float in [.0,1.]:
					var ride:=Vector3(.254*a,0.,.04*b) if trike else Vector3(.044*a,.003,.032*b)
					# The impulse acts with the curve on the loaded side.
					ride+=Vector3(a,-.115,b*.51)*impact*(.148 if trike else .077)
					var body:=van.bed.paint
					if trial:
						# Dry Road uses a separate suspension with the same cab and tyres.
						trial.steer=.238*a
						trial.travel=1.
						trial.dip=.037*b if b>=0. else .017*b
						trial.struck=-INF
						trial.advance(null,Event,.52,.0,1,.52 if impact else -INF,false)
						body=trial.beds[0].paint
					else:
						van.drive(Event,.52,.0,1,impact,ride,.12*a,1.)
					poses+=1
					var all_points:PackedVector3Array=body.transform*frame
					for at in all_points:
						var v:=at-hub
						var side:=absf(v.z)/w
						if side>.486:continue
						var radius:=r*(1.-maxf(0.,side-.4)*.84)
						var gap:=Vector2(v.x,v.y).length()-radius
						if gap<tightest:
							tightest=gap
							worst=at
	return {"gap":tightest,"point":worst,"loose":loose,"chain":chain,"samples":poses,"wheels":wheels}

func _initialize():call_deferred("run")

func run():
	quit(1)
	for key in ["bike","scrapper"]:
		var car:=Car.new(key)
		var report:=inspect(car)
		print(key," outer tyres ",report)
		check(report.wheels==(2 if key=="bike" else 4),"Driven tread count")
		check(report.gap>.001 and report.gap<.35,"Outer tread clearance "+key)
		if key=="scrapper":
			check(report.chain>20,"The spare chain reaches the stern rail")
			check(not report.loose,"Chain through bed")
		var test_rig:=Node3D.new()
		root.add_child(test_rig)
		var trial:=Stock.make(car.job)
		test_rig.add_child(trial)
		var dry:=inspect(car,trial)
		print(trial.job," trial tyres ",dry)
		check(dry.gap>.001 and dry.gap<.35,"Dry Road tread clearance "+trial.job)
		test_rig.free()
		car.free()
	print(checks," rolling checks, ",failed," failed")
	quit(int(failed>0))
