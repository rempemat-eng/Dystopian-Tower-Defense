extends "res://test/survey/plates.gd"
## All photos are native. Use the same 0.60 world-unit figure on every
## elevation. The refit insets retain the pixel density of a live Play frame.
func run():
	root.add_child(stage)
	stage.add_child(page)
	var posts:=U.DEPTS.keys()
	for k in range(0,posts.size(),7):
		var pitch:=512 if "bell" in posts.slice(k,k+7) else 440
		if paths.size()>4 and not posts.slice(k,k+7).any(func(v):return v in paths.slice(4)):continue
		start(2304,117+7*pitch,"Work stations   /   %02d"%(1+k/7),"SCALE FIGURE   1.75 m      ·      HIGH      ·      35° PLAY AT 165%")
		for j in 7:
			var id:String=posts[k+j]
			var y:=90+pitch*j
			var title:String=R.Names["t:"+id][0]
			page.box(18,y,2268,pitch-8,Color("a89f8e"))
			page.box(18,y,2268,37,Color("293838"))
			page.box(18,y,6,37,U.tint(id))
			page.say(38,y+26,title,23)
			page.say(296,y+26,"ISSUE    /    STANDING MEASURE",19,GOLD)
			page.photo(486,y+pitch/2+13,paths[2].path_join("scale-"+id))
			page.box(953,y+37,1,pitch-45,BLACK)
			page.say(981,y+26,"CLOSE    /    ISSUE",19,GOLD)
			page.photo(1288,y+pitch/2+13,paths[1].path_join("t-"+id+"-1-close"))
			page.box(1623,y+37,663,pitch-45,Color("877f73"))
			page.say(1651,y+26,"PLAY    /    ISSUE",19,GOLD)
			page.say(1890,y+26,"Q   /   III",19,GOLD)
			page.say(2112,y+26,"E   /   III",19,GOLD)
			for option in [-1,0,1]:
				page.photo(1954+option*219,y+pitch/2+13,paths[1].path_join("t-"+id+str(option)+"-field"))
		await save("Equipment-%02d"%(1+k/7))
	quit()
