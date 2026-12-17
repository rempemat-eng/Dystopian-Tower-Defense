extends RefCounted
## The first deliveries and the closing five rows stay intact. Infinite
## rotates those final formations, including after a Campaign victory.
## row, stocking factor, patrol, extra scrap on clearance, refit prompt.
const RETURN:={
	"beds":[
		[5,.48,"rbBRr bRrBb BrbRr bRBbr brRbR",7,"The flatbeds have passed. Refit the crew on the sand bank."],
		[14,.45,"rBRrBb rbBrR bRRbB brBRr BbRbr",12,"Light patrols after the foreman. Check the bridge guns before the next tow."],
		[18,.44,"RbrBR rbBrRB RrBbr bRRbr rBRbR",14,"The Gliders have gone. Refit before the next two queues."]],
	"gallery":[
		[15,.46,"rbbrb rbrbb rrbrb bbrrb rbrrb",10,"The boiler has passed. Fit a gun for the next armoured convoy."],
		[19,.47,"brrrb rbbrb brbbr rbrbb brbrb",12,"Clear sky over the gallery. Refit a crew on the lower turn."]],
	"zero":[
		[15,.43,"bRB/rb /rBbRr rBr/bR BrR/bb bRr/Br",13,"A break after the repair crews. Cover the camp gate before the next rush."],
		[17,.45,"RrB/bR rbR/Bb rRr/Bb BbR/rr rbB/rR",19,"The heavy loads have passed. Refit on the long bend."],
		[21,.41,"Brb/rR /bRrBr rR/bBr b/RbBr Bbr/rR",13,"The wind drops. Check your guns on the quarry road."]],
	"taps":[
		[16,.58,"bRrBbR RrbBrB rBbRB BrbRBr bRbRrB",8,"The train has passed. Refit on the road to the baths."],
		[18,.59,"RbrbRB bRrBrb RbRbr brBrBR RBbrRb",8,"The pumps are quiet. Refit the market guns before the next flight."],
		[23,.59,"rbRBrB RbBrRb bRbrB BRbrRb brBrBR",8,"A short patrol after the Gliders. Check both corners before the next tanker."]]}

static func apply(g):
	for row in RETURN.get(g.map.id,[]):
		var w:Dictionary=g.waves[row[0]-1]
		var camp:=false
		var stock:=""
		var lanes:=""
		for ch in row[2]:
			if ch=="/":
				camp=true
				continue
			stock+=ch.to_lower()
			lanes+="2" if camp else ("1" if ch!=ch.to_lower() else "0")
			camp=false
		w.formation=stock
		if w.has("grades"):w.grades=lanes
		w.scale*=row[1]
		w.gap=2.5 if g.map.id=="taps" else 3.9
		w.spacing=.91 if g.map.id=="taps" else 1.05
		w.clear_bonus+=row[3]
		w.brief=row[4]
