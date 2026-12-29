@tool
extends Node3D
## Builds the graybox condo from condo_layout.gd when the scene loads, in the
## editor and in game. Generated nodes are not saved into the scene; change
## the layout data, not the nodes.
##
## Colour code: grey = structure, blue = interactable, yellow = hiding spot,
## red = killer entry.

const Layout := preload("res://scenes/condo/condo_layout.gd")
const DoorScript := preload("res://props/door.gd")
const SliderScript := preload("res://props/slider_door.gd")
const EntryWindowScript := preload("res://props/entry_window.gd")
const LatchScript := preload("res://props/window_latch.gd")
const PropScript := preload("res://props/labelled_prop.gd")
const PeepholeScript := preload("res://props/peephole.gd")
const HideSpotScript := preload("res://props/hide_spot.gd")
const LightSwitchScene := preload("res://props/light_switch.tscn")
const CeilingHatchScript := preload("res://props/ceiling_hatch.gd")

const LAYER_WORLD := 1
const LAYER_INTERACT := 2

## The balcony window's latch, above the floor.
const LATCH_HEIGHT := 1.05

const COLOURS := {
	"wall": Color(0.72, 0.72, 0.70),
	"ceiling": Color(0.6, 0.6, 0.6),
	"floor_a": Color(0.36, 0.36, 0.38),
	"floor_b": Color(0.30, 0.30, 0.32),
	"balcony": Color(0.26, 0.27, 0.28),
	"structure": Color(0.52, 0.52, 0.52),
	"door": Color(0.42, 0.40, 0.38),
	"interact": Color(0.22, 0.42, 0.95),
	"hide": Color(0.95, 0.78, 0.12),
	"entry": Color(0.88, 0.12, 0.12),
	"scrape": Color(0.1, 0.09, 0.08),
	"ritual": Color(0.45, 0.04, 0.04),
	"glass": Color(0.55, 0.75, 0.85, 0.25),
	"shard": Color(0.82, 0.94, 1.0, 0.7),
	"railing": Color(0.35, 0.35, 0.36),
	"fire_door": Color(0.45, 0.47, 0.46),
	"steel": Color(0.58, 0.59, 0.61),
	"sign_box": Color(0.08, 0.08, 0.08),
	"hole": Color(0.01, 0.01, 0.01),
	"dust": Color(0.33, 0.3, 0.26, 0.75),
}
## The corridor's lights: whiter than the unit's.
const CORRIDOR_LIGHT_COLOUR := Color(0.92, 0.95, 1.0)

## Megascans surfaces (assets/materials/, mapped in world space, 2 m a repeat)
## worn instead of a graybox colour (M7, user 2026-12-26). Floors by room.
const SURFACES := {
	"wall": "res://assets/materials/painted_wall_plaster.tres",
	"ceiling": "res://assets/materials/wall_plaster.tres",
	"balcony": "res://assets/materials/concrete_pavement.tres",
}
const FLOOR_SURFACES := {
	"Nursery": "res://assets/materials/clean_wood_planks.tres",
	"Bathroom": "res://assets/materials/white_ceramic_tiles.tres",
	"Kitchen": "res://assets/materials/white_ceramic_tiles.tres",
	"Master bedroom": "res://assets/materials/clean_wood_planks.tres",
	"Hallway": "res://assets/materials/clean_wood_planks.tres",
	"Foyer": "res://assets/materials/clean_wood_planks.tres",
	"Living and dining": "res://assets/materials/clean_wood_planks.tres",
	"Corridor": "res://assets/materials/dusty_concrete_floor.tres",
	"Building corridor": "res://assets/materials/dusty_concrete_floor.tres",
	"Lift lobby": "res://assets/materials/dusty_concrete_floor.tres",
}
## The doors' slabs wear Megascans' Panelled Door on both faces (its knob on
## the latch side from each).
const DOOR_FACE := "res://assets/materials/panelled_door.tres"
const DOOR_BACK := "res://assets/materials/panelled_door_back.tres"

var _materials := {}


func _ready() -> void:
	_build_floors()
	_build_walls()
	_build_ceiling()
	_build_balcony()
	_build_openings()
	_build_wardrobe_panel()
	_build_corridor_doors()
	_build_ceiling_hatch()
	_build_furniture()
	_build_markers()
	_build_lights()


# --- Builders -----------------------------------------------------------------

