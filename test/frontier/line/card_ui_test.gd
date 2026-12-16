extends SceneTree
## Production fonts at canvas size. Longest entries and a full page of
## the archive must clear both columns and the strip of controls.
const Cards=preload("res://src/regional/line/field_cards.gd")
var checks:=0
var failed:=0
var dismissals:=0
var panel:=Cards.new()
var portrait:=Cards.Photo.new()

func check(ok:bool,note:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(note)

func _initialize():
	call_deferred("run")

func key(code:int,echo:=false):
	var press:=InputEventKey.new()
	press.keycode=code
	press.pressed=true
	press.echo=echo
	panel._input(press)

func click(id:String,release:=""):
	var event:=InputEventMouseButton.new()
	event.pressed=true
	event.button_index=MOUSE_BUTTON_LEFT
	event.position=panel.controls[id].get_center()
	panel._input(event)
	event.pressed=false
	if release:event.position=panel.controls[release].get_center()
	panel._input(event)

func run():
	for name_ in ["Patch balloon","Ice runner","Pontoon van","Travelling boiler","Floating workshop"]:
		var text:=preload("res://src/hud.gd").call_sign({"name":name_,"type":"job"})
		check(text==name_.to_upper(),"Uncut field name "+name_)
	quit(1)
	root.add_child(panel)
	root.add_child(portrait)
	panel.closed.connect(func():dismissals+=1)
	check(not panel.visible,"Mounted silently")
	for id in Cards.CARDS:
		var brief:String=Cards.FIRST[id]
		check(brief.count(".")==1 and brief.ends_with(".") and brief.length()<85,"Short first encounter for "+id)
	panel.show_cards(["t:comb","v:bike","t:comb","unknown",32])
	check(panel.visible and panel.listing==["t:comb","v:bike"] and not panel.archive,"Unique valid keys in issue order")
	key(KEY_RIGHT,true)
	check(panel.current==0,"Ignore held keys")
	key(KEY_RIGHT)
	check(panel.current==1,"Advance")
	click("prev","done")
	check(panel.current==1 and panel.visible,"Refuse a cross-button drag")
	click("prev")
	key(KEY_ENTER)
	check(panel.current==1 and panel.visible,"Read the next entry")
	key(KEY_SPACE)
	check(not panel.visible and dismissals==1,"File at end of packet")
	key(KEY_ESCAPE)
	check(dismissals==1,"No duplicate close while hidden")
	panel.show_cards([],true)
	key(KEY_TAB)
	key(KEY_HOME)
	check(panel.listing.is_empty() and not "next" in panel.controls,"Empty book reveals nothing")
	key(KEY_ESCAPE)
	panel.show_cards(["v:bike"],true)
	key(KEY_TAB)
	check(panel.section==1 and panel.listing==["v:bike"] and not "section0" in panel.controls,"Leave locked tabs empty")
	click("close")
	panel.show_cards(Cards.CARDS.keys(),true)
	for group in [1,0]:
		key(KEY_TAB)
		check(panel.section==group and panel.listing.size()==[21,30][group],"Both tabs browse independently")
		key(KEY_R)
		key(KEY_A)
		key(KEY_T if group==0 else KEY_I)
		check(panel.listing[panel.current]==("t:repeater" if group==0 else "v:jack"),"Find a name by its first few letters")
		key(KEY_END)
		check(panel.current==panel.listing.size()-1 and ("card"+str(panel.current)) in panel.controls,"Follow the last entry")
		key(KEY_DOWN)
		check(panel.current==0,"Wrap through the register")
		click("card4")
		check(panel.current==4,"Click index")
		for i in panel.listing.size():
			panel.select_card(i)
			var id:String=panel.listing[i]
			var row:Array=Cards.CARDS[id]
			portrait.pose(id,Vector2i(208,208))
			check(portrait.bounds.size.x>.1 and portrait.bounds.size.y>.1 and portrait.mount.get_child_count()==1,"Fitted 3D model for "+id)
			for j in 3:
				var count:=Cards.FACES[j] as int
				var width:=Cards.TEXT_WIDTH[j] as int
				var runs:=Cards.lines(row[j+1],count,width)
				check(runs.size()<=3-int(j>0),id+" fits field "+str(j)+" in "+str(runs.size())+" lines")
				for ln in runs:
					check(Cards.book.get_string_size(ln,HORIZONTAL_ALIGNMENT_LEFT,-1,count).x<=width,id+" field width")
			var title:String=row[0].to_upper()
			var size:=Cards.fit_size(title,Cards.heavy,38,486)
			check(size>=26 and Cards.heavy.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=486,"Fitted title "+title)
			var hits:=panel.controls.values()
			for j in hits.size():
				check(Rect2(0,0,1280,720).encloses(hits[j]),"Visible control "+id)
				for k in j:check(not hits[j].intersects(hits[k]),"No overlapping controls on "+id)
	key(KEY_ESCAPE)
	check(dismissals==4 and not panel.visible,"Return to the route")
	print("Field guide    ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
