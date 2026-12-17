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

func key(code:int,echo:=false,backward:=false):
	var press:=InputEventKey.new()
	press.keycode=code
	press.pressed=true
	press.shift_pressed=backward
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

func check_grid(id:String):
	var controls:Dictionary=panel.controls
	check(controls.get("close")==Rect2(544,656,192,40),"Fixed footer "+id)
	for key in controls:
		var r:Rect2=controls[key]
		check(r.size.y==40 and r.position.snapped(Vector2(8,8))==r.position,"Eight-pixel grid "+id+" "+key)
		check(key=="close" or r.end.y<=640,"Only close in footer "+id)
		if key in ["next","prev","done"]:
			check(r.size.x==192,"Matched navigation widths "+id)
		if key.begins_with("card"):check(r.size.x==264,"Index column "+id)
		if key.begins_with("section"):check(r.size.x==Cards.TAB_WIDTH,"Matched tabs "+id)
		for other in controls:
			if key!=other:check(not r.intersects(controls[other]),"Clean hit regions "+id+" "+key+" "+other)

func run():
	var rule:="67% and 33%" if preload("res://src/auger.gd").TWICE else "half health"
	check(rule in Cards.FIRST["v:crawler"] and rule in Cards.CARDS["v:crawler"][1] and rule in Cards.BEHAVIOR[5],"The same drill trigger in the first encounter, guide and forecast")
	check("Listening set" in Cards.CARDS["v:crawler"][2] and "underground" in Cards.CARDS["t:mortar"][3],"Which refit hits the dig")
	var tow:String=Cards.CARDS["v:scrapper"][3]
	check("Destroy" in tow and "Spillway" in tow and "scrap" in tow,"Tow recovery works without a spell")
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
		check(Cards.lines(brief,Cards.FACES[0],Cards.TEXT_WIDTH[0]).size()<=3,"Intro fits the copy column "+id)
		check(brief.count(".")==1 and brief.ends_with(".") and brief.length()<85,"Short first encounter for "+id)
	for size in [1,2]:
		panel.show_cards(Cards.CARDS.keys().slice(0,size))
		check_grid("intro "+str(size))
		check("done" in panel.controls and not "next" in panel.controls,"Single advance on a packet")
		panel.hide()
	panel.show_cards(["t:comb","v:bike","t:comb","t:bell","t:block","unknown",32])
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
	key(KEY_PAGEUP)
	key(KEY_HOME)
	check(panel.listing.is_empty() and not "next" in panel.controls,"Empty book reveals nothing")
	key(KEY_ESCAPE)
	panel.show_cards(["v:bike"],true)
	key(KEY_PAGEUP)
	check(panel.section==1 and panel.listing==["v:bike"] and not "section0" in panel.controls,"Leave locked tabs empty")
	click("close")
	panel.show_cards(Cards.CARDS.keys()+Cards.SPELLS.keys(),true)
	check("t:bell" not in panel.issued and "t:block" not in panel.issued,"Archived crews stay off the shelves")
	key(KEY_TAB)
	check(panel.menu_cursor.current=="section0" and panel.section==0,"Tab focuses the first tab without changing index")
	key(KEY_TAB,false,true)
	check(panel.menu_cursor.current=="close","Shift Tab wraps to the footer")
	key(KEY_TAB)
	key(KEY_TAB)
	key(KEY_ENTER)
	check(panel.section==1,"Enter follows the highlighted index")
	key(KEY_PAGEUP)
	check(panel.section==0 and panel.menu_cursor.current=="","Page Up switches index and leaves focus mode")
	for group in [1,0]:
		key(KEY_PAGEDOWN if group else KEY_PAGEUP)
		check(panel.section==group and panel.listing.size()==[19,30][group],"Both tabs browse independently")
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
			check_grid(id)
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
	click("section2")
	check(panel.listing==Cards.SPELLS.keys(),"All three spells have a separate guide section")
	for i in 3:
		var id:String="s:"+Cards.Aid.Rules.IDS[i]
		panel.select_card(i)
		check_grid(id)
		var record:=Cards.record(id)
		check(record[0]==Cards.Aid.Rules.NAMES[i],"Spell title "+id)
		check(Cards.lines(Cards.Aid.FIRST[id],Cards.FACES[0],Cards.TEXT_WIDTH[0]).size()==1,"Single line introduction "+id)
		for j in 3:
			check(Cards.lines(record[j+1],Cards.FACES[j],Cards.TEXT_WIDTH[j]).size()<=3-int(j>0),"Fits spell copy column "+id)
	key(KEY_B)
	key(KEY_L)
	check(panel.listing[panel.current]=="s:charge","Find a spell by name")
	panel.show_cards(["s:charge"])
	check(panel.listing==["s:charge"] and "done" in panel.controls,"One optional spell on its first receipt")
	check_grid("charge intro")
	key(KEY_ESCAPE)
	check(dismissals==4 and not panel.visible,"Return to the route")
	print("Field guide    ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
