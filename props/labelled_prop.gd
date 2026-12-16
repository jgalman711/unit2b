class_name LabelledProp
extends StaticBody3D
## Graybox stand-in for an interactable. Interacting shows its message.
## Replaced by the real prop in the milestone named in the message.
##
## During the intro (flag "intro_playing") it has no label, prompt or message.

const SILENT_FLAG := "intro_playing"

@export var label := ""
@export_multiline var message := ""
## Gone (not drawn, not solid) while this GameState flag is true. Empty = never.
@export var gone_flag := ""


func _ready() -> void:
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	if gone_flag != "":
		_set_gone(GameState.get_flag(gone_flag, false))
	child_entered_tree.connect(_on_child_added)
	Events.flag_changed.connect(_on_flag_changed)


func get_prompt() -> String:
	return "" if _is_silent() else label


func interact(_player: Node) -> void:
	if _is_silent():
		return
	Events.message_shown.emit(message if message != "" else label)


func _is_silent() -> bool:
	return GameState.get_flag(SILENT_FLAG, false)


func _set_gone(gone: bool) -> void:
	visible = not gone
	process_mode = Node.PROCESS_MODE_DISABLED if gone else Node.PROCESS_MODE_INHERIT


func _on_child_added(child: Node) -> void:
	if child is Label3D:
		child.visible = not _is_silent()


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == gone_flag:
		_set_gone(bool(value))
	elif flag_name == SILENT_FLAG:
		for child in get_children():
			if child is Label3D:
				child.visible = not bool(value)
