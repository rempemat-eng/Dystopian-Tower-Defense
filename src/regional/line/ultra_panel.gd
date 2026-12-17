extends RefCounted
## Four contracts per leaf. The route desk owns focus and activation.
const Book=preload("res://src/regional/line/book.gd")
const Rules=preload("res://src/regional/line/ultra.gd")
static var caption:FontVariation
const LABELS:=["BUILD GROUND","FIRING ORDER","FINAL ESCORT"]

static func draw(d)->void:
	if caption==null:
		caption=FontVariation.new()
		caption.base_font=d.heavy
		caption.spacing_glyph=1
	var r:Book=d.stamps
	var index:int=d.stop
	var chapter:=index/4
	var leg:=r.ultra_leg(index)
	var points:=r.ultra_reserve(index)
	d._space()
	d.draw_rect(d.Frame.bounds(),d.WELL)
	d.box(0,-d.Frame.extra,1280,72+d.Frame.extra,d.INK)
	d.box(0,70,1280,2,d.BRASS)
	d._seal(Vector2(48,36))
	d._text(88,46,"ULTRA CHALLENGE",30,d.PAPER,360,d.heavy)
	d._text(760,44,"REGIONAL LINE    /    CONTRACTS",18,d.SUB,296,d.heavy)
	d._text(1080,44,"%02d / 16 SEALS"%r.ultra_seals.size(),20,d.GOLD,160,d.heavy)
	for page in 4:
		var x:=40+304*page
		var title:="SET %d    /    STOPS %02d – %02d"%[page+1,page*4+1,page*4+4]
		if chapter==page:
			d.slab(Rect2(x,96,288,40),d.PAPER_INK,4)
			d.label(x,122,title,18,d.STAMP_INK,288,d.heavy)
		else:d._tab("set"+str(page),x,96,288,title)
	d._text(40,176,"CHOOSE A STOP",18,d.ICE,312,d.heavy)
	for row in 4:
		var at:=chapter*4+row
		var key:="stop"+str(at)
		var y:=192+96*row
		var rect:=Rect2(40,y,328,80)
		var chosen:=at==index
		var edge:Color=d.GOLD if chosen else d.ICE if key==d.over else d.EDGE
		d.controls[key]=rect
		d.slab(rect,edge,5)
		d.slab(rect.grow(-2),d.ENAMEL if chosen or key==d.over else d.IRON,4)
		d._text(56,y+33,"%02d   %s"%[at+1,Book.NAMES[at].to_upper()],22,d.PAPER,296,caption)
		var held:=r.ultra_best(at)
		var saved:=r.ultra_leg(at)
		var detail:="Unsealed" if not held else "Seal    /    Best %d of 60"%held
		if saved:detail+="    ·    %d of 3 held"%saved
		d._text(56,y+61,detail,17,d.GOLD if held else d.ICE,296,d.book)
	d._text(40,596,"Finish all three for a seal.",18,d.PAPER,328,d.book)
	d._text(40,620,"No extra stars or training stamps.",17,d.SUB,328,d.book)
	d.slab(Rect2(392,160,848,464),d.IRON,6)
	d._text(416,199,Book.NAMES[index].to_upper(),28,d.PAPER,408,caption)
	d._text(896,197,("RESERVE BANKED   %d / %d"%[points,leg*20]) if leg else "3 ENCOUNTERS   /   4 WAVES EACH",18,d.GOLD,320,d.heavy)
	d._text(416,231,"Keep six crews. Start each encounter with fresh ground, scrap and 20 %s."%Book.UNITS[index].to_lower(),19,d.PAPER,800,d.book)
	var notes:=Rules.notes(index)
	for i in 3:
		var y:=248+48*i
		var ink:Color=d.GOLD if i==leg else d.ICE if i<leg else d.SUB
		d.box(416,y,800,1,d.EDGE)
		d._text(416,y+30,"HELD" if i<leg else "0%d"%(i+1),18,ink,44,d.heavy)
		d._text(472,y+30,LABELS[i],18,ink,152,d.heavy)
		d._text(632,y+30,notes[i],18,d.PAPER,584,d.book)
	d.box(416,392,800,1,d.EDGE)
	var kit:=r.ultra_loadout(index)
	for i in kit.size():
		var x:=416+136*i
		d.slab(Rect2(x,416,120,48),d.WELL,4)
		var role:String=Book.Fields.CARDS["t:"+kit[i]][0]
		d.label(x,447,role,d.fit_size(role,d.heavy,18,110),d.PAPER,120,d.heavy)
	d._text(416,498,"A loss restarts this contract. A win saves your place between encounters.",18,d.SUB,800,d.book)
	var dispatch:=Rect2(416,552,376,48)
	d.controls["send"]=dispatch
	d._enamel(dispatch,d.GOLD.darkened(.1) if d.press=="send" else d.GOLD.lightened(.12) if d.over=="send" else d.GOLD,4)
	d.label(416,583,("ENTER    /    CONTINUE   %d OF 3"%(leg+1)) if leg else "ENTER    /    START CONTRACT",19,d.INK,376,d.heavy)
	if leg:
		d._text(832,582,"Six crews locked until the contract ends.",18,d.ICE,384,d.book)
	else:d._tab("roster",832,552,376,"R    /    CHOOSE SIX CREWS",48)
	d.box(0,640,1280,80+d.Frame.extra,d.INK)
	d.box(0,640,1280,2,d.BRASS)
	d._text(40,682,d.notice if d.notice else r.warning if r.warning else "Arrow keys select a stop. Page keys change set.",17,d.PAPER,488,d.book)
	d.button("title",544,656,192,"ESC    /    BACK")
