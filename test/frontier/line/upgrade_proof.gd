extends SceneTree
## Run on a graphical display with -- /output [repeater,nest | 0:7].
## The display is just a host. Each panel is rendered directly to its
## own viewport, and every texture is printed at its native pixel size.
const Plate=preload("res://src/regional/line/training_plate.gd")
const Plan=preload("res://src/map.gd")
const Union=preload("res://src/union_mark.gd")
const Game=preload("res://src/game.gd")
const Book=preload("res://src/regional/line/book.gd")
const Portable=preload("res://src/regional/line/portable.gd")
const Names=preload("res://src/regional/line/field_cards.gd").CARDS
const Kit=preload("res://src/field_kit.gd")
const CLOSE:=Vector2i(452,358)
const PLAY:=Vector2i(284,276)
const PAGE:=Vector2i(2288,1840)
const STAGES:=[1,2,3,4,5,6,4,5,6]
const BRANCHES:=[-1,-1,-1,0,0,0,1,1,1]

class Ledger extends Node2D:
	const HEAVY=preload("res://art/fonts/barlow-900.ttf")
	const BODY=preload("res://art/fonts/barlow-500.ttf")
	const INK:=Color("142124")
	const TRAY:=Color("263639")
	const LIGHT:=Color("eedfc3")
	const TIN:=Color("aeb7ad")
	const GOLD:=Color("ebb468")
	var job:String
	var cards:=[]
	var valid:=true
	func words(x:int,y:int,w:int,s:String,h:int,c:Color,heavy:=false,right:=false):
		var face:Font=HEAVY if heavy else BODY
		while h>18 and face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x>w:h-=1
		if face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x>w:
			push_error("Upgrade label exceeds column: "+s)
			valid=false
		draw_string(face,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT,w,h,c)
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,PAGE),INK)
		var colour:=Union.tint(job)
		var office:int=Union.DEPTS[job]
		var retired:=Book.ARCHIVE_ISSUE.has(job)
		var entries:Array=Book.ARCHIVE_ISSUE.keys() if retired else Union.DEPTS.keys().filter(func(key):return key in Book.ISSUE)
		var number:=entries.find(job)+1
		draw_rect(Rect2(28,27,87,87),colour)
		Union.draw(self,job,Vector2(72,71),83.)
		words(137,54,1000,"WATERWORKS UNION     /     "+Union.TITLES[office].to_upper(),25,GOLD,true)
		words(135,117,1020,Names["t:"+job][0].to_upper(),67,LIGHT,true)
		var title:="ARCHIVED POST" if retired else "FIELD REFITS"
		words(1260,59,998,"%s     /     %02d   OF   %02d"%[title,number,entries.size()],31,LIGHT,true,true)
		var note:="Historical equipment     ·     Unavailable on the Regional Line" if retired else "Untrained crew     ·     Prices in scrap     ·     Choose Q or E after III"
		words(1080,106,1178,note,27,TIN,false,true)
		for i in cards.size():
			var c:Dictionary=cards[i]
			var x:=28+(i%3)*748
			var y:=146+(i/3)*544
			draw_rect(Rect2(x,y,736,531),TRAY)
			draw_rect(Rect2(x,y,7,55),colour)
			words(x+22,y+38,152,c.label.to_upper(),30,LIGHT,true)
			words(x+200,y+37,515,c.path,27,GOLD,false,true)
			draw_rect(Rect2(x,y+55,452,358),Color("b5ab96"))
			draw_rect(Rect2(x+452,y+55,284,358),Color("938c7c"))
			draw_texture(c.close,Vector2(x,y+55))
			draw_texture(c.play,Vector2(x+452,y+96))
			words(x+471,y+86,246,"PLAY   /   165%",20,INK,true)
			words(x+471,y+397,246,"1920 × 1080",20,INK,false,true)
			draw_rect(Rect2(x+314,y+432,1,80),Color("56605b"))
			var labels:=["HIT","RATE / S","RANGE","PRICE","TOTAL","NEXT","SELL"]
			for j in labels.size():
				var left:int=x+[13,112,208,326,427,528,629][j]
				var ink:=GOLD if j==3 else LIGHT
				words(left,y+454,90,labels[j],18,GOLD if j==3 else TIN,true)
				words(left,y+501,91,c.values[j],32,ink,true)
		words(28,1811,1340,"Close views share one scale. Play views use the Standard camera at 35°.",25,TIN)
		words(1380,1811,880,"Price buys this step. Total includes all earlier steps.",24,GOLD,false,true)

var plate:=Plate.new()
var output:String
var axis:=Basis.looking_at(-Plan.EYE,Vector3.UP)
var failures:=0
var csv:FileAccess

func _initialize():
	call_deferred("_run")

func _selection(args:PackedStringArray)->Array:
	var jobs:=Union.DEPTS.keys()
	if args.size()<2:return jobs
	var result:=[]
	for group in args.slice(1):
		if ":" in group:
			var pair:=group.split(":")
			if pair.size()!=2 or not pair[0].is_valid_int() or not pair[1].is_valid_int():return []
			if int(pair[0])<0 or int(pair[1])>jobs.size():return []
			result.append_array(jobs.slice(int(pair[0]),int(pair[1])))
		else:
			for key in group.split(","):
				if not key in jobs or key in result:return []
				result.append(key)
	return result

func _envelope(body:Node3D)->AABB:
	var box:=AABB()
	var first:=true
	for part:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if part.name in ["Contact","Shadow","Underside"]:
			part.hide()
			continue
		if not part.mesh or not part.is_visible_in_tree():continue
		var local:=part.mesh.get_aabb()
		var orient:=Transform3D(axis.inverse(),Vector3.ZERO)*part.global_transform
		for j in 8:
			var p:=orient*local.get_endpoint(j)
			box=AABB(p,Vector3.ZERO) if first else box.expand(p)
			first=false
	return box

