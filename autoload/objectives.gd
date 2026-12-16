extends Node
## Objective list shown in the HUD's upper left. The HUD listens to
## Events.objective_changed and reads `current` and `completed`.

var current: String = ""
var completed: Array[String] = []


func set_objective(text: String) -> void:
	if current == text:
		return
	if current != "":
		completed.append(current)
	current = text
	Events.objective_changed.emit()


func clear() -> void:
	current = ""
	completed.clear()
	Events.objective_changed.emit()
