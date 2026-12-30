extends Node
## Objective list, shown for a while in the HUD's upper left and while paused. The HUD listens to
## Events.objective_changed and reads `current`, `sub` and `completed`.

var current: String = ""
## A step towards the current one, shown under it (user, 2026-12-28); a new
## objective clears it.
var sub: String = ""
var completed: Array[String] = []


func set_objective(text: String) -> void:
	if current == text:
		return
	_complete_current()
	current = text
	sub = ""
	Events.objective_changed.emit()


func set_sub(text: String) -> void:
	if sub == text:
		return
	sub = text
	Events.objective_changed.emit()


## The current one is done and there is none for now.
func finish() -> void:
	_complete_current()
	current = ""
	sub = ""
	Events.objective_changed.emit()


func clear() -> void:
	current = ""
	sub = ""
	completed.clear()
	Events.objective_changed.emit()


func _complete_current() -> void:
	if current != "" and not completed.has(current):
		completed.append(current)
