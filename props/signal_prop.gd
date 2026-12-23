class_name SignalProp
extends LabelledProp
## A LabelledProp a story script listens to: interacting shows its message, then
## emits `used`.

signal used


func interact(player: Node) -> void:
	if _is_silent():
		return
	super.interact(player)
	used.emit()