func _build_floors() -> void:
	for i in Layout.ROOMS.size():
		var r: Array = Layout.ROOMS[i]
		var colour: String = FLOOR_SURFACES.get(r[0], "floor_a" if i % 2 == 0 else "floor_b")
		_box("Floor " + r[0], _rect_centre(r[1], r[2], r[3], r[4], -0.1, 0.1),
				Vector3(r[3], 0.1, r[4]), colour, LAYER_WORLD)
	for l in Layout.ROOM_LABELS:
		var label := _label(l[0], Vector3(l[1], 0.01, l[2]), 64, Color(1, 1, 1, 0.35))
		label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		label.rotation.x = -PI / 2


func _build_walls() -> void:
	var t := Layout.WALL_THICKNESS
	for w in Layout.WALLS:
		var horizontal: bool = is_equal_approx(w[1], w[3])
		var fixed: float = w[1] if horizontal else w[0]
		var s0: float = (w[0] if horizontal else w[1]) - t / 2.0
		var s1: float = (w[2] if horizontal else w[3]) + t / 2.0
		var cuts: Array = []
		for o in Layout.OPENINGS:
			var o_horizontal: bool = is_equal_approx(o[2], o[4])
			if o_horizontal != horizontal:
				continue
			if not is_equal_approx(o[2] if horizontal else o[1], fixed):
				continue
			var c0: float = minf(o[1], o[3]) if horizontal else minf(o[2], o[4])
			var c1: float = maxf(o[1], o[3]) if horizontal else maxf(o[2], o[4])
			if c0 < s0 or c1 > s1:
				continue
			cuts.append([c0, c1, Layout.opening_top(o[5])])
		cuts.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var cursor := s0
		for c in cuts:
			if c[0] > cursor:
				_wall_piece(horizontal, fixed, cursor, c[0], 0.0, Layout.WALL_HEIGHT)
			_wall_piece(horizontal, fixed, c[0], c[1], c[2], Layout.WALL_HEIGHT)
			cursor = c[1]
		if s1 > cursor:
			_wall_piece(horizontal, fixed, cursor, s1, 0.0, Layout.WALL_HEIGHT)


func _wall_piece(horizontal: bool, fixed: float, s0: float, s1: float, y0: float, y1: float) -> void:
	var t := Layout.WALL_THICKNESS
	var along := (s0 + s1) / 2.0
	var cy := (y0 + y1) / 2.0
	var centre := Vector3(along, cy, fixed) if horizontal else Vector3(fixed, cy, along)
	var size := Vector3(s1 - s0, y1 - y0, t) if horizontal else Vector3(t, y1 - y0, s1 - s0)
	_box("Wall", centre, size, "wall", LAYER_WORLD)


func _build_ceiling() -> void:
	var ceiling := _box("Ceiling", Vector3(6.0, Layout.WALL_HEIGHT + 0.05, 4.5),
			Vector3(12.15, 0.1, 9.15), "ceiling", LAYER_WORLD)
	# Hidden in the editor so the layout can be seen from above.
	ceiling.visible = not Engine.is_editor_hint()
	# The corridor's: each over its room and the walls round it, none overlapping
	# another (the short piece starts past the unit's ceiling and the building
	# corridor's, the lift lobby at the building corridor's).
	var t := Layout.WALL_THICKNESS / 2.0
	for r in Layout.ROOMS:
		if not r[0] in Layout.CORRIDOR_ROOMS:
			continue
		var x0: float = r[1] - t
		var x1: float = r[1] + r[3] + t
		var z0: float = r[2] - t
		var z1: float = r[2] + r[4] + t
		if r[0] == "Corridor":
			x0 = r[1] + t
			z0 = r[2] + t
		elif r[0] == "Lift lobby":
			x1 = r[1] + r[3] - t
		var piece := _box(r[0] + " ceiling", Vector3((x0 + x1) / 2.0, Layout.WALL_HEIGHT + 0.05, (z0 + z1) / 2.0),
				Vector3(x1 - x0, 0.1, z1 - z0), "ceiling", LAYER_WORLD)
		piece.visible = ceiling.visible


