extends "res://src/regional/line/return_yard.gd"
## The film driver owns a temporary shift only. Do not issue a second
## set of crews or give it access to a player's profile.
const Gate=preload("res://test/season/gate.gd")
var field_order:="good"

func _boot():
	contracts_open=false
	line_issue=func(_state,_legacy):pass
	super()

func contract_title()->String:return "Field test"
func local_status(game:Game)->String:return game.rules.tool_status(game)

# Time the same callback as play. No synthetic step or script-only substitute.
var measuring:=false
var update_us:=0
func _process(delta:float)->bool:
	if not measuring:return super(delta)
	var started:=Time.get_ticks_usec()
	var done:=super(delta)
	update_us=Time.get_ticks_usec()-started
	return done
