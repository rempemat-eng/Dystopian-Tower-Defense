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