func _build_balcony() -> void:
	var b: Array = Layout.BALCONY
	_box("Balcony floor", _rect_centre(b[0], b[1], b[2], b[3], -0.1, 0.1),
			Vector3(b[2], 0.1, b[3]), "balcony", LAYER_WORLD)
	var x1: float = b[0] + b[2]
	var y0: float = b[1]
	var y1: float = b[1] + b[3]
	var h := Layout.RAILING_HEIGHT
	_box("Railing", Vector3(x1, h / 2.0, (y0 + y1) / 2.0), Vector3(0.05, h, b[3]), "railing", LAYER_WORLD)
	_box("Railing", Vector3(b[0] + b[2] / 2.0, h / 2.0, y0), Vector3(b[2], h, 0.05), "railing", LAYER_WORLD)
	_box("Railing", Vector3(b[0] + b[2] / 2.0, h / 2.0, y1), Vector3(b[2], h, 0.05), "railing", LAYER_WORLD)


func _build_openings() -> void:
	for o in Layout.OPENINGS:
		match o[5]:
			"door", "front":
				_build_door(o)
			"slider":
				_build_slider(o)


func _build_door(o: Array) -> void:
	var width: float = o[3] - o[1]
	var height := Layout.opening_top(o[5]) - 0.05
	var door := Node3D.new()
	door.name = o[0]
	door.position = Vector3(o[1], 0.0, o[2])
	door.set_script(DoorScript)
	door.set("door_id", o[0])
	door.set("label", o[6])
	door.set("unlock_flag", o[7])
	door.set("width", width)
	door.set("present_ajar_flag", Layout.PRESENT_AJAR.get(o[0], ""))
	door.set("past_open_known", Layout.PAST_OPEN.get(o[0], ""))
	door.set("key_flag", Layout.KEY_DOORS.get(o[0], ""))
	if o[5] == "front":
		door.set("usable_flag", "front_door_usable")
		door.set("refuse_message", "I can't leave yet.")
		door.set("lock_flag", Door.FRONT_LOCKED_FLAG)
		# Out into the corridor, so it never swings into the player leaving.
		door.set("open_angle_deg", -90.0)
	var body := AnimatableBody3D.new()
	body.collision_layer = LAYER_WORLD | LAYER_INTERACT
	body.collision_mask = 0
	door.add_child(body)
	var size := Vector3(width - 0.02, height, 0.05)
	_attach_box(body, Vector3(width / 2.0, height / 2.0, 0.0), size, "door")
	for back in [false, true]:
		var face := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(size.x, size.y)
		quad.material = load(DOOR_BACK if back else DOOR_FACE)
		face.mesh = quad
		face.position = Vector3(width / 2.0, height / 2.0, (-1.0 if back else 1.0) * (size.z / 2.0 + 0.001))
		face.rotation.y = PI if back else 0.0
		body.add_child(face)
	if o[5] == "front":
		_build_peephole(body, width)
		_plate(Layout.OUR_NUMBER, Vector3(width / 2.0, 1.68, size.z / 2.0 + 0.004), body)
	# Added last: the door script's _ready expects its children to exist.
	add_child(door)


## A small lens on the inside of the front door; its camera looks out into the
## corridor (props/peephole.gd). Part of the slab, so it swings with it.
func _build_peephole(slab: Node3D, width: float) -> void:
	var peephole := StaticBody3D.new()
	peephole.name = "Peephole"
	# Inside the unit is -z of the door.
	peephole.position = Vector3(width / 2.0, Layout.PEEPHOLE_HEIGHT, -0.04)
	peephole.collision_layer = LAYER_INTERACT
	peephole.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	# Small, and just under his eye line: looking straight at the door finds the door.
	box.size = Vector3(0.06, 0.06, 0.04)
	shape.shape = box
	peephole.add_child(shape)
	var lens := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.012
	disc.bottom_radius = 0.016
	disc.height = 0.02
	disc.material = _material("interact")
	lens.mesh = disc
	lens.rotation.x = PI / 2.0
	peephole.add_child(lens)
	var camera := Camera3D.new()
	camera.name = "Camera"
	# Just outside the door, looking out (+z).
	camera.position = Vector3(0.0, 0.0, 0.1)
	camera.rotation.y = PI
	camera.fov = 110.0
	camera.near = 0.02
	peephole.add_child(camera)
	peephole.set_script(PeepholeScript)
	slab.add_child(peephole)


