extends RefCounted
## The route edits future shifts. The van edits one slot on a live board.
## In both registers keys are indexed by the stable crew catalogue.
const Stock=preload("res://src/shift.gd")
const Cards=Stock.Cards

static func draw(h):
	var app=h.app
	var van:bool=app.modal=="relief"
	var stop:int=app.game.stop if van else app.stop
	var pool:Array=app.profile.pool(stop)
	var slots:Array=app.game.tower_types() if van else app.profile.shift(stop)
	var cell:int=clampi(app.crew_slot,0,slots.size()-1)
	var names:=Cards.TYPES.keys()
	h.draw_rect(h.Frame.bounds(),Color("080e12bd" if van else "080e12df"))
	h._space(h.CENTER,h.ui_zoom())
	h.slab(Rect2(94,67,1092,586),h.DARK)
	h.slab(Rect2(97,70,1086,580),h.EDGE)
	h.slab(Rect2(99,72,1082,576),h.INK)
	h._enamel(Rect2(108,83,1064,55),Color("203b3b"))
	h._stud(121,109)
	h.label(144,121,"CREW VAN" if van else "SHIFT REGISTER",34,h.PAPER,-1,h.heavy)
	h.label(435,117,"%02d  /  %s"%[stop+1,app.profile.stop_name(stop).to_upper()],21,h.AQUA,-1,h.heavy)
	if van:
		h.label(750,118,"ONE TRANSFER    /    NO DEPOT REPAIRS",19,h.IVORY,400,h.heavy)
	else:
		h.label(724,117,"ON DUTY",16,h.IVORY,114)
		for i in 2:
			var x:=841+156*i
			var active:bool=app.profile.shift_index(stop)==i
			var shift:String=["day","night"][i]
			h._key(shift,Rect2(x,90,149,40),h.BASE,active)
			h.label(x,117,shift.to_upper(),20,h.STAMP if active else h.CHALK,149,h.heavy)
	h.label(135,168,"01    REPLACE AN UNBUILT CREW" if van else "01    CHOOSE A BUILD SLOT",19,h.IVORY,-1,h.heavy)
	h.label(475,168,"02    CHOOSE A REPLACEMENT    /    BUILD COST SHOWN" if van else "02    PICK A CREW    /    PICK ONE ON DUTY TO SWAP SLOTS",19,h.IVORY,-1,h.heavy)
	h.box(456,152,1,379,h.EDGE)
	for i in slots.size():
		var key:String=slots[i]
		var allowed:bool=not van or app.game.can_release(i)
		var selected:bool=i==cell and allowed
		var y:=181+i*58
		var r:=Rect2(126,y,314,52)
		if allowed:h._key("slot%d"%i,r,h.IRON,selected)
		else:h._enamel(r,h.WELL)
		var ink:Color=h.STAMP if selected else h.CHALK if allowed else h.SUB
		h.label(141,y+33,"0%d"%(i+1),20,ink,-1,h.heavy)
		h.portrait(h.tower_slot(names.find(key)),185,y+1,49)
		h.label(245,y+34,Cards.TYPES[key].name.to_upper(),22,ink,-1,h.heavy)
		if not allowed:h.label(374,y+32,"BUILT",16,h.SUB,62,h.heavy)
		elif selected and van:h.label(383,y+34,"→",25,h.STAMP,48)
	for i in names.size():
		var key:String=names[i]
		var desc:Dictionary=Cards.TYPES[key]
		var assigned:=slots.find(key)
		var x:=474+340*(i%2)
		var y:=181+70*floori(i/2.)
		var r:=Rect2(x,y,331,65)
		if key not in pool:
			h.slab(r,h.WELL)
			h.label(x+18,y+27,"HELD AT THE "+Stock.source(i).to_upper(),18,h.SUB,-1,h.heavy)
			h.label(x+18,y+49,"Clear this stop and theirs to transfer",16,h.SUB,-1,h.book)
			continue
		var active:bool=app.reserve==key if van else assigned==cell
		var allowed:bool=not van or app.can_swap(cell,key)
		var ink:Color=h.STAMP if active else h.CHALK if allowed else h.SUB
		var second:Color=h.STAMP if active else h.SUB
		if allowed:h._key("issue%d"%i,r,h.IRON if assigned>=0 else h.BASE,active)
		else:h._enamel(r,h.WELL)
		h.portrait(h.tower_slot(i),x+4,y+2,60)
		h.label(x+71,y+26,desc.name.to_upper(),20,ink,-1,h.heavy)
		h.label(x+71,y+49,"%s    /    %d scrap"%[Stock.JOBS[i],desc.cost],17,second,-1,h.book)
		var tag:="0%d"%(assigned+1) if assigned>=0 else "IN" if active else "PICK" if van else "ADD"
		h.label(x+246,y+39,tag,19,ink if assigned>=0 or active else h.AQUA,75,h.heavy)
	var swap:bool=van and app.can_swap(cell,app.reserve)
	var focus:String=app.reserve if swap else slots[cell]
	var hover:String=h.hit(app.cursor)
	if hover.begins_with("issue"):focus=names[int(hover.substr(5))]
	var helper:String=Cards.TYPES[focus].description
	var inbound:String=h.forecast() if van else h.opening_forecast()
	var title:String="WAVE %02d"%app.game.wave if van else "WAVE 01"
	h.slab(Rect2(126,537,1024,31),h.WELL,3)
	h.label(136,559,title,17,h.AQUA,-1,h.heavy)
	h.box(217,543,1,19,h.RULE)
	h.label(233,559,inbound,h.fit_size(inbound,h.font,17,901),h.PAPER)
	var team:=slots.duplicate()
	if swap:team[cell]=app.reserve
	var note:="Day and Night save separately. Continue keeps your current crews."
	if van:
		note="Built crews stay. A swap lasts for this run only."
		if swap:note="OUT   %s      /      IN   %s      /      FREE SWAP"%[Cards.TYPES[slots[cell]].name.to_upper(),Cards.TYPES[app.reserve].name.to_upper()]
	var air_cover:=Stock.relief(team)
	if not air_cover:
		note=note+"    /    No air crew to build" if swap else "Add Ratchet or Cloudburst to defend against Gliders."
	h.label(136,591,helper,h.fit_size(helper,h.book,17,569),h.CHALK,-1,h.book)
	h.label(136,616,note,h.fit_size(note,h.font,17,569),h.SUB if air_cover else h.GOLD)
	if van:
		if swap:h._key("swap",Rect2(729,576,176,48),h.AQUA)
		else:h._enamel(Rect2(729,576,176,48),h.WELL)
		h.label(729,607,"CONFIRM SWAP",18,h.STAMP if swap else h.SUB,176,h.heavy)
	else:
		h._key("reset_shift",Rect2(729,576,176,48),h.IRON)
		h.label(729,607,"RESET SHIFT",18,h.CHALK,176,h.heavy)
	h._key("resume",Rect2(916,576,235,48),h.ICE)
	h.label(916,607,"ESC    /    BACK TO PAUSE" if van else "ESC    /    BACK TO LINE",18,h.STAMP,235,h.heavy)
