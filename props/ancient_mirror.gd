class_name AncientMirror
extends LabelledProp
## The mirror on the bedroom dresser, where he left it. He pays it no attention
## until the letter has told him about it (flag "letter_read"). Once he takes it
## he carries it in both timelines, and uses it with a key (see player.gd).

const LETTER_FLAG := "letter_read"
const TAKEN_FLAG := "mirror_taken"


func get_prompt() -> String:
	return "Take the mirror" if not _is_silent() and GameState.get_flag(LETTER_FLAG, false) else ""


func interact(_player: Node) -> void:
	if get_prompt() != "":
		GameState.set_flag_in_both(TAKEN_FLAG, true)
