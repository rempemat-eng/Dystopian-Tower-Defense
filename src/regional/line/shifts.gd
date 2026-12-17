extends RefCounted
## Player dispatches. The historical shift books remain available unchanged.
const HARDNESS:=[1,2,3,4,3,4,5,5,3,4,4,5,4,5,5,5]
const MODES:=[0,0,1,1,1,1,1,1,1,1,1,1,1,1,1,1]
const CHALLENGES:=[
	"Hand salvage","Fixed bearing","Closed ground","Flood watch",
	"Over the lock","Night repairs","Double sling","Dry return",
	"Dry header","Cold chain","Headwind","Same tide",
	"Waste gate",
	"Lower works",
	"Lamp failure",
	"Shift change"]
const TWISTS:=[
	"Collect 12 wrecks by hand.",
	"The quarry fan cannot turn.",
	"The upper yard east of the tracks is closed.",
	"The sump pump is offline.",
	"Gliders escort every tractor convoy.",
	"Patch balloons follow Bowsers on both roads.",
	"Sling carriers arrive in pairs for one brake.",
	"Stop the Service vans without the Spillway.",
	"The header wash is shut for repairs.",
	"Shutter lorries alternate between the two doors.",
	"The crosswind turns halfway through every wave.",
	"Both slipways unload together.",
	"The backwash follows the first heavy truck.",
	"The upper turnout is closed to crews.",
	"Only the pump gate has a working lamp.",
	"A second convoy answers each broken coupling."]

static func mode(index:int,contract:int)->int:
	return 1 if contract in [1,3] else MODES[index]

static func count(index:int,contract:int)->int:
	if contract==3:return 4
	if contract==1:return 7 if index<4 else 8
	if index>=8:return [25,25,25,26,26,27,28,30][index-8]
	return 18 if index<4 else 22

static func apply(g,index:int,contract:int):
	if g.line_contract!=-1:return
	g.line_contract=contract
	g.issue_field_tiers()
	# Run this after the initial commission and before drawing previews.
	# Historical replays still issue their saved pad orders verbatim.
	g.map.equipment.free_ground=true
	g.map.equipment.erase("piled")
	g.map.equipment.erase("numbered")
	# Classic Relief auto-collection stays on its own replay book.
	g.sweep=false
	if index>=4:
		# The historic short books bypass the Regional Line's eastern
		# dispatches. Commission them once for these contracts as well.
		if index<8 and (g.challenge or g.overtime):
			g.challenge=false
			g.overtime=false
			# This file is also used by the menu and HUD. Load the heavy
			# local rules only at dispatch rather than during UI startup.
			load("res://src/regional/line/east_duty.gd").apply(g)
			g.challenge=contract==1
			g.overtime=contract==2
		g.restriction="dry_shift" if contract==1 and index==7 else ""
		g.charged=g.restriction!="dry_shift"
	g.waves=g.waves.duplicate(true)
	if index>=8:
		g.map.equipment.choose_opening=true
		if contract==1:preload("res://src/regional/line/upper_contracts.gd").assemble(g)
		elif contract==0 and index>=12:preload("res://src/regional/line/late_patrols.gd").apply(g)
	elif contract==1:_challenge(g,index)
	else:_campaign(g,index)
	g.map.waves=g.waves
	if g.rules.has_method("commission_cycle"):g.rules.commission_cycle(g)

const WATCHES:=[
	preload("res://src/regional/line/opening_watch.gd"),
	preload("res://src/regional/line/crossing_watch.gd"),
	preload("res://src/regional/line/inland_watch.gd"),
	preload("res://src/regional/line/last_watch.gd")]

static func _campaign(g,index:int):
	if index==0:g.waves[2].gap+=1.21
	if index>=4:_east(g,index)
	WATCHES[index/2].apply(g)
	# Teach the outrider in one Pass convoy. Harbour and snow have
	# little air traffic, so dispatch riders test fast fire there.
	for i in range(11,g.waves.size()):
		g.waves[i].tank_jacket=true
		if index in [6,7] or (index==0 and i==15):g.waves[i].outriders=true
	if g.waves.size()>11:
		g.waves[11].brief="Use mortars on jacketed Bowsers and fast guns on outriders." if index in [6,7] else "Mortars or mixed fire break a Bowser’s new jacket."
	if index==0:g.waves[15].brief="Outriders dodge heavy shells. Cover the shoulder with a fast gun."

# Keep the local lessons in the first two or three dispatches.
const RETURNS:={
	"canal":["rr rrr rr","rp rr tr"],
	"mill":["bDR","drRb"],
	"dock":["rb rLr","rbr Nrb","bLr rBr"],
	"thaw":["rb bb","rbr vbb","bbv rbn"]}

static func _east(g,index:int):
	var site:String=g.map.id
	for i in RETURNS[site].size():
		var wave:Dictionary=g.waves[i]
		var coded:String=wave.formation
		if wave.has("grades"):
			for j in coded.length():
				if wave.grades[j]==("1" if site=="mill" else "0"):
					coded[j]=coded[j].to_upper()
		_pattern(index,wave,coded+" "+RETURNS[site][i])
		wave.bounty_cut=maxi(wave.get("bounty_cut",0),1)
		wave.gap+=[1.97,.43,1.24,.85][index-4]

