extends Node3D
## Repeat visitors carry the same rig and animations as Rag mill. Red
## sandstone cakes the axles. The canvas keeps its darker indigo folds.
const Shop=preload("res://src/regional/mill/stock.gd")
const Patch=preload("res://src/regional/mill/patch.gd")
const Field=preload("res://src/regional/return/fleet/field_light.gd")
const Trim=preload("res://src/haul_trim.gd")
var cabs:={}
var previous:=0.

func update(g,clock:float):
	var dt:=maxf(0.,clock-previous)
	previous=clock
	var on_road:={}
	for e in g.enemies:
		if e.type not in ["dray","service","press"]:continue
		var body:Node3D=cabs.get(e.id)
		if body and body.name.get_slice("_",0)!=e.type:
			body.free()
			body=null
		if not body:
			body=Shop.convoy(e.type,e.id)
			body.name="%s_%d"%[e.type,e.id]
			add_child(body)
			Field.finish(body,15,e.type)
			cabs[e.id]=body
		on_road[e.id]=true
		Trim.ride(body,e,clock,g.map.id)
		body.rotation.y=-e.angle
		body.position=Vector3(e.x,e.height+.003*sin(e.distance*5.31),e.z)
		for part in body.get_children():
			if part.has_meta("wheel"):part.rotation.z=-e.distance/part.get_meta("wheel")
		match e.type:
			"service":
				Patch.drift(body,g,e,clock)
			"press":
				for i in 4:
					var pad:Node3D=body.get_node("Felt%d"%i)
					var closed:=1.238-i*.18
					pad.position.y=move_toward(pad.position.y,closed if i<e.armor else 1.391,dt*4.3)
					pad.visible=pad.position.y<1.368
				for key in ["Front","Rear"]:body.get_node(key).rotation.z=e.distance*.97
			"dray":
				var hidden:bool=e.get("concealed",false)
				var flap:Node3D=body.get_node("Canvas")
				flap.rotation.z=move_toward(flap.rotation.z,-.09 if hidden else -.71,dt*3.4)
				body.get_node("Wrap").visible=hidden
	for id in cabs.keys():
		if not on_road.has(id):
			cabs[id].free()
			cabs.erase(id)