func _build_slider(o: Array) -> void:
	var span: float = o[4] - o[2]
	var height := Layout.opening_top("slider") - 0.05
	var half := span / 2.0
	var slider := Node3D.new()
	slider.name = o[0]
	slider.position = Vector3(o[1], 0.0, o[2])
	slider.set_script(EntryWindowScript)
	slider.set("door_id", o[0])
	slider.set("label", o[6])
	# The sliding panel covers the half that opens and slides over the other.
	var open_far: bool = Layout.SLIDERS_OPEN_FAR.has(o[0])
	var near_z := half / 2.0
	var far_z := span - half / 2.0
	slider.set("slide_distance", -(half - 0.1) if open_far else half - 0.1)
	# Fixed panel on the outer side.
	var fixed := StaticBody3D.new()
	fixed.name = "Fixed"
	fixed.collision_layer = LAYER_WORLD | LAYER_INTERACT
	slider.add_child(fixed)
	_attach_box(fixed, Vector3(0.03, height / 2.0, near_z if open_far else far_z),
			Vector3(0.03, height, half + 0.05), "glass")
	# Sliding panel on the inner side.
	var panel := AnimatableBody3D.new()
	panel.name = "Panel"
	panel.collision_layer = LAYER_WORLD | LAYER_INTERACT
	panel.collision_mask = 0
	panel.position = Vector3(-0.03, 0.0, far_z if open_far else near_z)
	slider.add_child(panel)
	_attach_box(panel, Vector3(0.0, height / 2.0, 0.0), Vector3(0.03, height, half + 0.05), "glass")
	_build_latch(slider, panel, half + 0.05, 1.0 if open_far else -1.0)
	if o[0] == EntryWindowScript.LIVING:
		_build_break(slider, panel, half + 0.05, height)
	# Added last: the slider script's _ready looks up its "Panel" child.
	add_child(slider)


## A window's latch, at the edge of the sliding panel that closes: -1 near, 1 far.
func _build_latch(window: Node3D, panel: Node3D, width: float, edge: float) -> void:
	var latch := StaticBody3D.new()
	latch.name = "Latch"
	latch.collision_layer = LAYER_INTERACT
	latch.collision_mask = 0
	latch.position = Vector3(-0.035, LATCH_HEIGHT, edge * (width / 2.0 - 0.09))
	latch.set_script(LatchScript)
	latch.set("window", window)
	_attach_box(latch, Vector3.ZERO, Vector3(0.04, 0.2, 0.06), "interact")
	(latch.get_child(1).shape as BoxShape3D).size = Vector3(0.08, 0.4, 0.2)  # easier to aim at
	panel.get_child(0).name = "Pane"
	panel.add_child(latch)


## The glass once the killer has broken it by the latch: a hole big enough for a
## hand, and what fell out of it on the floor inside. Local to the panel, whose
## -x side is the room and whose near edge (-z) closes.
func _build_break(window: Node3D, panel: Node3D, width: float, height: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2  # the same break every time
	var broken := Node3D.new()
	broken.name = "Broken"
	broken.visible = false
	panel.add_child(broken)
	var hole := Vector3(0.0, LATCH_HEIGHT, -width / 2.0 + 0.32)
	var half := 0.15
	var left := width / 2.0 + hole.z - half
	var right := width / 2.0 - hole.z - half
	for piece: Array in [
		[hole.y - half, width, 0.0, 0.0],
		[height - hole.y - half, width, hole.y + half, 0.0],
		[half * 2.0, left, hole.y - half, -(width - left) / 2.0],
		[half * 2.0, right, hole.y - half, (width - right) / 2.0],
	]:
		var glass := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.03, piece[0], piece[1])
		box.material = _material("glass")
		glass.mesh = box
		glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		glass.position = Vector3(0.0, piece[2] + piece[0] / 2.0, piece[3])
		broken.add_child(glass)
	for i in 14:
		var angle := TAU * i / 14.0 + rng.randf_range(-0.12, 0.12)
		var out := Vector3(0.0, cos(angle), sin(angle))
		_shard(broken, Vector3(0.1, rng.randf_range(0.04, 0.11), 0.01), hole + out * 0.2, angle + PI)
		if i % 2 == 0 and out.z > -0.3:  # not past the edge of the glass
			_shard(broken, Vector3(0.014, rng.randf_range(0.15, 0.55), 0.034), hole + out * 0.18, angle)

	var shards := Node3D.new()
	shards.name = "Shards"
	shards.visible = false
	shards.position = Vector3(panel.position.x, 0.012, panel.position.z + hole.z)
	window.add_child(shards)
	for i in 16:
		var shard := _shard(shards, Vector3(rng.randf_range(0.03, 0.1), rng.randf_range(0.04, 0.14), 0.008), Vector3.ZERO, 0.0)
		shard.rotation = Vector3(PI / 2.0, rng.randf_range(0.0, TAU), 0.0)
		shard.position = Vector3(-rng.randf_range(0.06, 0.55), 0.0, rng.randf_range(-0.25, 0.35))


