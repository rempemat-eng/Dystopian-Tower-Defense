extends RefCounted
## A small exchangeable enamel tab clipped to the actual cast Union shield.
## Use the sill transform, not the gun pivot. Half the posts turn and some
## of the local crews have offset bases. Lettering stays at panel density.
const Mark=preload("res://src/union_mark.gd")
const Refits=preload("res://src/field_refits.gd")
const Frame=preload("res://src/window_frame.gd")
const TYPE_SIZE:=11
const TAB:=Vector2(16.,12.)
const Face=preload("res://art/fonts/barlow-900.ttf")
const SILL:=&"field_plate_sill"
const OBSTRUCTION:=&"field_plate_obstruction"
const LIP:=&"shield_lip"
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
		# Tall corner guides do not hide the centre of the far rail.
		# Carry the measured deck edge with the moving mesh.
		if mesh.has_meta(LIP):
			var edge:=camera.unproject_position(mesh.to_global(mesh.get_meta(LIP)))/density-offset
			var end:=mask.end.y
			mask.position.y=edge.y
			mask.size.y=end-edge.y
		masks.append(mask)
		depths.append(mesh.global_position.z)
	for sill:Node3D in view.get_tree().get_nodes_in_group(SILL):
		if not sill.is_visible_in_tree() or sill.get_viewport()!=view:continue
		var t:Dictionary=game.tower_at(sill.get_meta(SILL))
		if not displayed(game,t):continue
		var name:=Refits.tag(t.stage,t.branch)
		if not name:continue
		# Read the actual right seam. One screen-space face for every
		# stage, independent of kit, heading, magnification and tilt.
		var seam:=camera.unproject_position(sill.to_global(Mark.SHIELD_FACE+Vector3.RIGHT*.226))/density-offset
		var r:=tab_at(seam,density)
		var lip:=3. if Mark.Legible.marked else 0.
		var width:=12.
		if Mark.Legible.marked:
			# The mark has a fixed-width tab, but the cast shield grows in
			# world space. Cover the old glyph right to its far seam.
			var left:=camera.unproject_position(sill.to_global(Mark.SHIELD_FACE-Vector3.RIGHT*.226))/density-offset
			width=maxf(width,r.position.x-left.x)
		var pair:=Rect2(r.position-Vector2(width,lip),r.size+Vector2(width,lip))
		for i in masks.size():
			pair=_clear_deck(pair,masks[i],sill.global_position.z,depths[i],density)
		var lifted:=pair.position.y!=r.position.y-lip
		if lifted or Mark.Legible.marked:
			if not clear.encloses(pair) or not _available(canvas.occupied,pair):continue
			# The bridge hides the original casting as it rises. Carry
			# the whole mark to the lip. No detached numbers on the lift.
			r.position.y=pair.position.y+lip
			var plate:=Rect2(pair.position+Vector2(0.,lip),Vector2(width,12.))
			canvas.draw_rect(plate.grow(.5),KEY)
			canvas.draw_rect(plate,Mark.sign_ink(t.type) if Mark.Legible.marked else Mark.sign_ink(t.type).darkened(.17))
			Mark.draw(canvas,t.type,plate.get_center(),11.)
			if Mark.Legible.marked:
				for k in mini(3,t.get("training",0)):
					canvas.draw_rect(Rect2(plate.get_center().x-5.5+4.*k,plate.end.y-1.4,3.,1.3),Mark.Legible.stencil(Mark.DEPTS[t.type]))
		elif not clear.encloses(r) or not _available(canvas.occupied,r):continue
		_tab(canvas,r,name,TYPE_SIZE,t.stage==6,t.type)
		canvas.occupied.append((pair if lifted or Mark.Legible.marked else r).grow(1.))

static func tab_at(seam:Vector2,density:float)->Rect2:
	return Rect2(((seam+Vector2(.5,-TAB.y*.5))*density).round()/density,TAB)

static func _clear_deck(tab:Rect2,deck:Rect2,post_z:float,deck_z:float,density:float)->Rect2:
	if post_z<deck_z and deck.intersects(tab):
		tab.position.y=floorf((deck.position.y-1.-tab.size.y)*density)/density
	return tab

static func _available(used:Array[Rect2],r:Rect2)->bool:
	for other in used:
		if r.intersects(other):return false
	return true

static func _tab(c:CanvasItem,r:Rect2,s:String,size:int,full:bool,job:=""):
	var safe:=Mark.Legible.marked and job in Mark.DEPTS
	var metal:=GOLD if full else Mark.sign_ink(job) if safe else STEEL
	var at:=r.position
	c.draw_rect(r.grow(.5),KEY)
	c.draw_rect(r,metal)
	c.draw_rect(r.grow(-1.25 if full else -.9),FACE)
	# Bright rubbed lip, nick and two dark fastener heads. Never a halo.
	c.draw_rect(Rect2(at+Vector2(1,0),Vector2(r.size.x*.53,.6)),metal.lightened(.23))
	c.draw_rect(Rect2(at+Vector2(r.size.x*.73,0),Vector2(1.4,.77)),KEY)
	c.draw_rect(Rect2(at+Vector2(1.35,1.5),Vector2(1.,1.)),metal)
	c.draw_rect(Rect2(r.end-Vector2(2.35,2.5),Vector2(1.,1.)),metal)
	if safe:
		# One to four punched marks on a separate lip retain meaning in grey.
		var dept:int=Mark.DEPTS[job]
		c.draw_rect(Rect2(at.x,at.y-3.,r.size.x,3.),KEY)
		Mark.Legible.ticks(c,dept,at+Vector2(1.,-3.),3.7,LETTER)
	c.draw_string(Face,at+Vector2(0.,roundf((r.size.y+.7*size)*.5)),s,HORIZONTAL_ALIGNMENT_CENTER,r.size.x,size,LETTER)
