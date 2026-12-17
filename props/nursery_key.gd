class_name NurseryKey
extends StaticBody3D
## The key to the nursery, under the false bottom of the nightstand's top
## drawer. Having it is the flag "nursery_unlocked".

const KEY_FLAG := "nursery_unlocked"

@export var taken_message := ""

@onready var _shape: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	_update()
	Events.flag_changed.connect(func(flag_name: String, _value: Variant) -> void:
		if flag_name == KEY_FLAG:
			_update())


func get_prompt() -> String:
	return "Take the key"


func interact(_player: Node) -> void:
	GameState.set_flag(KEY_FLAG, true)
	Events.message_shown.emit(taken_message)


func _update() -> void:
	visible = not GameState.get_flag(KEY_FLAG, false)
	_shape.set_deferred("disabled", not visible)
