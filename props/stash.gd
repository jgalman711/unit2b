class_name Stash
extends StaticBody3D
## Something closed he can open, with something hidden inside (`Inside`, shown
## and usable once open), e.g. the TV console's drawer in Act 3 with her purchase
## order in it (user, 2026-12-30). Open is `opened_flag`; it stays open. Its
## `Front` slides out by `slide` as it opens.

@export var label := "Drawer"
@export var open_prompt := "Open the drawer"
@export var opened_flag := ""
@export var slide := Vector3(0.0, 0.0, 0.25)
## A noise she hears this far as it opens (Events.noise_made); 0 = none.
@export var noise := 0.0

@onready var _front: Node3D = $Front
@onready var _inside: Node3D = $Inside
var _closed_at := Vector3.ZERO


func _ready() -> void:
	_closed_at = _front.position
	Events.flag_changed.connect(func(flag: String, _value: Variant) -> void:
		if flag == opened_flag:
			_update())
	_update()


func is_open() -> bool:
	return GameState.get_flag(opened_flag, false)


func get_prompt() -> String:
	return "" if is_open() else open_prompt


func interact(_player: Node) -> void:
	if is_open():
		return
	GameState.set_flag(opened_flag, true)
	if noise > 0.0:
		Events.noise_made.emit(global_position, noise)


func _update() -> void:
	var open := is_open()
	_front.position = _closed_at + (slide if open else Vector3.ZERO)
	collision_layer = 0 if open else 2
	_inside.visible = open
	for body in _inside.find_children("*", "CollisionObject3D", true, false):
		(body as CollisionObject3D).collision_layer = 2 if open else 0
