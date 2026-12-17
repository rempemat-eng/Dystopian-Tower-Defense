extends RefCounted
## A small exchangeable enamel tab clipped to the actual cast Union shield.
## Use the sill transform, not the gun pivot. Half the posts turn and some
## of the local crews have offset bases. Lettering stays at panel density.
const Mark=preload("res://src/union_mark.gd")
const Refits=preload("res://src/field_refits.gd")
const Frame=preload("res://src/window_frame.gd")
const Map=preload("res://src/map.gd")
const Face=preload("res://art/fonts/barlow-900.ttf")
const SILL:=&"field_plate_sill"
const OBSTRUCTION:=&"field_plate_obstruction"
const KEY:=Color("211f1b")
const STEEL:=Color("7e8076")
const GOLD:=Color("c79544")
const FACE:=Color("363a32")
const LETTER:=Color("f2e5c8")

# Group membership belongs to the sill. Selling, replacing or leaving the
# stop removes it automatically. No renderer references enter the save.
static func register(sill:Node3D,id:int):
	if sill.get_meta(SILL,-1)==id:return
	sill.set_meta(SILL,id)
	if not sill.is_in_group(SILL):sill.add_to_group(SILL)

static func displayed(game,t:Dictionary)->bool:
	if not t.has("stage") or game.tag_mode==2:return false
	return game.tag_mode==0 or game.tag_hover.get("id",-1)==t.id

static func paint(canvas,game):
	if game.tag_mode==2 or not game.towers or canvas.app.get("modal"):return
	if game.tag_mode==1 and not game.tag_hover:return
	var view:=canvas.app.get("rigs") as SubViewport
	if not view or not view.is_inside_tree():return
	var camera:=view.get_camera_3d()
	if not camera:return
	var hud:=canvas.app.get("overlay") as CanvasItem
	if not hud:
		hud=canvas.app.get("board") as CanvasItem
		if not canvas.app.get("hud_visible"):return
	if not hud or not hud.is_visible_in_tree() or hud.self_modulate.a<.05:return
	var density:=view.size.x/1280.
	var offset:=Vector2(0.,Frame.extra)
	var type_size:=roundi(lerpf(11.,16.,(Map.magnification-1.)*.5))
	var zoom:float=hud.ui_zoom()
	var clear:=Rect2(2.,50.*zoom-Frame.extra,1276.,720.+2.*Frame.extra-148.*zoom)
	# Moving foreground structures can hide the shield. Project them once
	# for this viewport and keep the tab at the top lip of the obstruction.
	var masks:Array[Rect2]=[]
	var depths:=PackedFloat32Array()
	for mesh:MeshInstance3D in view.get_tree().get_nodes_in_group(OBSTRUCTION):
		if mesh.get_viewport()!=view or not mesh.is_visible_in_tree():continue
		var box:=mesh.get_aabb()
		var mask:=Rect2(camera.unproject_position(mesh.global_position)/density-offset,Vector2.ZERO)
		for j in 8:mask=mask.expand(camera.unproject_position(mesh.to_global(box.get_endpoint(j)))/density-offset)
		masks.append(mask)
		depths.append(mesh.global_position.z)
	for sill:Node3D in view.get_tree().get_nodes_in_group(SILL):
		if not sill.is_visible_in_tree() or sill.get_viewport()!=view:continue
		var t:Dictionary=game.tower_at(sill.get_meta(SILL))
		if not displayed(game,t):continue
		var name:=Refits.tag(t.stage,t.branch)
		if not name:continue
		var shield:=Mark.shield(t.type)+Vector3.BACK*.036
		var pin:=camera.unproject_position(sill.to_global(shield))/density-offset
		var foot:=camera.unproject_position(sill.global_position)/density-offset
		var side:=1. if pin.x>=foot.x else -1.
		var wing:=camera.unproject_position(sill.to_global(shield+Vector3.RIGHT*.226))/density-offset-pin
		var depth:=camera.unproject_position(sill.to_global(shield+Vector3.DOWN*.123))/density-offset-pin
		var rim:=Vector2(absf(wing.x)+.5,absf(wing.y)+absf(depth.y)+.5)
		var size:=Vector2(maxf(11.,ceilf(Face.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,type_size).x)+6.),type_size+1)
		# Prefer the outboard edge. When a receipt or another shield owns
		# that patch of ground, use the lower lip of the same casting.
		var across:=Vector2(side*(rim.x+size.x*.5),.8)
		var under:=Vector2(0.,rim.y+size.y*.5)
		var down:=pin.y>foot.y+absf(pin.x-foot.x)*1.7
		for edge:Vector2 in [under,across] if down else [across,under]:
			var r:=Rect2(((pin+edge-size*.5)*density).round()/density,size)
			for i in masks.size():
				r=_clear_deck(r,masks[i],sill.global_position.z,depths[i],density)
			if not clear.encloses(r) or not _available(canvas.occupied,r):continue
			_tab(canvas,r,name,type_size,t.stage==6)
			canvas.occupied.append(r.grow(1.))
			break

static func _clear_deck(tab:Rect2,deck:Rect2,post_z:float,deck_z:float,density:float)->Rect2:
	if post_z<deck_z and deck.intersects(tab):
		tab.position.y=floorf((deck.position.y-1.-tab.size.y)*density)/density
	return tab

static func _available(used:Array[Rect2],r:Rect2)->bool:
	for other in used:
		if r.intersects(other):return false
	return true

static func _tab(c:CanvasItem,r:Rect2,s:String,size:int,full:bool):
	var metal:=GOLD if full else STEEL
	var at:=r.position
	c.draw_rect(r.grow(.5),KEY)
	c.draw_rect(r,metal)
	c.draw_rect(r.grow(-1.25 if full else -.9),FACE)
	# Bright rubbed lip, nick and two dark fastener heads. Never a halo.
	c.draw_rect(Rect2(at+Vector2(1,0),Vector2(r.size.x*.53,.6)),metal.lightened(.23))
	c.draw_rect(Rect2(at+Vector2(r.size.x*.73,0),Vector2(1.4,.77)),KEY)
	c.draw_rect(Rect2(at+Vector2(1.35,1.5),Vector2(1.,1.)),metal)
	c.draw_rect(Rect2(r.end-Vector2(2.35,2.5),Vector2(1.,1.)),metal)
	c.draw_string(Face,at+Vector2(0.,roundf((r.size.y+.7*size)*.5)),s,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,size,LETTER)
