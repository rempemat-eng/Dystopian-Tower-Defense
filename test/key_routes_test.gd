extends "res://test/access_survey_test.gd"
## Exercise real keyboard dispatch on every campaign stop. Keep normal
## survey tests separate so the unmodified-default baseline also runs.
func _stop(index:int,tilt_index:int,zoom:float):
	super(index,tilt_index,zoom)
	if tilt_index or zoom!=1.:return
	var owner=live_app if west else self
	var panel=live_app.overlay if west else board
	owner.prefs.bindings={"crew1":KEY_D,"speed":KEY_W,"upgrade":KEY_N,"launch":KEY_8,"left":KEY_7,"right":KEY_9,"sell":KEY_O,"priority":KEY_X}
	check(g.line_contract>=0,"Campaign bindings active")
	check(panel.key_label("crew1")=="D" and panel.key_label("speed")=="W","Custom key captions")
	tap(KEY_1,false)
	check(owner.chosen.is_empty(),"Stock crew hotkey retired")
	tap(KEY_D,false)
	check(owner.chosen==g.tower_types()[0],"Crew selection")
	owner.chosen=""
	var start_speed:int=owner.speed
	tap(KEY_F,false)
	check(start_speed==owner.speed,"Old speed key retired")
	tap(KEY_W,false)
	check(start_speed!=owner.speed,"Custom speed")
	tap(KEY_W,false)
	check(start_speed==owner.speed,"Restore speed")
	tap(KEY_SPACE,false)
	check(g.phase=="build","Old launch key retired")
	# Older dispatches may already own a Ratchet. Follow the post bought
	# by the survey click, never a row index or a presumed empty sheet.
	var count:int=g.towers.size()
	var post:Dictionary=g.towers.back()
	owner.selected=post.id
	tap(KEY_U,false)
	check(post.stage==1,"Retired upgrade key")
	tap(KEY_N,false)
	tap(KEY_N,false)
	check(post.stage==3,"Remapped shared tiers")
	tap(KEY_Q,false)
	tap(KEY_E,false)
	check(post.stage==3,"Retired branch keys inactive")
	tap(KEY_7 if index%2 else KEY_9,false)
	check(post.stage==4 and post.branch==1-(index%2),"Matching branch input")
	if g.can_change_priority(post):
		var priority:String=post.priority
		tap(KEY_X,false)
		check(priority!=post.priority and start_speed==owner.speed,"Targeting takes precedence over alias")
	tap(KEY_BACKSPACE,false)
	check(g.towers.size()==count and g.tower_at(post.id)==post,"Mac delete cannot sell after reassignment")
	var due:int=g.scrap+post.refund
	tap(KEY_O,false)
	check(g.towers.size()==count-1 and not g.tower_at(post.id) and g.scrap==due,"Sell at the posted price")
	owner.prefs.bindings={}
	tap(KEY_F,false)
	check(start_speed!=owner.speed,"Reverted speed")
	tap(KEY_F,false)
