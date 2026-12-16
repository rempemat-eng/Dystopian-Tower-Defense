extends SceneTree
const R=preload("res://test/frontier/line/roster_proof.gd")
const Stock=preload("res://src/regional/line/portrait_stock.gd")
const Finish=preload("res://src/district_finish.gd")
var checks:=0
var failed:=0
func verify(ok:bool,description:String):
	checks+=1
	if not ok:
		push_error(description)
		failed+=1

func _initialize():
	var stock:=Stock.new()
	var host:=Node3D.new()
	for group in R.FLEET+[R.WATCH]:
		for job in group:
			var tower:bool=group==R.WATCH
			for b in ([-1,0,1] if tower else [-1]):
				var rig:=stock.crew(host,job,1 if b<0 else 3,b) if tower else stock.rolling(job)
				var flat:=[]
				for p:MeshInstance3D in rig.find_children("*","MeshInstance3D",true,false):
					var mat=p.material_override
					if mat is StandardMaterial3D and not mat.transparency and mat.shading_mode!=BaseMaterial3D.SHADING_MODE_UNSHADED:
						flat.append(p.name)
				# Effects use short untextured flashes, never an opaque body.
				verify(flat.all(func(label):return label=="Flash"),job+" "+str(b)+" unpainted "+str(flat.slice(0,4)))
				rig.free()
	var samples:={}
	for climate in Finish.ATLAS:
		var van:=stock.rolling("hauler",climate)
		var dye:Vector3=van.bed.enamel.get_shader_parameter("shop_red")
		var frost:bool=van.bed.enamel.get_shader_parameter("frozen")
		verify(not samples.has(dye),climate+" distinct on the same chassis")
		samples[dye]=true
		verify(frost==(climate=="thaw"),climate+" ice cap")
		van.free()
	host.free()
	print("District finishes: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
