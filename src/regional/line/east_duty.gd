extends RefCounted
## The Regional Line reuses each yard's entry and delivery rules. At the
## mill, capitals use the freight court. At the dock, capitals use the lift.
## The lock and the thaw have only one lane. Their capitals are job codes.
const BOOK:={
	"canal":[
		["First trolley", "rt rr t"],
		["Short wheelbase", "tp ht ptr"],
		["Skins on the bank", "rnr th rtt"],
		["Room for the boss", "hoz rpt ttn"],
		["The west bollards", "tpn tt rpht ht"],
		["Over the lock", "hrk tnt pkrr kt"],
		["Empty return", "thp ntp rnht"],
		["Line under load", "phkk hoz tnnk hrt"],
		["Full cradle", "rkp tth hnk hoz nn"],
		["Dredge the cut", "htk pn tX ht kkrp"]],
	"mill":[
		["Canvas on the court", "dBr dDrr bRdr"],
		["The mending run", "Dddr HVbr BdDrB dhs"],
		["Rolls off the loom", "hvdl DRb HLV hdvRs"],
		["Wet hides", "Dhvbr hnvRs HVdr NLbrd"],
		["Unpaid toll", "brHVS ddlsd BDRbd hozDL"],
		["Paper ration", "DLrRD HVnvs dDddr HVRbd"],
		["Under felt", "hdvDR HVdRs lDBrb nHVSd hvdR"],
		["Switch the blinds", "DrlbD hvdSD HVSbr nHvdVs dLDrr"],
		["Covered escort", "hvdDR HVdDb rDlsb HVSrr HOZLb BDhv"],
		["Last impression", "hdvsR HVdlr ldFRb HDVSr BHVdr hdvD"]],
	"dock":[
		["Drums in the sling", "Lbr rbL br"],
		["Float test", "Lbr NrbL hbr"],
		["Salt on the rollers", "hbrL rbL hsrR"],
		["Double bottom", "Lhrb Nbr hsbL rbR"],
		["Quay patrol", "hLsrb Nbbr Lhr hozLrr"],
		["White oil", "LhLrb hsrN bbhrrr rrLhs"],
		["Deadweight", "hhLs rbhr rrLbNhr shhR bLr"],
		["Slipping the clutch", "Lbhrb rrbN hozrrs rbLrL hbsrb"],
		# The articulated tanker must stay on the long quay road.
		["The last draw", "Lhbr Nrs D LbrL hsr Lbrs"],
		["Workshop afloat", "Lhbrh Nrbs LWhhs bLrhr sLbr hbLhr"]],
	"thaw":[
		["Ash on the return", "brb bbr rbb"],
		["Loose return", "vrb hbr vbrb"],
		["Tracks on ice", "hsvb rnrb vsnb"],
		["Drain key", "rvbr bhsr vhnb hsr"],
		["Frost pocket", "vhh brnr hsvbb rhv"],
		["The salt truck", "bhsv rnbv hrbr vhs rrbb"],
		["Escort on the sill", "hrvb bvrsb vhoz bbrv hsr"],
		["Skating blind", "vhsv hbrnb hvh rbnv hsbb"],
		["Fog in the cut", "bnvrb hvhsb hsbvr vhrb bhozn"],
		["Last boiler charge", "vbhr vhhbs vnBbr bbnvr hvhsb rrbb"]]}
# Standard health curve. The native local schedule supplies the mode
# multiplier, spacing and breath between groups. Allow the double road
# time to settle before the two support trucks can reinforce one another.
const PRESSURE:={
	"canal":[.97,1.11,1.43,2.05,2.81,4.07,5.44,6.46,7.14,7.76],
	"mill":[.67,.72,.75,.81,1.01,1.23,1.63,2.04,2.22,2.36],
	"dock":[.81,.95,1.12,1.47,1.79,2.23,2.75,3.25,3.68,4.05],
	"thaw":[1.01,1.24,1.48,1.64,1.83,2.06,2.33,2.72,3.37,3.76]}
const HOME:={
	"canal":preload("res://src/regional/canal/definition.gd").BOOK,
	"mill":preload("res://src/regional/mill/register.gd").BOOK,
	"dock":preload("res://src/regional/dock/definition.gd").BOOK,
	"thaw":preload("res://src/regional/thaw/register.gd").BOOK}

# Replacing the formations would otherwise lose the Drought escorts.
static func apply(g):
	var site:String=g.map.id
	if not BOOK.has(site) or g.overtime or g.challenge or g.waves.size()!=10:return
	var first:=g.waves[0] as Dictionary
	if first.name==BOOK[site][0][0]:return
	# Pay for a specialist on the first watch. The local reserve was
	# originally sized for a roster before the three new freight jobs.
	g.scrap+={"canal":82,"mill":0,"dock":87,"thaw":79}[site]
	var tickets:Array=g.waves.duplicate(true)
	for i in tickets.size():
		var wave:Dictionary=tickets[i]
		var text:String=BOOK[site][i][1]
		# Riders on the transfer table cannot keep pace with a flight.
		# Stagger the air escort across several crossings, leaving the
		# dredger and all Drought escorts on their original schedules.
		if site=="canal" and g.mode!=2:
			if i==5:text="hrk tnt pkrr kkt"
			if i==6:text="thp ntpk rnhtkk" if g.mode==1 else "thp ntp rnhtk"
			if i==7:text="phkk hoz tnnkk hkrkt"
			if g.mode==1 and i==8:text="rkkp tth hnkk hoz nknk"
		wave.scale*=PRESSURE[site][i]/HOME[site][i][1]
		# Local workshops stop buying common parts as their racks fill.
		# Keep every wreck, field repair, load and clear bonus at full value.
		if i>=8:wave.bounty_cut=1 if i==8 else 3
		wave.name=BOOK[site][i][0]
		wave.formation=text
		if site=="mill" or site=="dock":
			wave.formation=""
			wave.grades=""
			for letter in text:
				var upper:bool=letter!=letter.to_lower()
				var tanker:bool=site=="dock" and letter=="D"
				wave.formation+=letter if tanker else letter.to_lower()
				wave.grades+="1" if tanker or (upper==(site=="mill")) else "0"
		# Shorten the first return intervals once the initial refits arrive.
		if site=="canal" and g.mode!=2 and i in [4,5,6,7]:
			wave.gap-=.31 if g.mode==1 else .19
			wave.scale*=1.14 if g.mode==1 else 1.065
		if site=="mill" and g.mode==0 and i in [5,6,7]:
			wave.scale*=1.068
		if g.mode==2:
			# Separate early slings on the lift while the player has only
			# two watches. Keep the later ferry and long road simultaneous.
			if site=="dock" and i in [2,3,4,5]:
				wave.scale*=.9
				wave.gap+=.47
			var at:int=wave.formation.find("h")
			if at>=0:g.map.traffic.reinforce(wave,at)
	g.waves=tickets
	g.map.waves=tickets
	if site in ["canal","mill"]:preload("res://src/regional/line/trims/inland.gd").apply(g)
	else:preload("res://src/regional/line/trims/quay.gd").apply(g)
