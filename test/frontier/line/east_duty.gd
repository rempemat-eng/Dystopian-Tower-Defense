extends RefCounted
## The Regional Line reuses each yard's entry and delivery rules. At the
## mill, capitals use the freight court. At the dock, capitals use the lift.
## The lock and the thaw have only one lane. Their capitals are job codes.
const BOOK:={
	"canal":[
		["First trolley", "rt rr t"],
		["Short wheelbase", "tp ht ptr"],
		["Skins on the bank", "rnn th ntt"],
		["Room for the boss", "hoz rpt ttn"],
		["The west bollards", "tpn tt rpht ht"],
		["Over the lock", "hrk tnt pkrr kt"],
		["Empty return", "thp ntp rnht"],
		["Line under load", "phkk hoz tnk hrt"],
		["Full cradle", "rkp tth hnk hoz rt"],
		["Dredge the cut", "htk pn tX ht kkrp"]],
	"mill":[
		["Canvas on the court", "dBr dDrr bRdr"],
		["The mending run", "Dddr Hvbr BdDrB dhs"],
		["Rolls off the loom", "hvDl DRb HLV hdvRs"],
		["Wet hides", "Dhvbr hnvRs HVdr NLbrD"],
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
# Preserve the local price, cadence and mode schedule computed in Game.
# Replacing the formations would otherwise lose the Drought escorts.
static func apply(g):
	var site:String=g.map.id
	if not BOOK.has(site) or g.overtime or g.challenge or g.waves.size()!=10:return
	var first:=g.waves[0] as Dictionary
	if first.name==BOOK[site][0][0]:return
	var tickets:Array=g.waves.duplicate(true)
	for i in tickets.size():
		var wave:Dictionary=tickets[i]
		var text:String=BOOK[site][i][1]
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
		if g.mode==2:
			var at:int=wave.formation.find("h")
			if at>=0:g.map.traffic.reinforce(wave,at)
	g.waves=tickets
	g.map.waves=tickets