# Mill capitals take the court. Dock capitals use the ferry except for
# the articulated tanker D, which must stay on solid ground.
static func _pattern(index:int,wave:Dictionary,letters:String):
	wave.formation=letters
	if index not in [5,6]:return
	wave.formation=""
	wave.grades=""
	for c in letters:
		var upper:bool=c!=c.to_lower()
		var train:bool=index==6 and c=="D"
		wave.formation+=c if train else c.to_lower()
		wave.grades+="1" if train or upper==(index==5) else "0"

static func _row(index:int,source:Array)->Dictionary:
	var row:={"name":source[0],"scale":source[1],"spacing":source[2],"gap":source[3],"bounty_cut":3}
	_pattern(index,row,source[4])
	return row

static func _challenge(g,index:int):
	if index==0:g.map.equipment.quota=12
	if index<4:
		var source:Array=g.waves
		g.waves=[source[0],source[1],source[2],source[3],source[4],source[7],source[9]]
		# Shorter watch, shorter purchase order. The last group still
		# contains the local machine, with the same watch-specific rule.
		g.waves[5].scale*=.79
		g.waves[6].scale*=.72
		return
	g.waves=[]
	for source:Array in RETURNS_CHALLENGE[g.map.id]:
		var row:=_row(index,source)
		row.bounty_cut=1
		g.waves.append(row)

# These short watches change what the player has to do at the machinery.
# Send the escort high while the table moves, pair the repair and tanker
# on the same road, or queue two slings against a single brake call.
const RETURNS_CHALLENGE:={
	"canal":[
		["Under the wing",.72,1.15,4.69,"rtk rk tr krr tk rrk rkr"],
		["Eye on the lock",1.11,1.02,4.36,"ktp hkk pr ktp tkr rrh tkr"],
		["Waiting room",1.68,.98,4.44,"rnk kt rrh tkp pnk rkr ntk"],
		["Two white lines",2.07,.95,4.33,"ozr phk rtk hkn tpk nkr ttkk pnk"],
		["Cradle run",2.84,.92,4.24,"kpt ktp knn rpk kht tks ozr ntk"],
		["Dead rope",5.41,.75,4.13,"pkk ktp nhk hrs ozp rkt pkkkkt pkkn"],
		["East landing",7.86,.70,4.21,"kkn htpkk tkkp ozp rtnk hnkk skp kkkkkkt"],
		["Wing over dredger",8.39,.78,4.24,"tk rtpk hkn srr kkktX ozp nhkt kktp"]],
	"mill":[
		["Borrowed canvas",.67,1.16,5.03,"drB hvbr DRdb HVbr Bdbr"],
		["Double stitch",.83,1.12,5.01,"HBdr dhvr BDDR HVbdr Dbbr"],
		["Patch by lantern",1.02,1.06,4.96,"HVrd brrB hvbD DLrr HVdR hrbb"],
		["The night porter",1.29,1.02,5.11,"hrvb HVrr nDLr hvdd DHVb Bdhv"],
		["Aerial cover",1.68,.93,4.97,"HVrRb lhvRr brnDD dHvbr HVdrr dhvBS"],
		["Reopened court",1.98,.95,4.85,"dhvrl HVrrd HVSrr lhvDR hozLD bdrdd"],
		["Downwind",2.48,.91,4.83,"Hvdr HVrrr dhvbl LVrbD HVsdD lhvRb hbrd"],
		["Press fit",2.57,.92,4.85,"ldhvs HVRdD hvsn hFDRb HVrrr HVSd drhvs"]],
	"dock":[
		["First pair",.88,1.17,4.62,"LLr brb hbr rbR brb LLr"],
		["Return tickets",1.08,1.1,4.54,"hrb LLr Nbr hsb rbR LLbr"],
		["Check both drums",1.36,1.05,4.62,"LhsL rbbr Nrrh rbLL hsrR brrb"],
		["Second descent",1.98,.89,4.38,"LLhrb Nbrs hsbL LrbR ozbr hbrb rbrN"],
		["Unsealed drums",2.30,.78,4.12,"Nhbrb LLbr rbbr ozrh bbsrR bLbrL brbb"],
		["Lift queue",2.96,.75,3.97,"LLhrr hrrb Nhsr rbrLL hbrs rrrL Lhrb"],
		["Truck and trailer",3.87,.77,4.44,"LLhrb Nrrs D rbrL Lhbr hsrb LLhr"],
		["One brake left",3.88,.78,4.32,"LLhrb Nrb hhrL LWhhs bLrhr srLbr hbLhrL"]],
	"thaw":[
		["Turn the ponds",1.25,1.18,4.58,"brvb rbb vrb hbr rvbr brr"],
		["Cold fingers",1.56,1.09,4.51,"vbhb hsr bvhb nrbr vbrb rhbr"],
		["Vans in tandem",1.95,1.06,4.41,"hvvb rnrb bhsv vsbb vhhr rvnb brr"],
		["Blocked return",2.41,1.04,4.36,"vhbr hrvr bhnv rrsv rnbh hhsr rbvb"],
		["On both banks",3.48,.92,4.28,"hsvb rnbv hrbr vhsn brrb hvoz rvnb"],
		["No spare steam",4.22,.91,4.32,"vhhb nvrsb vhbb ozrv hhsr rvbs nrbr"],
		["Frost line",4.95,.85,4.18,"hvvb hbrvb nvhb rvbv hssb hvbrr hrv"],
		["Last defrost",8.65,.71,3.98,"vhhb hsvnb rvonzBbr bnvrs hvhsb vrbb rrbb"]]}
