extends RefCounted

## Tune the two opening stops after the original route issues its crews.
## Keep the lessons identical. The first changes come after the tow drill.
static func apply(g):
	if g.stop==0:
		if g.mode==0:
			# Thin one train but keep the late rush on the shoulder.
			for i in range(5,10):
				g.waves[i].scale=[4.3,6.9,10.45,9.2,8.3][i-5]
				g.waves[i].gap+=.24
			g.waves[7].formation=g.waves[7].formation.replace("rrrbhrs","rrbhrs")
		elif g.mode==1:
			# Let an early order catch its breath before the shoulder opens.
			g.waves[2].scale*=.92
			g.waves[3].scale=2.25
			g.waves[4].scale=3.45
			g.waves[2].gap+=.3
		else:
			# The armoured approach used to assume a free flood.
			# Give the Ratchets a clear shot before the ram accelerates.
			g.map.equipment.drought_line=g.convoy.X.toll_line
			# Put a real gap either side of the ram. A committed
			# mortar can track it before the next group takes its aim.
			g.waves[9].formation=g.waves[9].formation.replace("rbsrXrrh","rbs X rrh")
			# One last Picker runs behind the return escorts.
			for i in range(3,8):
				g.waves[i].scale=[3.0,4.8,10.3,11.4,13.95][i-3]
				g.waves[i].gap-=.88
			g.waves[7].formation+=" brs"
	else:
		# Space out the Runaway grade bikes. Keep both approaches alive.
		if g.mode==0:
			for i in range(4,10):
				g.waves[i].scale*=[.94,.83,.68,.8,.77,.76][i-4]
				g.waves[i].gap+=.36
		elif g.mode==1:
			for i in [4,5,9]:
				g.waves[i].scale*=.92
				g.waves[i].gap+=.27
			g.waves[4].scale*=.85
			g.waves[5].scale*=.72
