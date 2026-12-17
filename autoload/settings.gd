extends Node
## The player's own settings, from the pause menu's options. Kept in
## user://settings.cfg, apart from the game's progress.

const SECTION := "settings"

var path := "user://settings.cfg"
## Times the normal mouse speed.
var mouse_sensitivity := 1.0
## 0 (silent) to 1.
var volume := 1.0
var fullscreen := false


func _ready() -> void:
	load_file()


func load_file() -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		return
	mouse_sensitivity = clampf(float(file.get_value(SECTION, "mouse_sensitivity", mouse_sensitivity)), 0.2, 3.0)
	volume = clampf(float(file.get_value(SECTION, "volume", volume)), 0.0, 1.0)
	fullscreen = bool(file.get_value(SECTION, "fullscreen", fullscreen))
	_apply_volume()
	if fullscreen:
		_apply_fullscreen()


func save_file() -> void:
	var file := ConfigFile.new()
	file.set_value(SECTION, "mouse_sensitivity", mouse_sensitivity)
	file.set_value(SECTION, "volume", volume)
	file.set_value(SECTION, "fullscreen", fullscreen)
	if file.save(path) != OK:
		push_warning("Could not write %s" % path)


func set_volume(value: float) -> void:
	volume = value
	_apply_volume()


func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply_fullscreen()


func _apply_volume() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))
	AudioServer.set_bus_mute(0, is_zero_approx(volume))


func _apply_fullscreen() -> void:
	DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
