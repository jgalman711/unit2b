class_name AncientMirror
extends LabelledProp
## The mirror, hidden behind the false back of the bedroom wardrobe in both
## timelines. In the present it means nothing to him until he has read the
## letter (flag "letter_read"). He has to find it once in each timeline; from
## then on he uses it with a key (see player.gd).

const LETTER_FLAG := "letter_read"
const TAKEN_FLAG := "mirror_taken"


func get_prompt() -> String:
	if _is_silent():
		return ""
	if GameState.timeline == GameState.Timeline.PRESENT and not GameState.get_flag(LETTER_FLAG, false):
		return ""
	return "Take the mirror"


func interact(_player: Node) -> void:
	if get_prompt() != "":
		GameState.set_flag(TAKEN_FLAG, true)
