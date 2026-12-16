extends "res://test/survey/plates.gd"
## No scaling. Composite the alpha crops at the live Play pixel density.
var failures:=0

func coverage(id:String):
	var masks:=[]
	for i in 3:
		var im:=Image.load_from_file(paths[1].path_join("t-"+id+str(i-1)+"-field.png"))
		if not im or not Rect2i(135,15,268,240).encloses(im.get_used_rect()):
			push_error(id+" extends outside the Play cell")
			failures+=1
			return
		var mask:=BitMap.new()
		mask.create_from_image_alpha(im,.52)
		masks.append(mask)
	var counts:=[0,0,0]
	for y in range(15,255):
		for x in range(135,403):
			var a:bool=masks[0].get_bit(x,y)
			var b:bool=masks[1].get_bit(x,y)
			var c:bool=masks[2].get_bit(x,y)
			if a!=b:counts[0]+=1
			if a!=c:counts[1]+=1
			if b!=c:counts[2]+=1
	print("EDGE ",id," ",counts)
	if counts.min()<250:
		push_error(id+" needs a larger outline change")
		failures+=1

func run():
	root.add_child(stage)
	stage.add_child(page)
	start(1096,128+21*244,"Refit ledger","35°   /   PLAY 165%   ·   NATIVE")
	for j in 3:page.say(356+284*j,98,["ISSUE","Q   /   III","E   /   III"][j],21,GOLD)
	var keys:=U.DEPTS.keys()
	for j in keys.size():
		var id:String=keys[j]
		coverage(id)
		var y:=110+j*244
		page.box(16,y,1064,241,Color("a09987"))
		page.box(16,y,260,241,Color("2a3939"))
		page.box(16,y,6,241,U.tint(id))
		page.say(36,y+112,R.Names["t:"+id][0],26)
		page.say(36,y+142,U.TITLES[U.DEPTS[id]],20,GOLD,BODY)
		for i in 3:
			page.photo(395+273*i,y+120,paths[1].path_join("t-"+id+str(i-1)+"-field"))
	await save("Refits")
	print("Refit silhouettes: 63 checks, ",failures," failed")
	quit(int(failures>0))
