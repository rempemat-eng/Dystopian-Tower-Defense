extends RefCounted
## A local vehicle uses the same running plane and impact finish as the
## main fleet even when its fittings are supplied by a district workshop.
const Rig=preload("res://src/rigs.gd")
const Fleet=preload("res://src/trial_fleet.gd")
const CONTACT:={"pinch":Vector2(.73,.42),"carrier":Vector2(1.14,.48),
	"raft":Vector2(.88,.44),"bladder":Vector2(.81,.44),"sled":Vector2(.62,.33)}
static var surface:Mesh
static var paint:Material

static func seat(body:Node3D,e:Dictionary,now:float,seat_y:=Fleet.SEAT)->float:
	if not body.has_meta("hp"):
		var patch:MeshInstance3D
		if not surface:
			patch=Rig._shadow_mesh()
			surface=patch.mesh
			paint=patch.material_override
		else:
			patch=MeshInstance3D.new()
			patch.mesh=surface
			patch.material_override=paint
			patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		patch.name="Underside"
		var pad:Vector2=CONTACT[e.type]
		patch.scale=Vector3(pad.x,1.,pad.y)
		patch.position.y=.069-seat_y
		body.add_child(patch)
		body.set_meta("hp",e.hp)
	# The bridge survey computes axle rise and tangent at each wheelbase.
	# A fixed Y offset loses tyre contact at both transitions onto the span.
	body.position=Vector3(e.x,seat_y+e.get("height",0.)+e.get("axle_rise",0.),e.z)
	body.rotation=Vector3(0.,-e.angle,e.get("incline",0.))
	var loss:int=body.get_meta("hp")-e.hp
	if loss>0:
		body.set_meta("hit",now)
		body.set_meta("force",.29+.71*smoothstep(0.,51.,loss))
	if loss:body.set_meta("hp",e.hp)
	return (1.-smoothstep(.011,.121,now-body.get_meta("hit",-INF)))*body.get_meta("force",0.)