## A triangle of glass in the plane of the window, standing on `at` and pointing
## `angle` away from up, toward +z.
func _shard(parent: Node3D, size: Vector3, at: Vector3, angle: float) -> MeshInstance3D:
	var shard := MeshInstance3D.new()
	var mesh := PrismMesh.new()
	mesh.size = size
	mesh.material = _material("shard")
	shard.mesh = mesh
	shard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shard.basis = Basis(Vector3.RIGHT, angle) * Basis(Vector3.UP, PI / 2.0)
	shard.position = at + shard.basis.y * size.y / 2.0
	parent.add_child(shard)
	return shard


## The false back of the bedroom wardrobe. The scrapes on the floor are the only
## thing that gives it away.
func _build_wardrobe_panel() -> void:
	var p: Array = Layout.WARDROBE_PANEL
	var half: float = (p[1] - p[0]) / 2.0
	var size := Vector3(0.03, Layout.WALL_HEIGHT - 0.02, half + 0.03)
	var slider := Node3D.new()
	slider.name = "wardrobe_panel"
	slider.position = Vector3(p[0], 0.0, p[2])
	slider.rotation.y = PI / 2.0  # its local z runs along x
	slider.set_script(SliderScript)
	slider.set("door_id", "wardrobe_panel")
	slider.set("label", "Loose panel")
	slider.set("slide_distance", -half)
	slider.set("quiet_in_intro", true)
	var fixed := StaticBody3D.new()
	fixed.name = "Fixed"
	fixed.collision_layer = LAYER_WORLD
	slider.add_child(fixed)
	_attach_box(fixed, Vector3(0.02, size.y / 2.0, half / 2.0), size, "wall")
	var panel := AnimatableBody3D.new()
	panel.name = "Panel"
	panel.collision_layer = LAYER_WORLD | LAYER_INTERACT
	panel.collision_mask = 0
	panel.position = Vector3(-0.02, 0.0, half * 1.5)
	slider.add_child(panel)
	_attach_box(panel, Vector3(0.0, size.y / 2.0, 0.0), size, "wall")
	# Added last: the slider script's _ready looks up its "Panel" child.
	add_child(slider)
	for i in 3:
		var scrape := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(half * (0.9 - 0.2 * i), 0.002, 0.008)
		mesh.material = _material("scrape")
		scrape.mesh = mesh
		scrape.position = Vector3(p[0] + half * 0.95, 0.002, p[2] + 0.07 + 0.035 * i)
		add_child(scrape)


func _build_furniture() -> void:
	for f in Layout.FURNITURE:
		var r: Array = f["rect"]
		if f.has("scene"):
			var piece: Node3D = load(f["scene"]).instantiate()
			piece.name = f["name"]
			piece.position = _rect_centre(r[0], r[1], r[2], r[3], 0.0, 0.0)
			piece.rotation.y = deg_to_rad(f.get("yaw", 0.0))
			add_child(piece)
			continue
		var base: float = f.get("base", 0.0)
		var h: float = f["h"]
		var kind: String = f["kind"]
		var centre := _rect_centre(r[0], r[1], r[2], r[3], base, h)
		var size := Vector3(r[2], h, r[3])
		if kind == "structure":
			_box(f["name"], centre, size, kind, LAYER_WORLD)
			_label(f["name"], centre + Vector3(0, h / 2.0 + 0.15, 0), 24, Color(1, 1, 1, 0.6))
		else:
			var prop := _prop(f["name"], f.get("msg", ""), centre, size, kind, LAYER_WORLD | LAYER_INTERACT,
					f.get("gone_flag", ""), [],
					load(f["script"]) if f.has("script") else _script_for(f["name"]), _hiding(f["name"]))
			# A child of its prop, so it is hidden with it.
			_label(f["name"], Vector3(0, h / 2.0 + 0.2, 0), 32, COLOURS[kind].lightened(0.3), prop)
	var rc: Array = Layout.RITUAL_CIRCLE
	var circle := MeshInstance3D.new()
	circle.name = "Ritual circle"
	var disc := CylinderMesh.new()
	disc.top_radius = rc[2]
	disc.bottom_radius = rc[2]
	disc.height = 0.01
	disc.material = _material("ritual")
	circle.mesh = disc
	circle.position = Vector3(rc[0], 0.006, rc[1])
	add_child(circle)
	_label("Ritual circle", Vector3(rc[0], 0.4, rc[1]), 24, COLOURS["entry"].lightened(0.3))


