extends "res://src/regional/yard.gd"
## Boiler watch. A separate call from the upper railhead to the heating yard.
const DistrictMap=preload("res://src/regional/thaw/register.gd")

func make_game()->Game:return DistrictMap.make(difficulty)

func entries()->Dictionary:
	return {
		"Return ponds":"Vents alternate every 4.6 s. Traffic gets a short sprint through the steam.",
		"Condenser":"Cools nearby guns between shots. Steam doubles the boost.",
		"Rain barrel":"Rinse and brake. Backwash spends three catches to stop one valve nearby.",
		"Cold return":"Brake a packed queue. Drip tray pays 6 extra scrap for a rinsed Bowser wreck.",
		"Service van":"Takes 2 oil. Stops by the north pond for 2.2 s, then both ponds steam for 6.4 s.",
		"Travelling boiler":"Stops on the middle road to thaw a fast lane for Runners.",
		"Service stops":"Stop the cab during the count or use Backwash." if challenge else "Stop the cab during the count or wash the cab with B. Steam speeds traffic."}

func action(game:Game)->void:
	if game.line_contract>=0:return
	if game.rules.divert(game):sound("pump")
	else:say("Wait for the return pipes to clear")

func local_status(game:Game)->String:
	var r=game.rules
	if game.line_contract>=0:return r.tool_status(game)
	if r.surge>0.:return "Both steam   %.1f s   /   to %s"%[r.surge,"N" if not r.hot else "S"]
	var side:="North" if not r.hot else "South"
	return side+" steaming   "+("%.1f s"%r.lock if r.lock>0. else "/   Switch")

func instructions(game:Game)->String:
	var r=game.rules
	var urgent:String=r.warning_text(game)
	if urgent:return urgent
	if r.thaw:return "South lane thawed. Runners sprint along the slush to the oil gate."
	if r.surge:return "Both bends are fast. A Condenser cuts the sprint short."
	if game.wave>game.waves.size() or (game.line_contract<0 and game.wave>10):return "Keep the oil tanks full or stand down between waves."
	if game.inspection():return "Stop the boiler on the middle road. Give it 3.2 seconds and the south lane thaws."
	if game.line_contract==1:return "No Spillway. Charge Backwash before the van stops."
	if game.line_contract<0 and game.wave==1 and r.hot:
		var first:=game.tower_at(1)
		if first and first.level==1:return "North clear. Select the east Ratchet and press Q to upgrade."
		return "North clear. A second crew at the west bend can catch stragglers."
	var ticket:=game.dispatch()
	if ticket.get("brief",""):return ticket.brief
	var notes:=[
		"Protect the oil tanks. Vents alternate between bends.",
		"Stop the van by the north pond or both ponds steam. Use B to wash it." if r.spill_ready(game) else "Stop the van by the north pond or both ponds steam. Keep the north bank clear.",
		"Pickers tow wrecks. Click a hooked tank before it leaves.",
		"Try a Condenser on the north bend. Let it collect steam for Backwash.",
		"Stovepipe can work through steam. Aim for the jam behind a van.",
		"Watch the last bend as haulers rush through the south vent.",
		"Leave room for a fast gun by the oil tanks to catch Runners." if game.line_contract>=0 else "Press J to buy 1 oil if the tanks run low. A second delivery costs more.",
		"Pair Cold return with a hold on the bend. Its rinse slows the cabs behind a jam.",
		"Watch for Runners passing the queue. Cover the approach to the tanks.",
		"Put a Gritter before the first bend to strip the Ice runners’ skis.",
		"Watch the fast pair behind the Service van. Clear the steam or they slip past."
	]
	return notes[game.wave-1] if game.wave<=notes.size() else "Clear the steam before the convoy reaches the tanks."
