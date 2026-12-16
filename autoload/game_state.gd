extends Node
## Owns every lasting piece of game state. Scenes read from here in _ready()
## and write back through set_flag(); interactables never keep lasting state.
##
## The past is one continuous night: it pauses while the player is in the
## present and is never reset. Saving is by checkpoint only (story beats);
## mirror travel does not save.

enum Timeline { PAST, PRESENT }

const SAVE_PATH := "user://checkpoint.json"

var timeline: Timeline = Timeline.PRESENT
## World state: booleans and small values (see docs build plan for the list).
var flags: Dictionary = {}
## What the player has learned. Never lost on death.
var knowledge: Dictionary = {}
## Where the player was in each timeline when he left it, keyed by timeline
## name ("PAST"/"PRESENT"), as JSON-safe [x, y, z, yaw].
var player_positions: Dictionary = {}
## Id of the last checkpoint reached, "" before the first.
var checkpoint_id: String = ""


func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return flags.get(flag_name, default)


func set_flag(flag_name: String, value: Variant) -> void:
	# Compare types first: GDScript errors on == between mismatched types.
	if flags.has(flag_name) and typeof(flags[flag_name]) == typeof(value) \
			and flags[flag_name] == value:
		return
	flags[flag_name] = value
	Events.flag_changed.emit(flag_name, value)


## Forgets every world flag (not knowledge). Listeners hear each one go false.
func clear_flags() -> void:
	var old := flags.keys()
	flags = {}
	for flag_name: String in old:
		Events.flag_changed.emit(flag_name, false)


func knows(key: String) -> bool:
	return knowledge.get(key, false)


func learn(key: String) -> void:
	knowledge[key] = true


func set_timeline(value: Timeline) -> void:
	if timeline == value:
		return
	timeline = value
	Events.timeline_changed.emit(timeline)


func store_player_position(which: Timeline, position: Vector3, yaw: float) -> void:
	player_positions[Timeline.keys()[which]] = [position.x, position.y, position.z, yaw]


## Returns [Vector3 position, float yaw], or [] if the player has not been there yet.
func get_player_position(which: Timeline) -> Array:
	var p: Array = player_positions.get(Timeline.keys()[which], [])
	if p.size() != 4:
		return []
	return [Vector3(p[0], p[1], p[2]), float(p[3])]


## Call at story beats only, never while the killer is chasing the player.
func save_checkpoint(id: String) -> void:
	checkpoint_id = id
	var data := {
		"checkpoint_id": checkpoint_id,
		"timeline": Timeline.keys()[timeline],
		"flags": flags,
		"knowledge": knowledge,
		"player_positions": player_positions,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write checkpoint: %s" % FileAccess.get_open_error())
		return
	file.store_string(JSON.stringify(data))
	Events.checkpoint_reached.emit(id)


func has_checkpoint() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


## Restores the last checkpoint after a death. Knowledge only ever grows.
func load_checkpoint() -> bool:
	if not has_checkpoint():
		return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Checkpoint file is corrupt: %s" % SAVE_PATH)
		return false
	checkpoint_id = data.get("checkpoint_id", "")
	flags = data.get("flags", {})
	knowledge.merge(data.get("knowledge", {}))
	player_positions = data.get("player_positions", {})
	set_timeline(Timeline.get(data.get("timeline", "PRESENT"), Timeline.PRESENT))
	return true
