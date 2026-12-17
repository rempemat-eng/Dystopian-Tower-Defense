extends RefCounted
## Opening the lock should teach the rope before an escort can occupy it.
## Each early crossing leaves room to work, even if the preceding tractor
## is still winching aboard. Later flights bypass the transfer bottleneck.
const LOCK:=[
	[.65,.78,1.09,1.51,2.18,2.61,2.81,3.12,3.32,3.46],
	[.67,.86,1.43,2.05,2.23,2.9,3.68,4.81,6.37,7.48],
	[.67,1.11,1.43,2.05,2.67,4.07,5.44,6.46,7.4,7.76]]
const CANAL:=[
	{1:"rt r rt",5:"tpn tt rht ht",
	 6:"hrk tnt pkrr kt",7:"nthp rtp rhtk",
	 8:"nphkk hoz tkr hrt",9:"rkp tth hnkr hoz nr",10:"htk ps tX ht kkrp"},
	{1:"rt r rt",5:"tpn tt rpht ht",7:"thp ntpk rshtkk",9:"rkkp tth hnkk hoz nksnk"},
	{1:"rt r rt",2:"tp hh t ptr",6:"hhrk tnt pkrr skt",7:"thhp ntp krnhkt",9:"rkkp tthh hnkk hoz snnkk"}]

# Upper case takes the freight court. Keep the first drays on the
# drying road, then split them behind the blinds. On Relief, postpone
# the double run and leave a transfer window between closing groups.
const MILL:=[
	{1:"dBr dBrr bRdr",2:"ddr HVbr BddrB dhs",4:"Dhvbr hvrRs HVdr NLbrd",
	 9:"hvdDR HVdDb rlsb HVSrr HOZLb Bdhv",10:"hdvsR HVdlr ldFRb HDVSr BHVdr hdv"},
	{1:"dBr dBrr bRdr",4:"Dhvbr hdvRs HVdrD NLbrd",6:"DLrRD HVnvs dDddr HVRbd s n",
	 9:"hvdDR HVdDb rDlsb HVSrr HOZLb BDhv Nn"},
	{1:"dBr dBrr bRdr",6:"DLrRD HHVnvs dDddr HVRbd SDD"}]

static func apply(g):
	if g.map.id=="canal":
		for i in 10:g.waves[i].scale=LOCK[g.mode][i]
		for n in CANAL[g.mode]:g.waves[n-1].formation=CANAL[g.mode][n]
		# An escort following the head of the lock train brings
		# some of the pressure forward from the final crossing.
		if g.mode>0:
			g.waves[3].formation="hhoz rpt ttn"
			g.waves[9].scale*=1.2
		if g.mode==1:
			g.waves[4].formation="tpn tt rht ht"
			g.waves[4].scale=2.04
		g.waves[0].gap+=1.
		g.waves[1].gap+=.6 if g.mode!=2 else 0.
		for i in range(4,10):g.waves[i].gap+=[.65,.21,0.][g.mode]
	else:
		for n in MILL[g.mode]:
			var row:Dictionary=g.waves[n-1]
			var token:String=MILL[g.mode][n]
			row.formation=token.to_lower()
			row.grades=""
			for c in token:row.grades+="1" if c!=c.to_lower() else "0"
		if g.mode==1:
			# One covered dray tests the blind before a full skin cart.
			g.waves[0].scale=.57
			g.waves[3].scale=1.04
			# Send the loaded Bowser ahead of the last unfolding cart.
			g.waves[5].scale*=1.12
			# A second skin cart tests the other blind once the
			# first cart has opened up. No extra aircraft.
			g.waves[8].scale*=1.24
		if g.mode==0:
			for i in range(5,10):
				g.waves[i].scale=[1.04,1.23,1.61,1.69,1.88][i-5]
				g.waves[i].gap+=.57
