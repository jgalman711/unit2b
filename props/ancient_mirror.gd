class_name AncientMirror
extends LabelledProp
## The mirror, hidden behind the false back of the bedroom wardrobe in both
## timelines. He can take it as soon as he finds it, phone or not, once in each
## timeline; from then on he uses it with a key (see player.gd).

const TAKEN_FLAG := "mirror_taken"
## He has found it on that night: he can ask his wife about it.
const FOUND := "mirror_found_known"


func get_prompt() -> String:
	return "" if _is_silent() else "Take the mirror"


func interact(_player: Node) -> void:
	if get_prompt() != "":
		GameState.set_flag(TAKEN_FLAG, true)
		if GameState.timeline == GameState.Timeline.PAST:
			GameState.learn(FOUND)
