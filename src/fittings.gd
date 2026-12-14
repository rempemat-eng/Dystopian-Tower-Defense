extends RefCounted
## Branch accessories are batched once in the rotating head's local coordinates.
## The same mounts fit the tier 2 and 3 bodies. Local +X points downrange.
const Props = preload("res://src/props.gd")
const IRON := Color("302e36")
const STEEL := Color("85817a")
const RED := Color("c2321a")
const ORANGE := Color("ff7121")
const GOLD := Color("ffcc48")
const MINT := Color("51f5cc")
const WHITE := Color("eaffeb")
const PETROL := Color("14636e")

static func fit(model: Node3D, type: String, branch: int, level: int) -> void:
	if level < 2 or branch < 0:
		return
	var head := model.find_child("Head", true, false) as Node3D
	if not head:
		return
	var p := Props.new()
	match type:
		"repeater": _repeater(p, branch)
		"arc": _arc(p, branch)
		"mortar": _mortar(p, branch)
		"winch": _winch(p, branch)
		"flare": _flare(p, branch)
		_: return
	for i in p.colors.size():
		p.colors[i] = p.colors[i].srgb_to_linear()
	var parts := p.mesh()
	parts.name = "Fittings"
	head.add_child(parts)

# Tapered round or square sections in arbitrary orientations.
static func _loop(center: Vector3, axis: Vector3, radius: float, count: int) -> PackedVector3Array:
	var u := Vector3.BACK if absf(axis.z) < .9 else Vector3.UP
	var a := axis.cross(u).normalized() * radius
	var b := a.cross(axis)
	var points := PackedVector3Array()
	for i in count:
		var angle := (i + .5) * TAU / count
		points.append(center + a * cos(angle) + b * sin(angle))
	return points

static func _shaft(p: Props, a: Vector3, b: Vector3, r: float, paint: Color, tip := -1.0, sides := 8) -> void:
	var axis := a.direction_to(b)
	var bottom := _loop(a, axis, r, sides)
	var top := _loop(b, axis, r if tip < 0.0 else tip, sides)
	p.band(bottom, top, paint)
	p.cap(top, paint)
	bottom.reverse()
	p.cap(bottom, paint)

static func _brace(p: Props, a: Vector3, b: Vector3, width: float, paint: Color) -> void:
	_shaft(p, a, b, width * .7071, paint, -1, 4)

static func _rim(p: Props, center: Vector3, axis: Vector3, radius: float, thickness: float, paint: Color) -> void:
	var points := _loop(center, axis, radius, 12)
	for i in points.size():
		_brace(p, points[i-1], points[i], thickness, paint)

static func _repeater(p: Props, branch: int) -> void:
	if branch == 0:
		# Redline's paired heat sinks and racing stripe.
		for side in [-1.0, 1.0]:
			var z: float = .69 * side
			p.box(Vector3(-.08,.42,z), Vector3(.88,.5,.34), RED)
			p.box(Vector3(-.08,.64,z), Vector3(.8,.09,.35), ORANGE)
			for i in 4:
				p.box(Vector3(-.36 + i*.185,.705,z), Vector3(.083,.09,.30), IRON)
			p.box(Vector3(.01,.742,.16*side), Vector3(.82,.055,.118), ORANGE)
	else:
		# Sky dish's shallow tracking dish and receiver arm.
		var hub := Vector3(-.28,.99,0)
		var aim := Vector3(.51,.86,0).normalized()
		_brace(p, Vector3(-.34,.61,0), hub, .18, PETROL)
		_shaft(p, hub, hub + aim*.15, .21, MINT, .51, 12)
		_shaft(p, hub + aim*.15, hub + aim*.177, .5, WHITE, .46, 12)
		_shaft(p, hub + aim*.176, hub + aim*.19, .37, PETROL, .37, 12)
		_shaft(p, hub + aim*.18, hub + aim*.42, .055, WHITE)
		_shaft(p, hub + aim*.395, hub + aim*.51, .127, MINT)

