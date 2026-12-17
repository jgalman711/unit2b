class_name AncientMirror
extends LabelledProp
## The mirror, hidden behind the false back of the bedroom wardrobe in both
## timelines. He can take it as soon as he finds it, letter or not, once in each
## timeline; from then on he uses it with a key (see player.gd).

const TAKEN_FLAG := "mirror_taken"


func get_prompt() -> String:
	return "" if _is_silent() else "Take the mirror"


func interact(_player: Node) -> void:
	if get_prompt() != "":
		GameState.set_flag(TAKEN_FLAG, true)
