extends "res://test/frontier/yard.gd"
## Boiler watch. A separate call from the upper railhead to the heating yard.
const Order=preload("res://test/frontier/thaw/order.gd")

func make_game()->Game:return Order.Book.make(difficulty)

func entries()->Dictionary:
	return {
		"Return ponds":"Send steam to the other pond with F. It takes 4.6 s to switch again.",
		"Condenser":"Exposes one cab under steam. Add a Ratchet or Long sight to stop it.",
		"Rain barrel":"Rinse and brake. Backwash spends three catches to stop one valve nearby.",
		"Cold return":"Brake a packed queue. Drip tray pays 12 for clicking a hooked load in range.",
		"Service van":"Takes 2 oil. Stops at the first grate for 2.2 s, then both ponds steam for 6.4 s.",
		"Travelling boiler":"Takes 16 oil. Gives Runners a fast south lane if the middle grate thaws.",
		"At the grates":"Stop the cab during the count or use Backwash." if challenge else "Stop the cab during the count or wash the grate with W. Steam hides targets."}

func action(game:Game)->void:
	if game.rules.divert(game):sound("pump")
	else:say("Wait for the return pipes to clear")

func local_status(game:Game)->String:
	var r=game.rules
	if r.surge>0.:return "Both steam   %.1f s   /   to %s"%[r.surge,"N" if not r.hot else "S"]
	var side:="North" if not r.hot else "South"
	return side+" steaming   "+("%.1f s"%r.lock if r.lock>0. else "/   Switch")

func instructions(game:Game)->String:
	var r=game.rules
	var urgent:String=r.warning_text(game)
	if urgent:return urgent
	if r.thaw:return "South lane thawed. Runners sprint along the slush to the oil gate."
	if r.surge:return "Both ponds steaming. Stovepipe can still hit a jam. A Condenser clears steam around one cab."
	if game.wave>10:return "Keep the oil tanks full or stand down between waves."
	if game.wave==1 and r.hot:
		var first:=game.tower_at(1)
		if first and first.level==1:return "North clear. Select the east Ratchet and press Q to upgrade."
		return "North clear. A second crew at the west bend can catch stragglers."
	return [
		"Keep oil in the east tanks. F clears the north bend for the Ratchet.",
		"Stop the van at the first grate or both ponds steam. Use W to wash it." if r.spill_ready(game) else "Stop the van at the first grate or both ponds steam. Keep the north bank clear.",
		"Pickers tow wrecks. Click a hooked tank before it leaves. Drip tray pays extra on a rescue.",
		"Try a Condenser on the north bend. Let it collect steam for Backwash.",
		"Stovepipe can work through steam. Aim for the jam behind a van.",
		"Switch steam north when the haulers reach the lower pond. Guard the last bend.",
		"Buy one charge with J if the reserve is low. A second delivery costs more.",
		"Pair Cold return with a hold on the bend. Its rinse slows the cabs behind a jam.",
		"Watch for Runners passing the queue. Cover the approach to the tanks.",
		"Stop the boiler at the middle grate. Give it 3.2 seconds and the south lane thaws."
	][game.wave-1]

func samples():
	# First dispatch from the same starting stock as the player.
	Order.issue(g,0)
	tick(0.)
	if "--valves-only" in OS.get_cmdline_user_args():
		await highlights()
		return
	await shot("BoilerWatch.png")
	g.start_wave()
	for i in 106:
		Order.attend(g)
		g.step(.1)
		elapsed+=.1
		g.events.clear()
	tick(0.)
	await shot("North.png")
	goto(Vector2(12.,-5.),1.65)
	await shot("Cinder.png")
	if "--returns" in OS.get_cmdline_user_args():await highlights()

# For review only. Continue the same legal order, catching a service job
# and the boiler at their actual stops. The player can make either view.
func highlights():
	var van:=false
	while g.phase in ["wave","build"]:
		if g.phase=="build":
			g.clear_yard()
			Order.issue(g,0)
			if not g.start_wave():break
		Order.attend(g)
		g.step(.1)
		elapsed+=.1
		var shot_id:=""
		for cab in g.enemies:
			if not cab.get("working",false):continue
			if not van and cab.type=="flush" and cab.valve<=1.6:
				van=true
				shot_id="Valve"
				goto(Vector2(11.9,-6.8),3.)
			if cab.type=="boiler":
				shot_id="Boiler"
				goto(Vector2(-4.,.25),2.6)
		if shot_id:
			show_step(.1)
			rigs.render_target_update_mode=SubViewport.UPDATE_ONCE
			await shot(shot_id+".png")
			if shot_id=="Boiler" and van:return
		g.events.clear()
	push_error("Missing one of the two valve witnesses")
	quit(1)
