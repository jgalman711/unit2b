class_name InteractSpot
extends StaticBody3D
## A spot a scene waits for him to use: shows a prompt and emits `used`.

signal used

@export var prompt := ""
@export var enabled := false


func get_prompt() -> String:
	return prompt if enabled else ""


func interact(_player: Node) -> void:
	if enabled:
		used.emit()
