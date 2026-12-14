extends Node3D
## Broken amber kerbs and a wash use the same segments as the dive rule.
const Map = preload("res://src/map.gd")
const Batch = preload("res://src/props.gd")

# A shared normal at each joint makes the outer rim continuous around bends.
static func edge(i:int) -> Vector3:
	var a := Map.road[maxi(0,i-1)]
	var b := Map.road[mini(i+1,Map.road.size()-1)]
	return Vector3(b.x-a.x,0,b.y-a.y).normalized().cross(Vector3.UP)

func _ready():
	var b := Batch.new()
	for zone in Map.SOFT_ZONES:
		for i in range(zone.x,zone.y):
			var p := Map.road[i]
			var q := Map.road[i+1]
			var start := Vector3(p.x,.063,p.y)
			var end := Vector3(q.x,.063,q.y)
			var along := start.direction_to(end)
			var n := edge(i)
			var m := edge(i+1)
			var tint := Color("9e6943") if i%7 else Color("a7714d")
			b.quad(start-n*.9,end-m*.9,end+m*.9,start+n*.9,tint.srgb_to_linear())
			for side in [-1,1]:
				var kerb:Vector3 = start+n*.97*side
				var paint := Color("ffbd32") if (i-zone.x)%4 < 2 else Color("40272e")
				b.quad(start+n*.9*side,end+m*.9*side,end+m*1.06*side,start+n*1.06*side,paint.srgb_to_linear())
				# Compressed tracks, offset tread and wind-blown chips.
				var track:Vector3 = start+n*(.46+.05*cos(i*.46))*side+Vector3.UP*.004
				var finish:Vector3 = end+m*(.46+.05*cos((i+1)*.46))*side+Vector3.UP*.004
				b.line(track,finish,.18,Color("855438").srgb_to_linear())
				if i%5:
					var mid := track.lerp(finish,.46)+Vector3.UP*.004
					b.line(mid-n*.092,mid+n*.092+along*.045,.039,Color("6c4436").srgb_to_linear())
				var chip:Vector3 = start+n*(.15+.56*absf(sin(i*43.+side)))*side+Vector3.UP*.009
				b.line(chip,chip+along*.065,.03,Color("c79259").srgb_to_linear())
				if i in [zone.x,zone.y-1]:
					for step in 2:
						var tip:Vector3 = kerb-n*side*.19+along*(step*.2)+Vector3.UP*.009
						for signum in [-1,1]:
							b.line(tip,tip+n*side*.37+along*signum*.18,.088,Color("ffe188").srgb_to_linear())
	add_child(b.mesh())
