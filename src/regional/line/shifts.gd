extends RefCounted
## Player dispatches. The historical shift books remain available unchanged.
const HARDNESS:=[1,2,3,4,3,4,5,5]
const MODES:=[0,0,1,1,1,1,1,1]
const CHALLENGES:=[
	"Hand salvage","Fixed bearing","Pad 02 closed","Flood watch",
	"Over the lock","Night repairs","Double sling","Dry return"]
const TWISTS:=[
	"Collect 12 wrecks by hand.",
	"The quarry fan cannot turn.",
	"Defend the causeway without pad 02.",
	"The sump pump is offline.",
	"Gliders escort every tractor convoy.",
	"Patch balloons follow Bowsers on both roads.",
	"Sling carriers arrive in pairs for one brake.",
	"Stop the Service vans without the Spillway."]

static func mode(index:int,contract:int)->int:
	return 1 if contract==1 else MODES[index]

static func count(index:int,contract:int)->int:
	if contract==1:return 7 if index<4 else 8
	return 10 if index<4 else 12

static func apply(g,index:int,contract:int):
	if g.line_contract!=-1:return
	g.line_contract=contract
	if index>=4:
		# The historic short books bypass the Regional Line's eastern
		# dispatches. Commission them once for these contracts as well.
		if g.challenge or g.overtime:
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
	if contract==1:_challenge(g,index)
	else:_campaign(g,index)
	g.map.waves=g.waves

static func _campaign(g,index:int):
	match index:
		0:
			# Keep the two lessons intact. The return now reaches the
			# crossing just before the head of the next train arrives.
			for i in range(2,8):g.waves[i].gap+=1.21
		4,5,6,7:_east(g,index)

# A second work gang follows each short eastern dispatch. The new trains
# carry fewer saleable parts than full tankers. Picking up an actual load
# still pays the whole price. Between trains the road always remains live.
const RETURNS:={
	"canal":[
		"rr rrr rr","rp rr tr","nrr pr rn","pr oz nrr",
		"pnn rr rpt","kk kpr prr","rrp nkp pk","rp nk ozp",
		"kpk rkkn pps","nrz pr rr"],
	"mill":[
		"bDR","drRb","bDLB","NDbL","LrrB dDb","bDDlbr",
		"rBDbr","LrbD bDD","bRbD rrb","rLbD bbrr"],
	"dock":[
		"rb rLr","rbr Nrb","bLr rBr","rbr Nrb",
		"ozRb Lrbb","LLLbr rbrr","Rrb hhsrbL","Nrb ozbr",
		"rbs LbbR","Lrb bRrr"],
	"thaw":[
		"rb bb","rbr vbb","bbv rbn","bv rrs",
		"bnr br","rvb nrb","nbb oz","rbnv bn",
		"bnrs vb","rbnb rs"]}

# Keep Last Draw on the quayside, leave enough room after the Patch
# balloons for the crew to switch blinds, and keep the named final
# machine on the last wave. Rows are name, HP scale, interval, rest, train.
const LATE:={
	"canal":[
		["Brake shoes",7.06,.82,4.27,"ptpk hks ppnn ozr knkr ppr pkkr ntkk kzpr"],
		["Slack tide",7.82,.84,4.31,"nkr rkpk pnrkk tnnp pkkp hzk zpnk kkoz rpk"]],
	"mill":[
		["Pulp and dye",2.59,.96,4.17,"LDbdr dvsBn Nhvlr hvrBS llrDDB HVdDd hvsr dbRdd"],
		["Turn the cloth",2.78,.97,4.23,"HVnrr bdrlh HVSdd lhhvs nDLrr hozr Lddrr hvbD"]],
	"dock":[
		["Low on the blocks",4.21,.88,4.07,"NLrb hbsr rbLrh Lrrsh Lhbs bbrLL hrrs Lrhbb"],
		["Shore leave",4.56,.84,4.24,"Lrbh ozbsr Lhrbb Nrrsh hhsrL bbhozr LLrb rrbh"]],
	"thaw":[
		["Pipe lagging",3.59,.98,4.33,"hvnr bbsv rnhh ozbrs vbhbn hhrv hsnvr bbrb"],
		["Thin ice",3.95,.96,4.21,"vbbnr hrvb nnbb rbhvs vhoz svnb bbrhn hhvs"]]}

