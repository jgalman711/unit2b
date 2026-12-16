extends Node
## Owns every lasting piece of game state. Scenes read from here in _ready()
## and write back through set_flag(); interactables never keep lasting state.
##
## The past is one continuous night: it pauses while the player is in the
## present and is never reset. Saving is by checkpoint only (story beats);
## mirror travel does not save.
##
## What is done in the past shows in the present, never the other way round. So
## flags set in the present are kept apart, on top of the past's: they are only
## seen there, until the same thing is changed in the past again.

enum Timeline { PAST, PRESENT }

const SAVE_PATH := "user://checkpoint.json"

var timeline: Timeline = Timeline.PRESENT
## World state: booleans and small values (see docs build plan for the list).
## Read it with get_flag(), not from here.
var flags: Dictionary = {}
## World state set in the present; covers the same flag in `flags` there.
var present_flags: Dictionary = {}
## What the player has learned. Never lost on death.
var knowledge: Dictionary = {}
## Where the player was in each timeline when he left it, keyed by timeline
## name ("PAST"/"PRESENT"), as JSON-safe [x, y, z, yaw].
var player_positions: Dictionary = {}
## Id of the last checkpoint reached, "" before the first.
var checkpoint_id: String = ""


func get_flag(flag_name: String, default: Variant = false) -> Variant:
	if timeline == Timeline.PRESENT and present_flags.has(flag_name):
		return present_flags[flag_name]
	return flags.get(flag_name, default)


func set_flag(flag_name: String, value: Variant) -> void:
	if _same(get_flag(flag_name, null), value):
		return
	if timeline == Timeline.PRESENT:
		present_flags[flag_name] = value
	else:
		flags[flag_name] = value
		present_flags.erase(flag_name)
	Events.flag_changed.emit(flag_name, value)


## For what goes with him between the timelines, like the mirror.
func set_flag_in_both(flag_name: String, value: Variant) -> void:
	var before: Variant = get_flag(flag_name, null)
	flags[flag_name] = value
	present_flags.erase(flag_name)
	if not _same(before, value):
		Events.flag_changed.emit(flag_name, value)


## Forgets every world flag (not knowledge). Listeners hear each one go false.
func clear_flags() -> void:
	var before := _seen_flags()
	flags = {}
	present_flags = {}
	_emit_changes(before)


func knows(key: String) -> bool:
	return knowledge.get(key, false)


func learn(key: String) -> void:
	if knows(key):
		return
	knowledge[key] = true
	Events.learned.emit(key)


## Listeners also hear every flag that is different in the other timeline.
func set_timeline(value: Timeline) -> void:
	if timeline == value:
		return
	var before := _seen_flags()
	timeline = value
	Events.timeline_changed.emit(timeline)
	_emit_changes(before)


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
		"present_flags": present_flags,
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
	var before := _seen_flags()
	var old_timeline := timeline
	checkpoint_id = data.get("checkpoint_id", "")
	flags = data.get("flags", {})
	present_flags = data.get("present_flags", {})
	knowledge.merge(data.get("knowledge", {}))
	player_positions = data.get("player_positions", {})
	timeline = Timeline.get(data.get("timeline", "PRESENT"), Timeline.PRESENT)
	if timeline != old_timeline:
		Events.timeline_changed.emit(timeline)
	_emit_changes(before)
	return true


## The flags as the current timeline sees them.
func _seen_flags() -> Dictionary:
	return flags.merged(present_flags, true) if timeline == Timeline.PRESENT else flags.duplicate()


## Emits flag_changed for what differs from `before`; a flag that is gone is false.
func _emit_changes(before: Dictionary) -> void:
	var now := _seen_flags()
	for flag_name: String in now:
		if not _same(before.get(flag_name), now[flag_name]):
			Events.flag_changed.emit(flag_name, now[flag_name])
	for flag_name: String in before:
		if not now.has(flag_name):
			Events.flag_changed.emit(flag_name, false)


## Compares types first: GDScript errors on == between mismatched types.
static func _same(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b
