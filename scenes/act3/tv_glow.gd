extends OmniLight3D
## The TV's light on the room, flickering a little.

@export var base_energy := 0.7
@export var flicker := 0.25
@export var change_every := 0.12

var _next := 0.0


func _process(delta: float) -> void:
	_next -= delta
	if _next > 0.0:
		return
	_next = change_every * randf_range(0.5, 1.5)
	light_energy = base_energy + randf_range(-flicker, flicker)
