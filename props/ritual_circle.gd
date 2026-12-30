class_name RitualCircle
extends StaticBody3D
## Her ritual circle in the nursery that night, round the dress, inside the six
## candles (user, 2026-12-30; the disc itself is drawn by condo_shell.gd from
## condo_layout.gd RITUAL_CIRCLE, this sits on it). Once he has read the binding in the cult's book
## (`BINDING_KNOWN`, a page of cult_book.tres) he can alter it: salt from the
## kitchen (`SALT_FLAG`, a Pickup) to break it, then blood from his own hand to
## close it again (`ALTERED_FLAG`). The binding is meant to hold any of them who
## steps into it. It is useless: what follows is not decided yet (lore bible).
## Only in the past overlay.

const BINDING_KNOWN := "binding_known"
const SALT_FLAG := "salt_taken"
const ALTERED_FLAG := "circle_altered"
const ALTER_LINES := preload("res://dialogue/lines/act2_circle.tres")
## The salt ring and the blood on it.
const RING_RADIUS := 0.63
const SALT_COLOUR := Color(0.93, 0.93, 0.9)
const BLOOD_COLOUR := Color(0.35, 0.0, 0.0)

var _altered: Node3D


func _ready() -> void:
	_altered = _build_altered()
	add_child(_altered)
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.learned.connect(func(_key: String) -> void: _update())
	_update()


static func is_altered() -> bool:
	return GameState.get_flag(ALTERED_FLAG, false)


func _can_alter() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and GameState.knows(BINDING_KNOWN) and not is_altered()


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false) or not _can_alter():
		return ""
	return "Alter the circle"


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	if not GameState.get_flag(SALT_FLAG, false):
		Events.message_shown.emit("I need salt.")
		return
	GameState.set_flag(ALTERED_FLAG, true)
	Dialogue.play(ALTER_LINES)


func _update() -> void:
	collision_layer = 2 if _can_alter() else 0
	_altered.visible = is_altered()


## A ring of salt over her lines, and his blood dripped round it.
func _build_altered() -> Node3D:
	var root := Node3D.new()
	root.name = "Altered"
	var salt := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = RING_RADIUS - 0.03
	torus.outer_radius = RING_RADIUS + 0.03
	torus.material = _material(SALT_COLOUR)
	salt.mesh = torus
	salt.scale = Vector3(1.0, 0.15, 1.0)
	salt.position.y = 0.014  # over the shell's disc, whose top is at 0.011
	salt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(salt)
	var drop := CylinderMesh.new()
	drop.top_radius = 0.025
	drop.bottom_radius = 0.025
	drop.height = 0.004
	drop.material = _material(BLOOD_COLOUR)
	for i in 9:
		var angle := TAU * i / 9.0 + 0.2
		var blood := MeshInstance3D.new()
		blood.mesh = drop
		blood.position = Vector3(cos(angle) * RING_RADIUS, 0.019, sin(angle) * RING_RADIUS)
		blood.scale = Vector3(1.0 + 0.5 * (i % 3), 1.0, 1.0 + 0.3 * (i % 2))
		blood.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(blood)
	return root


func _material(colour: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.9
	return material
