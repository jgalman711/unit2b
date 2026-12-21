class_name KillerSenses
extends Node3D
## Debug builds, F8 (main.gd): what the killer sees and hears, drawn on the
## floor through everything, that night, while the hunt is on.
##
## - His sight: the cone (or all round, with the flashlight on), cut off by
##   walls at his eye height; red while he sees the player.
## - The circle within which he notices the player whichever way he faces.
## - What he hears: answering the police within the inner ring (`answer_noise`),
##   the dispatcher asking "Hello?" within the outer one (`hello_noise`).
##   Hearing goes through walls.
## - Each noise, a ring of its reach where it was made, fading.
## - His state, above his head.

const FLOOR := 0.04
const RAYS_PER_DEGREE := 0.6
const RING_SEGMENTS := 64
const NOISE_SHOWN := 2.0

const SIGHT := Color(1.0, 1.0, 0.85, 0.16)
const SEEING := Color(1.0, 0.15, 0.1, 0.35)
const TOUCH := Color(1.0, 0.4, 0.3, 0.8)
const WHISPER := Color(1.0, 0.85, 0.2, 0.85)
const LOUD := Color(1.0, 0.5, 0.1, 0.85)
const NOISE := Color(0.4, 0.8, 1.0, 1.0)

var _mesh := ImmediateMesh.new()
var _state := Label3D.new()
## [where, radius, seconds left]
var _noises: Array = []


func _ready() -> void:
	top_level = true
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.no_depth_test = true
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.render_priority = 10
	var shown := MeshInstance3D.new()
	shown.mesh = _mesh
	shown.material_override = material
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shown)
	_state.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_state.no_depth_test = true
	_state.font_size = 48
	_state.pixel_size = 0.004
	_state.outline_size = 12
	add_child(_state)
	Events.noise_made.connect(func(at: Vector3, radius: float) -> void: _noises.append([at, radius, NOISE_SHOWN]))


func _process(delta: float) -> void:
	_mesh.clear_surfaces()
	var hunt := get_tree().get_first_node_in_group(Hunt.GROUP) as Hunt
	var on := visible and hunt != null and hunt.killer() != null and hunt.player() != null and GameState.timeline == GameState.Timeline.PAST
	_state.visible = on
	if not on:
		return
	if not get_tree().paused:
		for noise: Array in _noises:
			noise[2] -= delta
		_noises = _noises.filter(func(noise: Array) -> bool: return noise[2] > 0.0)
	var killer := hunt.killer()
	_draw_sight(hunt, killer)
	var at := killer.global_position
	var call := hunt.get_node("PoliceCall") as PoliceCall
	_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_ring(at, hunt.data.touch_distance, TOUCH)
	_ring(at, call.data.answer_noise, WHISPER)
	_ring(at, call.data.hello_noise, LOUD)
	for noise: Array in _noises:
		var colour := NOISE
		colour.a = noise[2] / NOISE_SHOWN
		_ring(noise[0], noise[1], colour)
		_ring(noise[0], 0.25, colour)
	_mesh.surface_end()
	_state.global_position = at + Vector3.UP * 2.3
	_state.text = Hunt.State.keys()[hunt.state()]
	_state.modulate = SEEING.lightened(0.3) if hunt.is_seeing() else Color.WHITE
	_state.modulate.a = 1.0


## A fan of rays at his eye height, each stopped by the first wall.
func _draw_sight(hunt: Hunt, killer: Killer) -> void:
	var all_round := hunt.player().is_flashlight_on()
	var angle := hunt.data.light_sight_angle if all_round else hunt.data.sight_angle
	var eyes := killer.eyes()
	var forward := -killer.global_basis.z
	var facing := atan2(forward.x, forward.z)
	var rays := maxi(8, int(angle * RAYS_PER_DEGREE))
	var space := killer.get_world_3d().direct_space_state
	var ends: Array[Vector3] = []
	for i in rays + 1:
		var a := facing + deg_to_rad(-angle / 2.0 + angle * i / rays)
		var to := eyes + Vector3(sin(a), 0.0, cos(a)) * hunt.data.sight_distance
		var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eyes, to, Player.WORLD_LAYER))
		ends.append(hit.position if not hit.is_empty() else to)
	var colour := SEEING if hunt.is_seeing() else SIGHT
	var centre := Vector3(eyes.x, FLOOR, eyes.z)
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rays:
		for point: Vector3 in [centre, ends[i], ends[i + 1]]:
			_mesh.surface_set_color(colour)
			_mesh.surface_add_vertex(Vector3(point.x, FLOOR, point.z))
	_mesh.surface_end()


func _ring(at: Vector3, radius: float, colour: Color) -> void:
	for i in RING_SEGMENTS:
		for j: int in [i, i + 1]:
			var a := TAU * j / RING_SEGMENTS
			_mesh.surface_set_color(colour)
			_mesh.surface_add_vertex(Vector3(at.x + cos(a) * radius, FLOOR, at.z + sin(a) * radius))
