extends RefCounted
## Optional refit on a single new line vehicle. No writes to campaign meshes
## or the shared cache. Existing motion, hook socket and material stay intact.
const Car=preload("res://src/line_vehicle.gd")
const PACK="res://test/frontier/regions/stock.res"
const CODES={"runner":"bike","bowser":"hauler","picker":"scrapper"}
const LETTERS={"runner":"b","bowser":"h","picker":"s"}
static var _book:Resource

static func fit(van:Car,region:String)->bool:
	if not CODES.has(van.job) or region not in ["coast","snow"]:return false
	if not _book:_book=load(PACK)
	if not _book:return false
	var model:Dictionary=_book.get_meta(region)[van.job]
	var part:Dictionary=model.parts[0]
	var bed:=van.bed
	if part.joints.size()!=bed.joints.size():return false
	var dims:Vector3=model.bounds.size
	if not is_equal_approx(model.length,Car.LENGTHS[van.key]):return false
	if not is_equal_approx(model.length/dims.x,van.unit):return false
	for i in part.joints.size():
		var joint:=bed.joints[i]
		var item:Dictionary=part.joints[i]
		if joint.kind!=item.kind or joint.axis!=item.axis:return false
		if joint.radius!=item.radius or joint.steer!=item.steer:return false
		if joint.kind!="look" and joint.pivot!=item.at:return false
	for i in part.joints.size():
		bed.joints[i].mesh=part.joints[i].mesh
		bed.joints[i].pivot=part.joints[i].at
	bed.paint.mesh=part.skin
	bed.profile=part.profile
	bed.limits=part.bounds
	van.center=bed.limits.get_center()
	van.center.y=bed.limits.position.y
	van.axle=van.center+Vector3.UP*dims.y*.21
	bed.transform.origin=-(bed.transform.basis*van.center)
	return true

const Berth=preload("res://test/frontier/regions/berths.gd")
# One fitting per installed frame. A sale or refit releases the fitting
# along with its parent. Movement of the strip shed includes its heater.
static func furnish(stage,game,tier:int):
	var climate:String=stage.climate
	if climate not in ["coast","snow"]:return
	var stations:=Berth.PLATES if climate=="coast" else Berth.RETURNS
	for post in game.towers:
		if not stations.has(post.type):continue
		var rig:Node3D
		match post.type:
			"scale":rig=stage.scenery.hardware.get(-post.id)
			"condenser":rig=stage.scenery.cases.get(-post.id)
			_:rig=stage.instances.get(-post.id)
		if not rig:continue
		var kit:MeshInstance3D=rig.get_meta("anchorage",null) if rig.has_meta("anchorage") else null
		if not kit:
			kit=MeshInstance3D.new()
			kit.name="PileHeads" if climate=="coast" else "SteamReturn"
			kit.mesh=Berth.hardware(climate,post.type,tier)
			var rack:=rig
			if post.type=="comb":rack=rig.head.get_parent()
			rack.add_child(kit)
			rig.set_meta("anchorage",kit)
			if post.type in ["scale","condenser"]:
				var mat:=StandardMaterial3D.new()
				mat.vertex_color_use_as_albedo=true
				kit.material_override=mat
				stage.finish.surface(kit)
		if post.type not in ["scale","condenser"]:
			kit.material_override=rig.plinth.material_override
		if kit.get_meta("detail",-1)!=tier:
			kit.mesh=Berth.hardware(climate,post.type,tier)
			kit.set_meta("detail",tier)
