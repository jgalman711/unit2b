class_name KeyBox
extends LabelledProp
## A small tin box on the floor of the hidden space behind the bedroom wardrobe,
## under the mirror (user, 2026-12-28), in both timelines. That night he can put
## the nursery key in it (NurseryKey.HIDDEN_FLAG) and take it out again; the
## present then finds it still there, and he takes it out (once). With nothing
## to put in or take out it says "I can put items in here." (its `msg` in
## condo_layout.gd; user 2026-12-28), in Act 1 too.

const KEY_COLOUR := Color(0.78, 0.62, 0.3)

var _key: MeshInstance3D


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	_key = MeshInstance3D.new()
	_key.name = "Key"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.09, 0.01, 0.025)
	var material := StandardMaterial3D.new()
	material.albedo_color = KEY_COLOUR
	material.metallic = 0.6
	material.roughness = 0.4
	mesh.material = material
	_key.mesh = mesh
	_key.position = Vector3(0, 0.066, 0)
	_key.rotation.y = 0.3
	add_child(_key)
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	_update()


func get_prompt() -> String:
	if _is_silent():
		return ""
	if _key_inside():
		return "Take the key"
	if GameState.timeline == GameState.Timeline.PAST and NurseryKey.held():
		return "Put the key in the box"
	return label


func interact(player: Node) -> void:
	if _is_silent():
		return
	if _key_inside():
		if GameState.timeline == GameState.Timeline.PAST:
			GameState.set_flag(NurseryKey.HIDDEN_FLAG, false)
		else:
			GameState.set_flag(NurseryKey.PRESENT_TAKEN_FLAG, true)
		Events.message_shown.emit("A key.")
	elif GameState.timeline == GameState.Timeline.PAST and NurseryKey.held():
		GameState.set_flag(NurseryKey.HIDDEN_FLAG, true)
	else:
		super(player)


func _key_inside() -> bool:
	if not GameState.get_flag(NurseryKey.HIDDEN_FLAG, false):
		return false
	return GameState.timeline == GameState.Timeline.PAST \
			or not GameState.get_flag(NurseryKey.PRESENT_TAKEN_FLAG, false)


func _update() -> void:
	_key.visible = _key_inside()