func _build_markers() -> void:
	for m in Layout.MARKERS:
		var centre := Vector3(m[1], 0.025, m[2])
		# Interact layer only, so markers never block movement.
		var marker := _prop(m[0], m[4], centre, Vector3(0.5, 0.05, 0.5), m[3], LAYER_INTERACT,
				"", [], _script_for(m[0]), _hiding(m[0]))
		_label(m[0], Vector3(0, 0.5, 0), 28, COLOURS[m[3]].lightened(0.3), marker)


func _build_lights() -> void:
	var lights: Array[Light3D] = []
	for l in Layout.LIGHTS:
		var light := _ceiling_light(l)
		light.add_to_group("house_lights")
		lights.append(light)
	for at: Array in Layout.CORRIDOR_LIGHTS:
		var light := _ceiling_light(at)
		light.name = "Corridor light"
		light.light_color = CORRIDOR_LIGHT_COLOUR
		light.shadow_enabled = at[2]
	var yaws := {"s": 0.0, "e": 90.0, "n": 180.0, "w": -90.0}
	for w in Layout.LIGHT_SWITCHES:
		var switch: Node3D = LightSwitchScene.instantiate()
		switch.name = "Switch " + w[0]
		switch.position = Vector3(w[1], Layout.SWITCH_HEIGHT, w[2])
		switch.rotation.y = deg_to_rad(yaws[w[3]])
		switch.set("what", w[0])
		if not Engine.is_editor_hint():  # its script does not run in the editor
			for i: int in w[4]:
				switch.get("lights").append(lights[i])
		add_child(switch)


## The corridor's doors that are not ours: slabs on the wall that never open,
## each with its number; the fire exits with a lit EXIT over them, the lifts
## with the floor's number (Layout.CORRIDOR_DOORS).
func _build_corridor_doors() -> void:
	var yaws := {"s": 0.0, "e": 90.0, "n": 180.0, "w": -90.0}
	var t := Layout.WALL_THICKNESS / 2.0
	for d in Layout.CORRIDOR_DOORS:
		var door := StaticBody3D.new()
		door.name = d[0] if d[4] == "unit" else "%s %d" % [d[0], get_child_count()]
		door.collision_layer = LAYER_WORLD
		door.collision_mask = 0
		door.rotation.y = deg_to_rad(yaws[d[3]])
		# Local +z is the corridor side of the wall.
		door.position = Vector3(d[1], 0.0, d[2]) + door.basis.z * t
		add_child(door)
		match d[4]:
			"unit":
				_attach_box(door, Vector3(0.0, 1.05, 0.025), Vector3(0.9, 2.1, 0.05), "door")
				var face := MeshInstance3D.new()
				var quad := QuadMesh.new()
				quad.size = Vector2(0.9, 2.1)
				quad.material = load(DOOR_FACE)
				face.mesh = quad
				face.position = Vector3(0.0, 1.05, 0.051)
				door.add_child(face)
				_plate(d[0], Vector3(0.0, 1.68, 0.055), door)
			"exit":
				_attach_box(door, Vector3(0.0, 1.05, 0.03), Vector3(1.0, 2.1, 0.06), "fire_door")
				_attach_box(door, Vector3(0.0, 1.0, 0.075), Vector3(0.8, 0.05, 0.05), "steel")
				var sign := _sign("EXIT", Vector3(0.0, 2.35, 0.02), door, Color(0.2, 1.0, 0.45), 56)
				_attach_box(door, Vector3(0.0, 2.35, 0.0), Vector3(0.42, 0.18, 0.03), "sign_box")
				sign.position.z = 0.017
			"lift":
				_attach_box(door, Vector3(0.0, 1.05, 0.02), Vector3(1.1, 2.1, 0.04), "steel")
				_attach_box(door, Vector3(0.0, 1.05, 0.041), Vector3(0.015, 2.1, 0.002), "sign_box")
				_attach_box(door, Vector3(0.0, 2.35, 0.0), Vector3(0.3, 0.16, 0.03), "sign_box")
				_sign(Layout.FLOOR_NUMBER, Vector3(0.0, 2.35, 0.017), door, Color(1.0, 0.45, 0.1), 48)
	# The lobby wall between the lifts: the call button and the floor's number.
	var lobby: Array = Layout.CORRIDOR_DOORS.filter(func(d: Array) -> bool: return d[4] == "lift")
	if lobby.size() >= 2:
		var x: float = lobby[0][1] + t
		var z: float = (lobby[0][2] + lobby[1][2]) / 2.0
		_box("Lift call button", Vector3(x + 0.01, 1.1, z), Vector3(0.02, 0.18, 0.09), "steel", LAYER_WORLD)
		var number := _sign(Layout.FLOOR_NUMBER, Vector3(x + 0.01, 1.75, z), self, Color(0.22, 0.22, 0.24), 160)
		number.rotation.y = PI / 2.0
		number.shaded = true


