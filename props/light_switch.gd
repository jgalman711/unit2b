class_name LightSwitch
extends StaticBody3D
## A light switch (user, 2026-12-27): using it turns its lights off or on. Each
## timeline keeps its own (the past that night and the present are days apart);
## main.gd sets how they start, by scene (condo_layout.gd LIGHTS_ON), and again
## on dying. With the power out it still clicks, and nothing lights.
##
## main.gd lights a house light only while the power is on and its switch is on
## (`lit()`), and listens to `toggled`. The wall switches are built from
## condo_layout.gd LIGHT_SWITCHES; the floor lamp is its own switch.

signal toggled

const GROUP := &"light_switches"

## For the prompt: "Turn off the <what>".
@export var what := "light"
## Its lights, besides any set in `lights` by whoever builds it.
@export var light_paths: Array[NodePath] = []
## Tilted to show which way it is; empty for none.
@export var rocker_path: NodePath

var lights: Array[Light3D] = []
var _on := {}


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	add_to_group(GROUP)
	for path in light_paths:
		lights.append(get_node(path))
	for light in lights:
		light.set_meta("light_switch", self)
	Events.timeline_changed.connect(func(_timeline: int) -> void: _show())
	_show()


func is_on() -> bool:
	return _on.get(GameState.timeline, true)


## Whether a light's switch (if it has one) is on.
static func lit(light: Light3D) -> bool:
	var switch: LightSwitch = light.get_meta("light_switch", null)
	return switch == null or switch.is_on()


## Sets it in a timeline, without a sound or a word (how a scene starts, or
## someone else using it).
func set_on(timeline: int, on: bool) -> void:
	_on[timeline] = on
	_show()
	toggled.emit()


## The switch with this `what`, or null.
static func named(tree: SceneTree, switch_what: String) -> LightSwitch:
	for switch: LightSwitch in tree.get_nodes_in_group(GROUP):
		if switch.what == switch_what:
			return switch
	return null


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false):
		return ""
	return ("Turn off the %s" if is_on() else "Turn on the %s") % what


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	_on[GameState.timeline] = not is_on()
	_show()
	toggled.emit()


func _show() -> void:
	var rocker := get_node_or_null(rocker_path) as Node3D
	if rocker != null:
		rocker.rotation.x = deg_to_rad(-12.0 if is_on() else 12.0)
