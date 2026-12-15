extends "res://test/frontier/thaw/play.gd"
## One paid Standard opening on the actual snow road. The same sled,
## traffic and clock run continuously. The first frame is also taken at Play.
func samples():
	relief=true
	_reset()
	var book=preload("res://test/frontier/relief/order.gd").new("thaw",1,0)
	book.g=g
	book.buy()
	if not g.start_wave():
		quit(1)
		return
	goto(Vector2(-11.45,-7.42),3.)
	var first:Dictionary={}
	var shown:=false
	var age:=0.
	for n in 280:
		book.attend()
		tick(.05)
		if not first and g.enemies:first=g.enemies[0]
		if first.is_empty():continue
		if not shown and first.x>=-12.35 and g.rules.throwing_snow(g,first):
			shown=true
			rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await shot("Spray.png")
			goto(Vector2(-11.45,-7.42),1.65)
			rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await shot("Play.png")
			goto(Vector2(-11.45,-7.42),3.)
		if first.gritted:
			age+=.05
			if shown and age>.44:
				rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
				await shot("Cleats.png")
				return
	push_error("Missed an Ice runner pass")
	quit(1)