## The bathroom's ceiling panel (props/ceiling_hatch.gd): the panel in its
## frame, its four screws, the dark hole it leaves when pushed up, and what the
## killer left coming down (dust under it, a shoe print on the toilet lid).
## Interact layer only: it blocks nothing.
func _build_ceiling_hatch() -> void:
	var h: Array = Layout.CEILING_HATCH
	var side: float = h[2]
	var hatch := StaticBody3D.new()
	hatch.name = "Ceiling hatch"
	hatch.position = Vector3(h[0], Layout.WALL_HEIGHT, h[1])
	hatch.collision_layer = LAYER_INTERACT
	hatch.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(side, 0.04, side)
	shape.shape = box
	shape.position.y = -0.02
	hatch.add_child(shape)
	var panel := Node3D.new()
	panel.name = "Panel"
	hatch.add_child(panel)
	_visual_box(panel, Vector3(0.0, -0.012, 0.0), Vector3(side - 0.02, 0.02, side - 0.02), "ceiling")
	for edge in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var along_x: bool = edge.x == 0.0
		_visual_box(hatch, edge * (side / 2.0) + Vector3(0, -0.006, 0),
				Vector3(side + 0.04 if along_x else 0.03, 0.012, 0.03 if along_x else side + 0.04), "structure")
	var hole := Node3D.new()
	hole.name = "Hole"
	hatch.add_child(hole)
	_visual_box(hole, Vector3(0.0, -0.004, 0.0), Vector3(side - 0.02, 0.004, side - 0.02), "hole")
	var screws := Node3D.new()
	screws.name = "Screws"
	hatch.add_child(screws)
	var inset := side / 2.0 - 0.05
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var screw := MeshInstance3D.new()
		var head := CylinderMesh.new()
		head.top_radius = 0.009
		head.bottom_radius = 0.009
		head.height = 0.012
		head.material = _material("steel")
		screw.mesh = head
		screw.position = Vector3(corner.x * inset, CeilingHatchScript.SCREW_LOOSE_Y, corner.y * inset)
		screws.add_child(screw)
	var traces := Node3D.new()
	traces.name = "Traces"
	hatch.add_child(traces)
	var floor_y := -Layout.WALL_HEIGHT + 0.002
	_visual_box(traces, Vector3(0.05, floor_y, 0.05), Vector3(0.55, 0.002, 0.45), "dust")
	for bit in [Vector3(-0.2, 0, 0.25), Vector3(0.3, 0, -0.1), Vector3(0.15, 0, 0.32)]:
		_visual_box(traces, bit + Vector3(0, floor_y + 0.004, 0), Vector3(0.03, 0.008, 0.025), "dust")
	# On the toilet lid (FURNITURE "Toilet", 0.75 high), where he stepped down.
	var toilet := Vector3(3.85, 0.752, 1.72)
	_visual_box(traces, toilet - hatch.position, Vector3(0.1, 0.002, 0.26), "scrape")
	hatch.set_script(CeilingHatchScript)
	add_child(hatch)


