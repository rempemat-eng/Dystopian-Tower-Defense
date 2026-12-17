extends RefCounted
## Eight local dispatches. Each starts with the normal issue, finishes with
## its own machine and pays for eight waves of buying, not a full shift.
const STRENGTH:={
	"siphon":[1.17,1.14,1.56,1.80,2.10,1.89,2.68,3.14],
	"draw":[.81,.91,1.04,1.18,1.68,1.32,2.04,2.47],
	"registry":[.86,.93,1.01,1.12,1.19,1.08,1.27,1.48],
	"ferry":[.64,.74,.80,.93,1.26,1.14,1.34,1.54],
	"beds":[.91,1.04,1.22,1.36,1.53,1.39,1.97,2.14],
	"gallery":[.88,.97,1.08,1.27,1.20,1.23,1.59,2.02],
	"zero":[.84,.98,1.17,1.38,1.55,1.31,1.79,2.31],
	"taps":[.72,.88,.96,1.02,1.14,1.05,1.39,2.06]}
const ROWS:=[0,2,5,8,12,10,16,-1]

static func assemble(g):
	var id:String=g.map.id
	var book:Array=[]
	for i in ROWS.size():
		var source:int=1 if i==1 and id in ["siphon","ferry"] else ROWS[i]
		if i==4 and id in ["gallery","zero","taps"]:source=14 if id=="taps" else 13
		var w:Dictionary=g.waves[source]
		w.scale=STRENGTH[id][i]
		w.clear_bonus=maxi(16,w.clear_bonus)
		match id:
			"siphon":
				if i==0:w.brief="No header wash today. Guard the flume and the long bend separately."
				if i==1:
					w.name="Empty flume"
					w.brief="Hold the Bowser without the help of the header."
			"draw":_alternate(w,i)
			"registry":
				if i==0:w.brief="The wind turns halfway through each wave. Riders can pass during the lull."
			"ferry":_paired(w)
			"gallery":
				w.gap+=.86
				if i==0:w.brief="The upper turnout is closed. Keep one gun at the chute and one at the lower turn."
			"zero":
				if i==0:w.brief="The lamp only covers the bore road. Light the other gates with Night watch."
			"taps":
				w.gap+=1.37
				if i==0:w.brief="Each broken coupling releases an escort on the opposite avenue."
		book.append(w)
	g.waves=book

# A screened queue at one door does not stop the opposite door opening.
static func _alternate(w:Dictionary,i:int):
	var letters:String=w.formation
	var middle:=letters.find(" ",letters.length()/2)
	var end:int=letters.length()
	var first:=false
	var second:=false
	for j in end:
		if letters[j]=="q":letters[j]="r"
		if letters[j] not in ["r","b"]:continue
		if not first or (j>middle and not second):
			letters[j]="q"
			w.grades[j]=str((i+int(first))%2)
			if first:second=true
			first=true
	w.formation=letters
	if i==0:w.brief="The first Shutter lorry takes one door, the next takes the other."

# Pair each unloading window's first two arrivals on opposite roads.
# A backed-up ramp still obeys the physical entry gap.
static func _paired(w:Dictionary):
	w.paired=true
	w.gap+=w.spacing
	for j in w.formation.length()-1:
		if j!=0 and w.formation[j-1]!=" ":continue
		w.grades[j+1]="1" if w.grades[j]=="0" else "0"
	if w.name=="Chain tight":w.brief="Each ferry lands on both ramps at once. Leave a gun on either side."
