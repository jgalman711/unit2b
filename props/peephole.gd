class_name Peephole
extends StaticBody3D
## The front door's peephole. Looking through it shows the building's corridor
## through a small round lens, until he presses E (or moves). A mechanic only:
## nothing is scripted to be seen there yet (2026-12-18).
##
## Built on the front door's slab by condo_shell.gd, with a child "Camera" just
## outside the door.

const PROMPT := "Look through the peephole"
## The lens, as a share of the screen's height.
const LENS_RADIUS := 0.36
const LensShader := """
shader_type canvas_item;
uniform float radius = 0.36;
void fragment() {
	vec2 p = SCREEN_UV - 0.5;
	p.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(radius, radius + 0.04, length(p)));
}
"""

var _player: Player = null
var _frame := 0
var _lens: CanvasLayer


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_lens = CanvasLayer.new()
	_lens.layer = 4
	_lens.visible = false
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = LensShader
	material.set_shader_parameter("radius", LENS_RADIUS)
	rect.material = material
	_lens.add_child(rect)
	add_child(_lens)
	Events.player_died.connect(stop)
	Events.timeline_changed.connect(func(_timeline: int) -> void: stop())


func is_looking() -> bool:
	return _player != null


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false) or _door().is_open():
		return ""
	return PROMPT


func interact(player: Node) -> void:
	if get_prompt() == "" or is_looking():
		return
	_player = player as Player
	_player.controls_enabled = false
	_frame = Engine.get_process_frames()
	($Camera as Camera3D).make_current()
	_lens.visible = true


func stop() -> void:
	if not is_looking():
		return
	_lens.visible = false
	_player.get_camera().make_current()
	_player.controls_enabled = true
	_player = null


func _process(_delta: float) -> void:
	if not is_looking() or Engine.get_process_frames() == _frame:
		return
	for action: String in ["interact", "move_forward", "move_back", "move_left", "move_right"]:
		if Input.is_action_just_pressed(action):
			stop()
			return


## The door it is in: the slab's parent.
func _door() -> Door:
	return get_parent().get_parent() as Door
