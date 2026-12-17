extends RefCounted
## One instance belongs to one map in one simulation. Keep local state here.
## Game is passed into callbacks to avoid a reference cycle with its map.

var tower_specs := {}
var paths := {}


func setup(_game) -> void:
	pass


# Only remove challenge-specific equipment locks. Re-running setup
# would also reset the local traffic and tide controllers.
func lift_contract() -> void:
	pass


func elevation(_map, _distance: float) -> float:
	return 0.0


func build_reason(_map, _point: Vector2) -> String:
	return ""


# Local projections beyond the original plinths matter when buying a
# post. Older shifts keep their installed footing and all existing checks.
func footing_reason(_map, _point: Vector2) -> String:
	return ""


func challenge_met(_game) -> bool:
	return false


func step(_game) -> void:
	# Before engine speeds for this tick, including the newly spawned vehicle.
	pass


func before_advance(_game, _enemy: Dictionary, _next: float) -> void:
	pass


func after_move(_game) -> void:
	# Road positions have settled, but departures and shots have not run.
	pass


func rider_lane(game, _bike: Dictionary) -> float:
	return game.map.shoulder


func shoulder_clear(_game, _bike: Dictionary) -> bool:
	return true


func crew_hold(_game, _wreck: Dictionary) -> String:
	# Foot crews alone wait for local conditions. A direct order or a
	# winch line can still recover any unclaimed load.
	return ""


func can_collect(_game, _wreck: Dictionary) -> bool:
	# Shared by manual pickups and automatic reels. Must be side-effect free.
	return true


func collect(_game, _wreck: Dictionary) -> void:
	# After unlinking, before paying the final value and emitting salvage.
	pass


func kill(_game, _enemy: Dictionary, _wreck: Dictionary) -> void:
	# The load is already on the road. An empty dictionary means no load.
	pass


func leak(_game, _enemy: Dictionary) -> void:
	pass


func remove(_game, _enemy: Dictionary) -> void:
	# Exactly one removal per kill or escape, after its cause-specific hook.
	pass


func finish_wave(_game) -> void:
	pass


func can_target(_game, _tower: Dictionary, _enemy: Dictionary) -> bool:
	return true


func obscured(_game, _tower: Dictionary, _enemy: Dictionary) -> bool:
	return false


func tower_stats(_type: String, _level: int, _branch: int) -> Dictionary:
	# Local towers supply the same derived stat fields as Combat.stats().
	return {}


func fire(_game, _tower: Dictionary, _enemy: Dictionary) -> void:
	pass


func encode(_game) -> Dictionary:
	return {}


func decode(_game, state: Dictionary) -> bool:
	return state.is_empty()


func tool_status(_game) -> String:
	return ""


func snap(_map, point: Vector2) -> Vector2:
	return point


func windup(_g,_e:Dictionary)->bool:
	return false


func resolve(_g,_e:Dictionary)->bool:
	return false
