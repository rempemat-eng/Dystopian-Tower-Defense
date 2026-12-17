extends SceneTree
const Register=preload("res://src/regional/gallery/register.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Rack=preload("res://src/regional/line/siege/bore.gd")
const Stats=preload("res://src/field_refits.gd")
var checks:=0
var issues:=0
func check(ok:bool,what:String):
	checks+=1
	if not ok:
		issues+=1
		printerr(what)

func _initialize():call_deferred("inspect")

func inspect():
	var g:=Register.make()
	check(Portable.apply(g,["repeater","mortar","watch","bore"]),"commission")
	g.line_contract=13
	g._place(Vector2(-10.,-6.5),"bore")
	var t:Dictionary=g.towers.back()
	var ids:={}
	for side in 2:
		for stage in range(1,7):
			if side>0 and stage<4:continue
			var s:=g.field_stats("bore",stage,side)
			t.merge(s,true)
			var name:=Stats.part(g,"bore",stage,side)
			check(not name in ids,"duplicate "+name)
			ids[name]=true
			check(s.lines==(2 if stage>=4 and side==1 else 1),"lines "+name)
			var rig:=Rack.new(side if stage>=4 else -1,stage)
			root.add_child(rig)
			g.enemies.clear()
			for i in 7:
				var unit:=g._make_enemy(g.convoy.r,400)
				unit.x=-10.+1.23+.69*i
				unit.z=-6.5+.08*(-1. if i%2==0 else 1.)
				unit.angle=0.
			var hidden:=g._make_enemy(g.convoy.r,400)
			hidden.x=-8.9
			hidden.z=-6.5
			hidden.burrowed=true
			var forbidden:=g._make_enemy(g.convoy.r,400)
			forbidden.type="kite"
			forbidden.x=-8.92
			forbidden.z=-6.5
			t.cooldown=0.
			t.since_shot=10.
			g.Siege.step(g,t)
			check(t.since_shot==0.,"missed opening "+name)
			check(hidden.hp==400 and forbidden.hp==400,"invalid target "+name)
			var matched:=0
			for e in g.enemies:
				if e.hp<400:
					matched+=1
					check(e.hp==400-s.damage,"multiple shafts on one cab "+name)
			check(matched==s.pierce*s.lines,"%s matched %d of %d"%( [name, matched,s.pierce*s.lines]))
			var shown:=0
			for i in 30:
				t.since_shot=i/60.
				rig.act(t,1./60.,i/60.)
				var pieces:=0
				for rail in rig.rails:
					for spark in rail.sparks:
						if spark.visible:pieces+=1
					check(rail.vent.transform.is_finite() and rail.shot.transform.is_finite(),"NaN "+name)
					if rail.shot.visible:
						var axis:Vector3=rig.seat.basis*rig.slide.basis.x
						var off:=Vector3(rail.shot.position)-rig.BASE-rig.seat.basis.z*float(rail.z)
						check(off.cross(axis).length()<.0001,"missed muzzle "+name)
				check(rig.swarf.copies.visible_instance_count==pieces,"contact particles "+name)
				shown=maxi(shown,pieces)
			check(shown>=13*s.lines and rig.swarf.copies.visible_instance_count==0,"full burst and decay "+name)
			print("%s %d hit %.3f/s %.2f m %d × %d, sell %d" % [name,s.damage,s.rate,s.range,s.lines,s.pierce,s.refund])
			rig.free()
	print("Bore gun: ",checks," checks, ",issues," failures")
	quit(1 if issues else 0)
