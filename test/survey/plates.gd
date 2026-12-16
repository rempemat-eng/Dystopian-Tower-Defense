extends SceneTree
## Layout only. Every photograph is drawn 1:1 from the inspection and orbit tools.
## -- /baseline /current /views /out
const R=preload("res://test/frontier/line/roster_proof.gd")
const U=preload("res://src/union_mark.gd")
const BLACK=Color("162629")
const GOLD=Color("ecb469")
const PAPER=Color("fff3db")
const FACE=preload("res://art/fonts/barlow-900.ttf")
const BODY=preload("res://art/fonts/barlow-500.ttf")
class Sheet extends Node2D:
	var ink:=[]
	func _draw():
		for op in ink:
			match op.size():
				2:draw_rect(op[0],op[1])
				3:draw_texture(op[0],op[1],op[2])
				_:draw_string(op[4],op[0],op[1],0,-1,op[2],op[3])
	func box(x,y,w,h,c):ink.append([Rect2(x,y,w,h),c])
	func say(x,y,words,pt:=24,c:=PAPER,f:Font=FACE):ink.append([Vector2(x,y),words,pt,c,f])
	func photo(x,y,path):
		var im:=Image.load_from_file(path+".png")
		if not im:
			printerr("Missing ",path)
			get_tree().quit(1);return
		var piece:=ImageTexture.create_from_image(im)
		ink.append([piece,(Vector2(x,y)-piece.get_size()*.5).round(),Color.WHITE])
var page:=Sheet.new()
var stage:=SubViewport.new()
var paths:=OS.get_cmdline_user_args()
func _initialize():call_deferred("run")
func start(w:int,h:int,title:String,hint:String):
	stage.size=Vector2i(w,h)
	page.ink.clear()
	page.box(0,0,w,h,BLACK)
	page.box(22,20,5,35,GOLD)
	page.say(41,51,"06    /    "+title.to_upper(),37)
	page.say(w-31-FACE.get_string_size(hint,0,-1,23).x,48,hint,23,GOLD)
func save(file:String):
	stage.render_target_update_mode=SubViewport.UPDATE_ONCE
	page.queue_redraw()
	await RenderingServer.frame_post_draw
	var im:=stage.get_texture().get_image()
	if im.save_png(paths[3].path_join(file+".png"))!=OK:
		quit(1)
		return
	print("Filed ",file)
func comparisons(what:String,items:Array,n:int,prefix:String):
	for k in range(0,items.size(),n):
		var group:=items.slice(k,k+n)
		start(2410,137+341*group.size(),what+"     ·     %02d"%[1+k/n],"35°     /     NATIVE PLAY  165%     ·     CLOSE FITTED PER SUBJECT")
		for j in 4:
			page.say([342,683,1133,1810][j],102,["PLAY    PREVIOUS","PLAY    NOW","CLOSE    PREVIOUS","CLOSE    NOW"][j],23,GOLD)
		var y:=120
		for job in group:
			var id:String=prefix+":"+job
			page.box(16,y,2378,334,Color("b1aa96"))
			page.box(16,y,231,334,Color("26373a"))
			page.box(248,y,804,334,Color("a09986"))
			if prefix=="t":page.box(16,y,6,334,U.tint(job))
			page.say(35,y+145,R.Names[id][0],25)
			page.say(35,y+178,U.TITLES[U.DEPTS[job]] if prefix=="t" else "Haul Board",20,GOLD,BODY)
			for j in 4:
				page.photo([450,850,1387,2057][j],y+167,paths[j%2].path_join(prefix+"-"+job+"-1-"+("field" if j<2 else "close")))
			y+=341
		await save(what+"-%02d"%[1+k/n])
func run():
	for part in ["angles","scale"]:DirAccess.make_dir_recursive_absolute(paths[3].path_join(part))
	root.add_child(stage)
	stage.add_child(page)
	var posts:=U.DEPTS.keys()
	var fleet:=[]
	for group in R.FLEET:fleet.append_array(group.keys())
	start(2052,941,"Union index","ISSUE   /   STANDARD   /   PLAY  165%")
	for i in posts.size():
		var x:=20+288*(i%7)
		var y:=80+282*(i/7)
		var id:String=posts[i]
		page.box(x,y,282,221,Color("a49d8b"))
		page.photo(x+141,y+110,paths[1].path_join("t-"+id+"-1-field"))
		page.say(x+5,y+255,R.Names["t:"+id][0],25)
	await save("Index")
	await comparisons("Crews",posts,7,"t")
	if paths.size()<=4:await comparisons("Fleet",fleet,6,"v")
	for id:String in posts:
		if paths.size()>4 and not id in paths.slice(4):continue
		start(2070,1170,R.Names["t:"+id][0],"CLEARANCE   /   4 BEARINGS    ·    QUARTER TURN")
		for i in 3:
			var y:=80+356*i
			page.say(23,y+176,["ISSUE","Q  /  III","E  /  III"][i],23,GOLD)
			for j in 4:
				var x:=105+486*j
				page.box(x,y,480,346,Color("a8a18f"))
				page.photo(x+240,y+173,paths[2].path_join(id+str(i-1)+"-"+str(j)))
		await save("angles/"+id)
	var all:=posts+fleet
	for k in range(0,all.size(),6):
		var group:=all.slice(k,k+6)
		if paths.size()>4 and not group.any(func(v):return v in paths.slice(4)):continue
		var pitch:=504 if "bell" in group else 432
		start(1960,104+pitch*ceili(group.size()*.5),"Standing measure    ·    %02d"%[1+k/6],"UNION CHECKER    /    1.75 m    ·    0.25 m DIVISIONS")
		for i in group.size():
			var id:String=group[i]
			var x:=31+950*(i%2)
			var y:=85+pitch*(i/2)
			var half:=pitch/2-25
			page.box(x,y,936,2*half,Color("b1aa96"))
			page.photo(x+468,y+half,paths[2].path_join("scale-"+id))
			var zero:=y+half+(1.75 if id=="bell" else 1.355)*116.
			for j in 44:
				var h:=zero-116.*.6*j/7.
				if h<y+15:break
				page.box(x+45,h,29 if j%4==0 else 11,2,BLACK)
				if j%4==0:page.say(x+14,h+6,str(j/4),18,BLACK)
			page.box(x+43,y+14,2,zero-13-y,BLACK)
			page.box(x+45,zero,850,2,Color(BLACK,.5))
			page.say(x+8,y+pitch-20,R.Names[("t:" if id in posts else "v:")+id][0],24)
		await save("scale/Run-%02d"%[1+k/6])
	quit()
