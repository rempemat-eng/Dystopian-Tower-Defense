extends SceneTree
## Check actual joints with the production dispatch clocks. Each test holds,
## moves or reverses a mechanism without reading a campaign profile.
const Sites=preload("res://test/survey/plant.gd")
const Paint=preload("res://src/traffic_paint.gd")
var checks:=0
var failures:=0

func expect(ok:bool,note:String):
	checks+=1
	if not ok:
		failures+=1
		push_error(note)

func _initialize():call_deferred("run")

func run():
	var rigs:Sites.Rigs
	for n in 8:
		var g:Sites.Game=Sites.Game.new(n) if n<4 else Sites.EAST[n-4].make(1)
		rigs=Sites.mount(root,rigs,g,n>=4)
		Sites.visit(rigs,g,.0,n>=4)
		var s=rigs.scenery
		var name:String=g.map.id
		expect(rigs.receiving.site==name and rigs.receiving.visible==(n<4),name+" wrong depot instrument")
		expect(Paint.FILL.has(name) and Paint.DEPOSITS.has(name),name+" missing regional finish")
		expect(rigs.finish.site.get_shader_parameter("sediment")==Paint.DEPOSITS[name],name+" inherited the previous surface")
		match name:
			"deadwater":
				rigs.sync(g,1.23)
				var here:=rigs.rotor.transform
				rigs.sync(g,2.26)
				expect(not here.is_equal_approx(rigs.rotor.transform),"Turbine stalled")
				rigs.sync(g,1.23)
				expect(here.is_equal_approx(rigs.rotor.transform),"Wind must rewind with the dispatch")
			"limekiln":
				# The topmost carrier hands off to the falling load.
				s.advance(.0)
				expect(s.discharge.visible and s.discharge.position.is_equal_approx(s.belt_top+Vector3.UP*.18),"Discharge must start at belt height")
				s.advance(.36)
				expect(s.discharge.visible and s.discharge.position.y<s.belt_top.y,"No drop into the kiln")
				s.advance(.62)
				expect(not s.discharge.visible,"Remove spent stone inside the kiln")
			"salt":
				var crane=s.crane
				for i in 40:
					s.advance(i*.31)
					var end:Vector3=crane.JOINT+crane.TIP.rotated(Vector3.UP,crane.arm.rotation.y)
					expect(absf(end.distance_to(crane.magnet.position)-2.139)<.0001,"Parked cable stretched")
			"coast":
				var rotor:Node3D=s.works.impellers.front()
				s.advance(.61)
				var at:=rotor.transform
				s.advance(2.)
				expect(not at.is_equal_approx(rotor.transform),"Intake frozen")
				s.advance(.61)
				expect(at.is_equal_approx(rotor.transform),"Impeller phase drifted")
			"canal":
				g.rules.tow={"age":.86,"cart":false,"at":Vector2.ZERO}
				s.sync_local(g,.86)
				var end:Basis=s.head.basis
				g.rules.tow={}
				s.sync_local(g,.88)
				expect(end.is_equal_approx(s.head.basis),"Capstan jumped after release")
			"mill":
				g.rules.transfer()
				for i in 18:
					s.sync_local(g,(i+1)/60.)
					for j in 3:
						expect(absf(s.bars[j].position.y-s.REEL-s.panels[j].scale.y*s.DROP)<.0001,"Hem disconnected")
			"thaw":
				var hot:int=g.rules.hot
				s.sync_local(g,.43)
				var high:float=s.speeds[hot]
				var at:Basis=s.fans[hot].basis
				s.sync_local(g,.43)
				expect(at.is_equal_approx(s.fans[hot].basis),"Fan moved on pause")
				g.rules.hot=1-hot
				s.sync_local(g,.55)
				expect(s.speeds[hot]>0. and s.speeds[hot]<high,"Fan did not coast")
			"dock":
				for j in 21:
					g.rules.fraction=j/20.
					s.sync_local(g,j*.08)
					expect(absf(s.lift.position.y-s.Freight.RISE*(1.-j/20.))<.0001,"Cradle left the load")
	rigs.free()
	print("Machinery: %d checks, %d failed"%[checks,failures])
	quit(mini(1,failures))
