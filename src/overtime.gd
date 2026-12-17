extends RefCounted
## Return-shift dispatch book. Order is derived from the absolute wave.
## Changing a book changes what a checkpoint means, so bump this revision.
const REVISION:=1
const LIMIT:=36

# Each card retains its leading train. Later books trade the order of the
# following trains. Uppercase crews use the high grade on the Cut.
const BOOKS:={
	"deadwater":[
		["Back through",.64,3.92,"hrbbsr bbbrrb kkrbbrr hbrrcs rrbbbrr hrbssbc crrrhbr"],
		["Wash patrol",.57,3.66,"bbbbrrb hccbrb brbbrbb bkkrbb hrbbhrr rsbbrcb bbbhbrb"],
		["Cable run",.66,3.48,"hrssrb crhrsb hrrbsbb rbkkrr hrbssbr ccrhbsb rrhhssrb"],
		["Ridge relay",.60,3.76,"ccrhrbb kkkbbrr rcrhhbs cbrrkkb hbrcbsb krkcrrb hcrrhbrc"],
		["Toll docket",.62,3.62,"hhsbrcb crrbscc kkcrrbb rbhrrkb hrXbrhc cchbrrb kkrccrr hhrsrcb"]
	],
	"limekiln":[
		["Dust pairs",.65,3.95,"TtBbrb HRcbtr TBsBrr htcRrBb KbbRrB TrbthB TcrhbrR"],
		["Rail siding",.61,3.48,"rhTbrbb tcrbHB bbrbbRT TBrkbbr rbbTHbb crrthBr hrbsbBb"],
		["Scale test",.66,3.53,"HhTrbsb CrrRct hTbRbkB Tcrhsrb btRbHhc tTrBbrr HcrrChB"],
		["Stack lift",.59,3.81,"TkkrBrb hrcTBCb kkrTbrb HhTrSrb rkkrHbc tcBrCbb hrTcrSb"],
		["Kiln purge",.62,3.55,"TrhBsbb tbHcBrb TkkBkrb hCrHrbs ThtXBrb cbrHrTb KkrHtbb TcrrhRB"]
	],
	"salt":[
		["Cradle vans",.65,4.0,"hbrdbb hbbdrb brrdbcr crbhbs hdbbrrb bkkbbrb rhdrbbr"],
		["Gate sprint",.57,3.92,"bbbbrhb rkbrbbd bbbdhbr hbrbrrb brkbbrr cbrbbhr drbbbcb"],
		["Lift rights",.65,4.15,"hbrdsbr cbrhrdb hbdsbbr rcrdrhb brbbhds rhdskkb cchbdrb"],
		["Rail glare",.61,3.71,"bkkccbr hbrbdbb cbrbkkr hrdbrrb kbrcbcr hrbkkrb hbrdcrc"],
		["Weigh ticket",.64,3.87,"rrhbdcb hbrdbsb kkrrcbc bbrckkb hXbrdhc rbhdrrb kkbbcrs cbrhrbc"]
	],
	"coast":[
		["Neap tide",.65,3.67,"hbbtrb brrttbr rchbrbt tkrkbbr hbrbstb cbrtbbt rthbrrb"],
		["Foam line",.58,3.32,"bttbrbb hbrttbb trkbrbb bbcrhtb brrbbrt tbhbkbr crbrbtt"],
		["Intake silt",.64,3.65,"cctrbrb hhbsrbt hbrbctc bcsrhbb hrkbtbr hctbbrb brrtscc"],
		["Breakwater",.61,3.45,"hbbkktb rrhbctt kkbrbct tbrhbrs hbrcttb kbckbrt btrthbc"],
		["Gate trial",.62,3.62,"trhbcbr brtkktb cbtbrrs hrbrbct hXttrbc cbrktrb trthbrb tkrbcth"]
	]
}

static func make(g, number:int)->Dictionary:
	var book:int=floori((number-11)/5.)
	var slot:=(number-11)%5
	var inspection:=slot==4
	var cards:Array=BOOKS[g.map.id]
	var card:Array=cards[slot if inspection else (slot+book)%4]
	var groups:PackedStringArray=card[3].split(" ")
	var following:=groups.slice(1)
	var shift:=(book*5+int(g.mode))%following.size()
	for i in following.size():
		groups[i+1]=following[(i+shift)%following.size()]
	# Give a boss a queue to catch, and leave space for its tail.
	if inspection:
		for i in groups.size():
			if "X" in groups[i]:
				var other:=groups[4]
				groups[4]=groups[i]
				groups[i]=other
				break
	var order:=" ".join(groups)
	var formation:=""
	var grades:=""
	for code in order:
		formation+="X" if code=="X" else code.to_lower()
		if g.map.merge>=0.:
			grades+=" " if code==" " else ("0" if code==code.to_upper() or code=="k" else "1")
	# The authored finale already contains the map's Relief/Drought factor.
	# More pressure comes from the queues, then strength, never more slots.
	# Each book starts above the previous inspection, even
	# when the convoy card moves. Cap the factor past normal survival.
	var extra:=mini(number-11,72)
	var growth:=1.13+.085*extra+.012*extra*extra
	var row:={"name":card[0],"spacing":card[1],"gap":card[2],"formation":formation,
		"scale":float(g.waves.back().scale)*growth}
	if grades!="":row.grades=grades
	if g.mode==2:g.map.traffic.reinforce(row,formation.find("h"))
	return row

# A five-dispatch book on every stop. Keep only the active ticket, even
# after hours of play. The return train always includes the local machine.
static func next_ticket(g,extra:int)->Dictionary:
	var row:Dictionary
	if BOOKS.has(g.map.id):
		row=make(g,extra+10)
	else:
		# Rotate whole eastern formations. Each has matching grade and
		# cargo metadata that cannot be shuffled character by character.
		var book:=(extra-1)/5
		var slot:=(extra-1)%5
		var source:int=-1 if slot==4 else -2-(slot+book)%4
		row=g.waves[source].duplicate(true)
		row.spacing=maxf(.50,float(row.spacing)*pow(.96,book+1))
		row.gap=maxf(1.35,float(row.gap)*pow(.93,book+1))
	var step:=extra-1.
	row.scale=float(g.waves.back().scale)*(1.09+.055*step+.002*step*step)
	return row
