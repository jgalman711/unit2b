extends Node3D
## Game entry point. For M1 the player starts in the present at the front door.


func _ready() -> void:
	GameState.set_timeline(GameState.Timeline.PRESENT)
	Objectives.set_objective("Find out what happened")


func _unhandled_input(event: InputEvent) -> void:
	# Graybox debug: F9 unlocks the nursery so the whole unit can be walked.
	if OS.is_debug_build() and event.is_action_pressed("debug_unlock"):
		GameState.set_flag("nursery_unlocked", true)
		Events.message_shown.emit("Debug: nursery unlocked")
