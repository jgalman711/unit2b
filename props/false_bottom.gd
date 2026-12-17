class_name FalseBottom
extends StaticBody3D
## A panel lying in a drawer that looks like its bottom, with something under it.
## Nothing gives it away until GameState.knows(needs_knowledge), or until his wife
## has left and he can search in peace; then he can lift it out, for good (flag "<panel_id>_removed").
##
## With guard_line set his wife stops him: in the past, until she has left the
## unit (flag "wife_left"), she says that line and it stays in.

const LIFT_TIME := 0.5
const LIFT := Vector3(-0.05, 0.22, 0.0)

@export var panel_id := ""
@export var prompt := ""
@export var needs_knowledge := ""
@export var guard_line: DialogueSequence

var _tween: Tween

@onready var _rest: Vector3 = position
@onready var _shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	_set_in(not is_removed())
	Events.flag_changed.connect(_on_flag_changed)


func is_removed() -> bool:
	return GameState.get_flag(_removed_flag(), false)


func get_prompt() -> String:
	var noticed: bool = GameState.knows(needs_knowledge) or GameState.get_flag(Wife.LEFT_FLAG, false)
	return prompt if noticed and not is_removed() else ""


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	if guard_line != null and GameState.timeline == GameState.Timeline.PAST \
			and not GameState.get_flag(Wife.LEFT_FLAG, false):
		Dialogue.play(guard_line)
		return
	GameState.set_flag(_removed_flag(), true)


func _removed_flag() -> String:
	return "%s_removed" % panel_id


func _set_in(is_in: bool) -> void:
	visible = is_in
	position = _rest
	_shape.set_deferred("disabled", not is_in)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name != _removed_flag():
		return
	if _tween:
		_tween.kill()
	_set_in(not bool(value))
	if bool(value):
		# Lifted out of the drawer, then gone.
		show()
		_tween = create_tween()
		_tween.tween_property(self, "position", _rest + LIFT, LIFT_TIME) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_callback(hide)