## A box seen, not solid.
func _visual_box(parent: Node3D, at: Vector3, size: Vector3, colour: String) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = _material(colour)
	mesh.mesh = box
	mesh.position = at
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh)


## A door's number plate, flat on its face.
func _plate(text: String, at: Vector3, parent: Node3D) -> void:
	var plate := _sign(text, at, parent, Color(0.78, 0.66, 0.4), 36)
	plate.shaded = true


## Flat text facing +z of its parent (not turning to the camera); lit unless
## made shaded.
func _sign(text: String, at: Vector3, parent: Node3D, colour: Color, font_size: int) -> Label3D:
	var label := _label(text, at, font_size, colour, parent)
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	label.outline_size = 0
	label.pixel_size = 0.0025
	label.double_sided = false
	return label


func _ceiling_light(at: Array) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.name = "Ceiling light"
	light.position = Vector3(at[0], Layout.WALL_HEIGHT - 0.25, at[1])
	light.light_color = Color(1.0, 0.86, 0.68)
	light.light_energy = 1.1
	light.omni_range = 5.5
	light.shadow_enabled = true
	add_child(light)
	return light


# --- Helpers ------------------------------------------------------------------

## Centre of a plan rectangle (x, y, width, depth) lifted from base with height h.
func _rect_centre(x: float, y: float, w: float, d: float, base: float, h: float) -> Vector3:
	return Vector3(x + w / 2.0, base + h / 2.0, y + d / 2.0)


func _box(node_name: String, centre: Vector3, size: Vector3, colour: String, layer: int) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = centre
	body.collision_layer = layer
	body.collision_mask = 0
	add_child(body)
	_attach_box(body, Vector3.ZERO, size, colour)
	return body


func _prop(label: String, message: String, centre: Vector3, size: Vector3, colour: String, layer: int,
		gone_flag := "", parts := [], script: Script = PropScript, setup := {}) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = centre
	body.collision_layer = layer
	body.collision_mask = 0
	body.set_script(script)
	body.set("label", label)
	body.set("message", message)
	body.set("gone_flag", gone_flag)
	# Before it is in the tree: its _ready may use them.
	for key: String in setup:
		body.set(key, setup[key])
	add_child(body)
	if parts.is_empty():
		_attach_box(body, Vector3.ZERO, size, colour)
	for part in parts:
		_attach_box(body, part[0], part[1], colour)
	return body


func _script_for(prop_name: String) -> Script:
	return HideSpotScript if Layout.HIDING.has(prop_name) else PropScript


## What a hiding spot's script needs, from Layout.HIDING; empty = not one.
func _hiding(prop_name: String) -> Dictionary:
	if not Layout.HIDING.has(prop_name):
		return {}
	var h: Dictionary = Layout.HIDING[prop_name]
	var on_floor := func(at: Array) -> Vector3: return Vector3(at[0], 0.0, at[1])
	return {
		"hide_at": on_floor.call(h["at"]), "eye": h["eye"], "look_at": on_floor.call(h["look"]),
		"leave_at": on_floor.call(h["out"]), "hide_prompt": h["prompt"], "needs_flag": h.get("needs", ""),
		"killer_opens": not h.get("safe", false),
	}


func _attach_box(parent: Node3D, offset: Vector3, size: Vector3, colour: String) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	box.material = _material(colour)
	mesh.mesh = box
	if COLOURS.get(colour, Color.WHITE).a < 1.0:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # moonlight comes through glass
	mesh.position = offset
	parent.add_child(mesh)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	shape.position = offset
	parent.add_child(shape)


func _label(text: String, pos: Vector3, font_size: int, colour: Color, parent: Node3D = self) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = pos
	label.font_size = font_size
	label.pixel_size = 0.004
	label.outline_size = 8
	label.modulate = colour
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
	return label


## A graybox colour by its key, a surface by its key in SURFACES, or a material
## file by its path.
func _material(key: String) -> BaseMaterial3D:
	if _materials.has(key):
		return _materials[key]
	if key.begins_with("res://") or SURFACES.has(key):
		_materials[key] = load(SURFACES.get(key, key))
		return _materials[key]
	var mat := StandardMaterial3D.new()
	var colour: Color = COLOURS[key]
	mat.albedo_color = colour
	mat.roughness = 0.9
	if colour.a < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_materials[key] = mat
	return mat