static func _arc(p: Props, branch: int) -> void:
	if branch == 0:
		# Twin posts gets two offset copper relay terminals.
		for side in [-1.0, 1.0]:
			var offset := Vector3(.6*side,0,.25*side)
			_brace(p, Vector3(0,.16,0), offset + Vector3.UP*.51, .18, RED)
			var base := offset + Vector3.UP*.42
			_shaft(p, base, base + Vector3.UP*.46, .117, IRON)
			for i in 2:
				var start := base + Vector3.UP*(i*.174)
				_shaft(p, start, start + Vector3.UP*.102, .205, ORANGE)
			_shaft(p, base + Vector3.UP*.39, base + Vector3.UP*.59, .231, RED, .26)
			_shaft(p, base + Vector3.UP*.59, base + Vector3.UP*.72, .26, GOLD, .105)
	else:
		# Cold start's crown of ice, leaving the central coil exposed.
		for i in 6:
			var angle := TAU * i / 6
			var h := .84 if i%2 else 1.13
			var offset := Vector3(cos(angle), 0, sin(angle))
			var base := offset*.38 + Vector3.UP*.16
			var edge := offset*.683 + Vector3.UP*(h-.28)
			_shaft(p, base, edge, .116, MINT, .18, 5)
			_shaft(p, edge, offset*.80 + Vector3.UP*h, .18, WHITE, .012, 5)

static func _mortar(p: Props, branch: int) -> void:
	var aim := Vector3(.505,.863,0).normalized()
	var lip := Vector3(-.15,.31,0) + aim*.96
	if branch == 0:
		# Bell mouth's flared blast baffle sits outside the glowing mouth.
		_rim(p, lip - aim*.17, aim, .648, .19, RED)
		_rim(p, lip, aim, .748, .148, ORANGE)
		for i in 4:
			var dir := Vector3.BACK.rotated(aim, i*PI*.5)
			_brace(p, lip + dir*.51, lip + dir*.82, .125, IRON)
	else:
		# Peep sight's raised, open reticle on a rear sight rail.
		var center := Vector3(-.479,1.28,0)
		_brace(p, Vector3(-.49,.265,0), center, .175, PETROL)
		_rim(p, center, aim, .362, .112, WHITE)
		for i in 4:
			var dir := Vector3.BACK.rotated(aim, i*PI*.5)
			_brace(p, center + dir*.09, center + dir*.45, .084, MINT)
		for side in [-1.0, 1.0]:
			_brace(p, Vector3(-.38,.35,.56*side), lip + Vector3(0,-.17,.58*side), .14, WHITE)

static func _winch(p: Props, branch: int) -> void:
	if branch == 0:
		# Parts bin's rear hopper with loose scrap and enamel safety stripes.
		p.box(Vector3(-.764,.382,0), Vector3(.574,.467,1.15), RED)
		p.box(Vector3(-.764,.61,0), Vector3(.61,.088,1.19), ORANGE)
		p.box(Vector3(-.764,.653,0), Vector3(.47,.047,1.01), IRON)
		for i in 3:
			p.box(Vector3(-.774,.736,-.34+.327*i), Vector3(.313,.211,.202),
				STEEL if i != 1 else GOLD, .65*i-.4)
			p.box(Vector3(-1.052,.429,-.387+i*.38), Vector3(.046,.31,.155), GOLD)
	else:
		# Vice grip's two long pincers flank the hanging magnet.
		for side in [-1.0, 1.0]:
			var knuckle := Vector3(.852,.594,.527*side)
			_brace(p, Vector3(.949,1.27,0), knuckle, .161, MINT)
			_brace(p, knuckle, Vector3(1.064,.152,.29*side), .183, WHITE)
			_shaft(p, knuckle - Vector3.RIGHT*.11, knuckle + Vector3.RIGHT*.11, .16, PETROL)
			_brace(p, Vector3(1.061,.153,.29*side), Vector3(1.04,.17,.126*side), .128, MINT)

static func _flare(p: Props, branch: int) -> void:
	var axis := Vector3(.548,.836,0).normalized()
	var center := Vector3(-.056,.55,0) + axis*.289
	if branch == 0:
		# Red-orange collector petals frame Petal array's golden reflector.
		for i in 8:
			var dir := Vector3.BACK.rotated(axis, TAU*i/8)
			var root := center + dir*.58 - axis*.12
			var outer := center + dir*.84 + axis*.069
			_shaft(p, root, outer, .13, RED, .164, 5)
			_shaft(p, outer, outer + dir*.103 + axis*.11, .164, ORANGE, .082, 5)
	else:
		# First light's folding photovoltaic wings, white rims and mint bus bars.
		for side in [-1.0, 1.0]:
			var z: float = .75*side
			p.box(Vector3(-.214,.558,z), Vector3(.818,.132,.481), WHITE)
			p.box(Vector3(-.214,.635,z), Vector3(.746,.056,.42), PETROL)
			for i in 3:
				p.box(Vector3(-.434+i*.222,.68,z), Vector3(.062,.05,.388), MINT)
			p.box(Vector3(-.214,.693,z), Vector3(.754,.034,.056), MINT)