static func _east(g,index:int):
	var site:String=g.map.id
	for i in 10:
		var wave:Dictionary=g.waves[i]
		var coded:String=wave.formation
		if wave.has("grades"):
			for j in coded.length():
				if wave.grades[j]==("1" if site=="mill" else "0"):
					coded[j]=coded[j].to_upper()
		# The last run clears the road for the inspection machine.
		var more:String=RETURNS[site][i]
		_pattern(index,wave,more+" "+coded if i==9 else coded+" "+more)
		wave.bounty_cut=maxi(wave.get("bounty_cut",0),1)
		wave.gap+=[1.97,.43,1.24,.85][index-4]
		if index==5 and i==5:
			wave.gap-=.85
			wave.scale*=1.12
		if index==6 and i==5:
			# White oil. The two shore groups reach the lift queue close
			# together. A foreman must choose when to brake the sling.
			wave.spacing=.72
			wave.gap=3.36
			wave.scale*=1.17
		if index==6 and i==6:
			# The shore pair reaches the merge as the last sling lands.
			wave.spacing=.78
			wave.scale*=1.16
		# Let the escort clear one bend before the steam vans arrive.
		if index==7 and i in [6,7]:
			wave.scale*=.85
			wave.spacing+=.12
	for source:Array in LATE[site]:
		g.waves.insert(g.waves.size()-1,_row(index,source))
	if site=="canal":
		# Fast escorts replace loaded trolleys before the dredger arrives.
		# The lock buys fewer spare parts from these last three dispatches,
		# while carts, wrecks and the capstan still pay in full.
		for i in range(g.waves.size()-3,g.waves.size()):g.waves[i].bounty_cut=4
	g.waves[-1].scale=maxf(g.waves[-1].scale,g.waves[-2].scale)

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
		["Dead rope",5.11,.75,4.13,"pkk ktp nhk hrs ozp rkt pkkkkt pkn"],
		["East landing",7.54,.70,4.21,"kkn htpkk tkkp ozp rtnk hnkk skp kkkkt"],
		["Wing over dredger",8.39,.78,4.24,"tk rtpk hkn srr kkktX ozp nhkt kktp"]],
	"mill":[
		["Borrowed canvas",.67,1.16,4.23,"drB hvbr DRdb HVbr Bdbr"],
		["Double stitch",.83,1.12,4.17,"HBdr dhvr BDDR HVbdr Dbbr"],
		["Patch by lantern",.97,1.06,4.11,"HVrd brrB hvbD DLrr HVdR hrbb"],
		["The night porter",1.23,1.02,4.11,"hrvb HVrr nDLr hvdd DHVb Bdhv"],
		["Aerial cover",1.56,.93,4.28,"HVrRb lhvRr brnDD dHvbr HVdrr dhvBS"],
		["Reopened court",1.82,.95,4.17,"dhvrl HVrrd HVSrr lhvDR hozLD bdrdd"],
		["Downwind",2.12,.91,4.16,"Hvdr HVrrr dhvbl LVrbD HVsdD lhvRb hbrd"],
		["Press fit",2.39,.92,4.17,"ldhvs HVRdD hvsn hFDRb HVrrr HVSd drhvs"]],
	"dock":[
		["First pair",.88,1.17,4.62,"LLr brb hbr rbR brb LLr"],
		["Return tickets",1.08,1.1,4.54,"hrb LLr Nbr hsb rbR LLbr"],
		["Check both drums",1.36,1.05,4.62,"LhsL rbbr Nrrh rbLL hsrR brrb"],
		["Second descent",1.98,.89,4.38,"LLhrb Nbrs hsbL LrbR ozbr hbrb rbrN"],
		["Unsealed drums",2.57,.74,4.12,"Nhbrb LLbr rbhr ozrh hhsrR bLhrL brbb"],
		["Lift queue",3.12,.72,3.97,"LLhrr hrrb Nhsr rbrLL hhbs rrrL Lhrb"],
		["Truck and trailer",3.87,.77,4.44,"LLhrb Nrrs D rbrL Lhbr hsrb LLhr"],
		["One brake left",4.39,.73,4.32,"LLhrb Nrb hhrL LWhhs bLrhr srLbr hbLhrL"]],
	"thaw":[
		["Turn the ponds",1.09,1.18,4.58,"brvb rbb vrb hbr rvbr brr"],
		["Cold fingers",1.35,1.09,4.51,"vbhb hsr bvhb nrbr vbrb rhbr"],
		["Vans in tandem",1.59,1.06,4.41,"hvvb rnrb bhsv vsbb vhhr rvnb brr"],
		["Blocked return",1.81,1.04,4.36,"vhbr hrvr bhnv rrsv rnbh hhsr rbvb"],
		["On both banks",2.13,.98,4.28,"hsvb rnbv hrbr vhsn brrb hvoz rvnb"],
		["No spare steam",2.49,.96,4.32,"vhhb nvrsb vhbb ozrv hhsr rvbs nrbr"],
		["Frost line",2.92,.93,4.18,"hvvb hbrvb nvhb rvbv hssb hvbrr hrv"],
		["Last defrost",3.34,.91,4.16,"vhhb hsvnb rBbr bnvrs hvhsb vrbb rrbb"]]}