func _photo(meta:String,seen:Dictionary)->Texture2D:
	plate.render_target_update_mode=SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var img:=plate.get_texture().get_image()
	var used:=img.get_used_rect()
	if img.get_size()!=plate.size or used.size.x<12 or not Rect2i(Vector2i.ONE,plate.size-Vector2i.ONE*2).encloses(used):
		push_error("Empty or cropped upgrade photo %s  %s / %s"%[meta,used,plate.size])
		failures+=1
	var fingerprint:=hash(img.get_data())
	if seen.has(fingerprint):
		push_error("Duplicate upgrades: %s and %s"%[meta,seen[fingerprint]])
		failures+=1
	seen[fingerprint]=meta
	return ImageTexture.create_from_image(img)

func _row(g,job:String,t:Dictionary)->Dictionary:
	var stage:int=t.stage
	var branch:int=t.branch
	var label:String=g.stage_label(stage,branch)
	var path:=""
	if branch<0:path="Shared upgrade" if stage>1 else "Starting kit"
	else:
		var page:Dictionary=g.tower_paths(job)[branch]
		path=page.cap_name if stage==6 else page.name
	var hit:=String.num(t.damage,2) if t.damage else "—"
	if job=="nest":hit="%d × %s"%[t.hands,hit]
	var values:=[hit,String.num(t.rate,2),String.num(t.range,2)+" m",str(t.stage_cost),str(t.paid),str(t.upgrade_cost) if t.upgrade_cost else "—",str(t.refund)]
	csv.store_csv_line([job,label,path,str(t.damage),str(t.get("hands",1)),String.num(t.rate,4),String.num(t.range,4),str(t.stage_cost),str(t.paid),str(t.upgrade_cost),str(t.refund)])
	return {"label":label,"path":path,"values":values}

func _sheet(job:String)->bool:
	var g:=Game.new()
	var kit:=["repeater","comb","mortar","winch"]
	if job not in kit:kit.append(job)
	if not Portable.apply(g,kit):return false
	g.line_contract=0
	var page:=Ledger.new()
	page.job=job
	var bodies:=[]
	var before:=failures
	for i in 9:
		var mount:=Node3D.new()
		plate.add_child(mount)
		var t:Dictionary=g.field_stats(job,STAGES[i],BRANCHES[i])
		var post:=plate.stock.crew(mount,job,t.level,t.branch,true)
		Kit.fit(post,job,t.stage,t.branch)
		bodies.append(mount)
		page.cards.append(_row(g,job,t))
		mount.hide()
	for play in [true,false]:
		plate.size=PLAY if play else CLOSE
		var field:=AABB()
		for i in 9:
			var mount:Node3D=bodies[i]
			mount.show()
			mount.scale=Vector3(1,1,Plan.depth(Plan.PLAY_ZOOM) if play else 1.)
			if plate.stock.catalogue.catalog.has(job+"0"):
				mount.scale*=Plan.tower_scale(Plan.PLAY_ZOOM) if play else 1.
			var bounds:=_envelope(mount)
			field=bounds if i==0 else field.merge(bounds)
			mount.hide()
		# Keep the footing in the same place in all nine photos. Use the
		# combined hull for close views so tall refits don't appear smaller.
		plate.camera.basis=axis
		plate.camera.position=axis*(field.get_center()+Vector3.BACK*14.)
		plate.camera.size=plate.size.x/(Plan.pixels(Plan.PLAY_ZOOM).x*1.5) if play else maxf(field.size.x,field.size.y*float(CLOSE.x)/CLOSE.y)*1.06
		var key:="play" if play else "close"
		var seen:={}
		for i in 9:
			var mount:Node3D=bodies[i]
			mount.show()
			page.cards[i][key]=await _photo(job+" "+page.cards[i].label+" "+key,seen)
			mount.hide()
	for mount in bodies:mount.free()
	var paper:=SubViewport.new()
	paper.size=PAGE
	paper.disable_3d=true
	paper.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(paper)
	paper.add_child(page)
	await RenderingServer.frame_post_draw
	var result:=paper.get_texture().get_image()
	var folder:=output.path_join("archive") if job in Book.ARCHIVE_ISSUE else output
	var ok:=page.valid and failures==before and result.get_size()==PAGE and DirAccess.make_dir_recursive_absolute(folder)==OK and result.save_png(folder.path_join(job+".png"))==OK
	paper.free()
	csv.flush()
	return ok

func _run():
	var args:=OS.get_cmdline_user_args()
	var jobs:=_selection(args)
	if not args.size() or jobs.is_empty() or DisplayServer.get_name()=="headless":
		printerr("Use a display and pass -- /absolute/output [repeater,nest | 0:7]")
		quit(2)
		return
	output=args[0]
	if not output.is_absolute_path() or DirAccess.make_dir_recursive_absolute(output)!=OK:
		quit(2)
		return
	var suffix:String="" if args.size()<2 else "-"+jobs[0]
	csv=FileAccess.open(output.path_join("prices"+suffix+".csv"),FileAccess.WRITE)
	if not csv:quit(2);return
	csv.store_csv_line(["crew","stage","path","hit","hands","rate","range","price","total","next","sell"])
	root.unfocusable=true
	root.size=Vector2i(320,180)
	root.add_child(plate)
	var submitted:=0
	for job in jobs:
		if await _sheet(job):
			print("Upgrade sheet ",job," / 18 renders")
			submitted+=1
		else:push_error("Upgrade sheet failed: "+job)
	csv.close()
	print("Upgrade sheets: %d/%d, %d native views"%[submitted,jobs.size(),submitted*18])
	quit(int(submitted!=jobs.size()))
