class_name WindowLatch
extends StaticBody3D
## The latch on an EntryWindow's sliding panel. It only locks in the past, with
## the window shut; otherwise it is just part of the window.

## Set by whoever builds it.
var window: EntryWindow


func get_prompt() -> String:
	if not _can_turn():
		return window.get_prompt()
	return ("Unlock the " if window.is_locked() else "Lock the ") + window.label.to_lower()


func interact(player: Node) -> void:
	if _can_turn():
		GameState.set_flag(window.lock_flag(), not window.is_locked())
	else:
		window.interact(player)


func _can_turn() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and not window.is_open() and not window.is_broken() \
			and not GameState.get_flag(LabelledProp.SILENT_FLAG, false)
