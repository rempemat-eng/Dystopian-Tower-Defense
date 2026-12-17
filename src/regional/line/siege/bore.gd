extends "res://src/regional/return/fleet/bore.gd"
## The same pneumatic head and carriage as the shop drawing. Shot stations
## are captured at discharge, so a later turn never bends a spent shaft.
var swarf
func _init(refit:int=-1,stage:=0):
	super(refit,stage)
	Person.badge(self,"bore",preload("res://src/field_refits.gd").RIG[rank])
	# One additive material for the 13 sparks (26 on the double head).
	# Preserve each fleck's release time, trajectory and visibility.
	var pieces:=[]
	for row in rails:pieces.append_array(row.sparks)
	swarf=preload("res://src/regional/line/repeated_castings.gd").Run.new(self,pieces)
	swarf.copies.visible_instance_count=0
	act({},0.,0.)

func act(post:Dictionary,_dt:float,time:float):
	Person.training(self,post)
	var phase:float=post.get("since_shot",10.)
	var kick:float=(1.-smoothstep(.033,.41,phase))*smoothstep(0.,.048,phase)
	var pull:float=smoothstep(.44,.85,phase)*(1.-smoothstep(.85,1.2,phase))
	seat.rotation.y=-post.get("angle",0.)
	slide.rotation.z=post.get("elevation",0.)
	slide.position=-slide.transform.basis.x*kick*.154
	hand.pose(.53*kick,pull,sin(time*2.7))
	var forward:=seat.basis*slide.basis.x
	var shafts:Array=post.get("shafts",[])
	for k in rails.size():
		var rail:Dictionary=rails[k]
		var foot:=BASE+seat.basis.z*float(rail.z)
		var hits:Array=shafts[k] if k<shafts.size() else []
		var end:float=hits.back() if hits else 0.
		rail.vent.visible=phase<.25 and end>0.
		rail.vent.position=foot+forward*(length+.16*phase)
		rail.vent.scale=Vector3.ONE*(.43+phase*4.)*(1.-smoothstep(.105,.25,phase)*.99)
		rail.vent.basis=Basis(Quaternion(X,forward)).scaled(rail.vent.scale)
		rail.shot.visible=length+phase*47.<end
		rail.shot.position=foot+forward*(length+phase*47.)
		rail.shot.basis=Basis(Quaternion(X,forward))
		for i in rail.sparks.size():
			var flake:MeshInstance3D=rail.sparks[i]
			flake.visible=phase<.45 and not hits.is_empty()
			if not flake.visible:continue
			var along:float=hits[i%hits.size()]
			var age:float=phase-(along-length)/47.
			flake.visible=age>0. and age<.24
			if not flake.visible:continue
			var v:=Vector3((i%4-1)*.81,.69+i*.129,sin(i*5.4)*1.16)
			flake.position=foot+forward*along+v*age-Y*(age*age*5.)
			flake.basis=Basis(Quaternion(X,(v-Y*age*10.).normalized()))
	if is_inside_tree():swarf.sync(global_transform.affine_inverse())
