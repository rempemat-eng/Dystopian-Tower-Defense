extends Node3D
## Broken amber kerbs and a sandy wash use the same segments as the dive rule.
const Map = preload("res://src/map.gd")
const Batch = preload("res://src/props.gd")

func _ready():
	var b := Batch.new()
	for zone in Map.SOFT_ZONES:
		for i in range(zone.x,zone.y):
			var p := Map.road[i]
			var q := Map.road[i+1]
			var center := Vector3(p.x,.063,p.y)
			var delta := Vector3(q.x-p.x,0,q.y-p.y)
			var along := delta.normalized()
			var edge := along.cross(Vector3.UP)
			var tint := Color("9c6749") if i%5 else Color("946246")
			b.line(center,center+delta,1.80,tint.srgb_to_linear())
			for side in [-1,1]:
				var kerb:Vector3 = center+edge*.97*side
				var paint := Color("ffbd32") if (i-zone.x)%4 < 2 else Color("40272e")
				b.line(kerb,kerb+delta,.17,paint.srgb_to_linear())
				if i%3:
					var mark:Vector3 = center+edge*(.45+.10*cos(i*.75))*side+Vector3.UP*.004
					b.line(mark,mark+delta*.83,.055,Color("724439").srgb_to_linear())
				if i in [zone.x,zone.y-1]:
					for step in 2:
						var tip:Vector3 = center+edge*side*.78+along*(step*.2)+Vector3.UP*.009
						for signum in [-1,1]:
							b.line(tip,tip+edge*side*.37+along*signum*.18,.088,Color("ffe188").srgb_to_linear())
	add_child(b.mesh())
