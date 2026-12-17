extends RefCounted
## One returning crew list, three fresh yards. No contracts multiply outgoing
## damage, change the leak cap, remove earned fittings or add hidden health.
## Formation and grade strings are always cut together at a convoy boundary.
const LEGS:=3
const WAVES:=4
const GROUND:=[
	["Keep the junction clear of posts.",Rect2(-4,-4,8,8)],
	["The upper quarry bench is closed to posts.",Rect2(-60,-40,120,37)],
	["No posts on the west salt bank.",Rect2(-60,-40,54,80)],
	["The east end of the flyover is closed to posts.",Rect2(4,-5,12,10)],
	["The west lock yard is closed to posts.",Rect2(-60,-40,48,80)],
	["No posts in the central sorting yard.",Rect2(-7,-3,14,6)],
	["Keep the west loading apron clear.",Rect2(-60,-40,51,80)],
	["No posts on the south bank.",Rect2(-60,4,120,36)],
	["The east flume bank is closed to posts.",Rect2(10,-40,50,80)],
	["No posts at the west gate.",Rect2(-60,-40,49,80)],
	["Keep the north salt cut clear of posts.",Rect2(-60,-40,120,37)],
	["The quayside east of the chain is closed.",Rect2(7,-40,53,80)],
	["No posts in the middle settling bed.",Rect2(-6,-4,12,8)],
	["Keep the upper east turnout clear of posts.",Rect2(4,-40,56,39)],
	["No posts on the spring house approach.",Rect2(10,-40,50,80)],
	["No posts beside the two public taps.",Rect2(-8,3,16,37)]]
const PRIORITY:=["last","strongest","weakest","first","weakest","last","strongest","first",
	"last","strongest","first","weakest","strongest","last","weakest","first"]
const DIAL:={
	"first":"Guns favour the front of the queue. Target dials lock.",
	"last":"Guns favour the back of the queue. Target dials lock.",
	"weakest":"Guns favour the least health. Target dials lock.",
	"strongest":"Guns favour the most health. Target dials lock."}
# Escort, ordered grades, local machine and short encounter preview. Grade 0
# is the normal road. Do not send a yard vehicle up a ferry lane.
const ESCORT:=[
	["hssb","","X","Two Pickers follow a Bowser ahead of the Toll collector."],
	["tztb","1001","X","Tippers on both grades lead the Kiln rake."],
	["dkdk","","X","Flatbeds and Gliders screen the Rail jack."],
	["ntnt","","X","Pontoon vans and Tenders lead the Gate tug."],
	["tppk","","X","Pinch cabs tail a tractor ahead of the Lock dredger."],
	["hhvv","0101","f","Bowsers bring flying repairs ahead of the Felt press."],
	["llbb","0011","w","Two sling loads lead the Floating workshop."],
	["vnnn","","B","A Service van sends three skiers ahead of the boiler."],
	["tkkt","0000","X","Gliders fly between two tractors before the toll ram."],
	["qzqz","0011","w","Shutters and Breakers lead on both roads."],
	["ccko","","X","Two Augers and a Road boss lead the Kiln rake."],
	["vlvl","0110","w","Line boats flank Pontoon vans before Ballast king."],
	["dshs","0011","j","Pickers and a flatbed race the Rail jack to wrecks."],
	["qvnn","","w","A second plough sends skiers in front of Cornice."],
	["dldv","0121","f","Covered drays and a Patch balloon lead the Felt press."],
	["mzzm","0011","w","Manifold trucks charge both roads before Head of line."]]
# Four short dispatches with a fresh allowance on each new yard. The last
# encounter takes a complete final machine from the stop's working book.
const SOURCE:=[[1,3,5,8],[2,4,7,10],[6,9,11,-1]]
const SPEND:=[460,515,615]
const STRENGTH:=[
	[2.75,3.45,4.10,5.2],[1.45,1.75,2.1,2.45],
	[1.75,2.40,2.95,3.65],[1.50,2.11,2.45,2.90],
	[1.99,2.54,3.15,3.65],[1.10,1.22,1.45,1.65],
	[1.21,1.49,1.83,2.15],[1.96,2.43,2.93,3.47],
	[1.40,1.8,2.04,2.45],[1.24,1.47,1.61,1.85],
	[1.17,1.34,1.5,1.72],[.84,1.02,1.19,1.44],
	[1.12,1.31,1.58,1.78],[1.51,1.7,1.86,2.12],
	[1.18,1.38,1.73,2.09],[1.25,1.53,1.81,2.25]]
const LEG_SCALE:=[.94,1.,1.13]
const FINAL:=[5.15,2.64,3.,3.27,4.65,1.6,2.08,3.07,2.64,1.94,1.95,1.23,1.8,1.95,2.06,1.85]

static func notes(index:int)->Array:
	if index<0 or index>=GROUND.size():return []
	return [GROUND[index][0],DIAL[PRIORITY[index]],ESCORT[index][3]]

static func _compact(w:Dictionary):
	var spans:=0
	for k in w.formation.length():
		if w.formation[k]!=" ":continue
		spans+=1
		if spans<4 or k-spans+1<16:continue
		w.formation=w.formation.left(k)
		if w.has("grades"):w.grades=w.grades.left(k)
		break
	if w.has("foreman") and not w.formation.contains(w.foreman):w.erase("foreman")
	w.gap=clampf(w.gap,1.85,3.12)

static func _company(w:Dictionary,index:int):
	var call:Array=ESCORT[index]
	# Put the extra convoy immediately before the group carrying the boss.
	# The two coupling releases at Tap street remain indexed by dispatch.
	var at:int=w.formation.find(call[2])
	assert(at>=0)
	while at>0 and w.formation[at-1]!=" ":at-=1
	w.formation=w.formation.insert(at,call[0]+" ")
	if w.has("grades"):
		assert(call[0].length()==call[1].length())
		w.grades=w.grades.insert(at,call[1]+"0")
	if w.has("escorts"):
		for i in w.escorts.size():
			if w.escorts[i]>=at:w.escorts[i]+=call[0].length()+1

static func apply(g,index:int,leg:int)->void:
	if g.line_contract!=3 or leg<0 or leg>=LEGS or g.map.equipment.has("ultra_leg"):return
	var zone:Dictionary=g.map.equipment
	zone.choose_opening=true
	zone.ultra_leg=leg
	zone.ultra_note=notes(index)[leg]
	if leg==0:zone.ultra_closed=GROUND[index][1]
	if leg==1:zone.ultra_priority=PRIORITY[index]
	# Commission.open_ground refunds the starter before the first order.
	g.scrap=SPEND[leg]-g.tower_spec("repeater").cost
	var out:=[]
	for i in WAVES:
		var n:int=SOURCE[leg][i]
		var w:Dictionary=g.waves[n].duplicate(true)
		if n==-1:
			_company(w,index)
			w.scale=FINAL[index]
		else:
			_compact(w)
			w.scale=STRENGTH[index][i]*LEG_SCALE[leg]
		w.brief=zone.ultra_note
		w.bounty_cut=4
		w.clear_bonus=28
		out.append(w)
	g.waves=out
	g.map.waves=out
