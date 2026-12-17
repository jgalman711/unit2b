class_name Eyelids
extends ColorRect
## His eyes, drawn over the whole screen: black that fades in, or lids that shut
## and open. Used for travelling and for the blackout in the intro.

const LidShader := preload("res://scenes/ui/eyelids.gdshader")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lids := ShaderMaterial.new()
	lids.shader = LidShader
	material = lids
	_set_dark(0.0)
	_set_open(1.0)


## Fades to black with his eyes open.
func darken(seconds: float) -> void:
	var tween := create_tween()
	tween.tween_method(_set_dark, 0.0, 1.0, seconds)
	await tween.finished


## He passes out: his eyes fall shut, he fights it, and they shut for good.
func pass_out(seconds: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_open, 1.0, 0.2, seconds * 0.35)
	tween.tween_method(_set_open, 0.2, 0.55, seconds * 0.25)
	tween.tween_method(_set_open, 0.55, 0.0, seconds * 0.4)
	await tween.finished


## From black: a first blink, then wide open.
func wake(seconds: float) -> void:
	_set_open(0.0)
	_set_dark(0.0)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_open, 0.0, 0.3, seconds * 0.3)
	tween.tween_method(_set_open, 0.3, 0.06, seconds * 0.2)
	tween.tween_method(_set_open, 0.06, 1.0, seconds * 0.5)
	await tween.finished


func _set_dark(amount: float) -> void:
	material.set_shader_parameter("dark", amount)


func _set_open(amount: float) -> void:
	material.set_shader_parameter("open", amount)
