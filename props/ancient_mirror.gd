class_name AncientMirror
extends LabelledProp
## The mirror on the bedroom dresser, where he left it. Looking into it takes
## him to the other timeline. In the present he pays it no attention until the
## letter has told him about it (flag "letter_read").

const LETTER_FLAG := "letter_read"


func get_prompt() -> String:
	if _is_silent():
		return ""
	if GameState.timeline == GameState.Timeline.PRESENT and not GameState.get_flag(LETTER_FLAG, false):
		return ""
	return "Look into the mirror"


func interact(_player: Node) -> void:
	if get_prompt() != "":
		Events.mirror_used.emit()
