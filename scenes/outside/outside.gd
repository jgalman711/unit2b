@tool
extends Node3D
## Builds the outside from outside_layout.gd when the scene loads, in the editor
## and in game (placeholders, user 2026-12-27). Generated nodes are not saved:
## change the layout data. Everything is merged into a few meshes, one surface
## per colour: "Near" (our floor and the ones above and below, casting shadows)
## and "Far" (the rest, no shadows). Only the divider walls beside our balcony
## collide.

const L := preload("res://scenes/outside/outside_layout.gd")
const Traffic := preload("res://scenes/outside/traffic.gd")
const CityShader := preload("res://scenes/outside/city_windows.gdshader")
const BeaconShader := preload("res://scenes/outside/beacon.gdshader")

var _near := {}
var _far := {}
var _boxes := {}
var _rng := RandomNumberGenerator.new()
## Footprints (Rect2 on x, z) the city keeps off.
var _taken: Array[Rect2] = []


func _ready() -> void:
	_rng.seed = L.SEED
	_build_tower()
	_build_ground()
	_build_street()
	_build_city()
	_commit(_near, "Near", true)
	_commit(_far, "Far", false)
	if not Engine.is_editor_hint():
		var traffic := Traffic.new()
		traffic.name = "Traffic"
		add_child(traffic)


func _build_tower() -> void:
	var z0: float = L.UNITS[0][0]
	var z1: float = L.UNITS[-1][0] + L.UNIT_WIDTH
	var bottom := L.floor_y(1) - L.SLAB
	var top := L.floor_y(L.TOP_FLOOR + 1)
	var out := L.FACE_X + L.WALL / 2.0
	var edge := L.FACE_X + L.BALCONY_DEPTH
	for level in range(1, L.TOP_FLOOR + 1):
		var y := L.floor_y(level)
		var near := absi(level - L.FLOOR) <= 1
		if level == 1:
			_lobby(y, z0, z1)
			continue
		for unit in L.UNITS:
			_unit(unit[0], y, near and absf(unit[0]) <= L.UNIT_WIDTH, unit[1] == L.OURS and level == L.FLOOR)
	# Divider walls between balconies, the tower's corners at the ends; the two
	# beside our balcony cast shadows.
	for i in L.UNITS.size() + 1:
		var z: float = z0 + i * L.UNIT_WIDTH
		var into := _near if z == 0.0 or z == L.UNIT_WIDTH else _far
		_box(into, "divider", Vector3(out, L.floor_y(2) - L.SLAB, z - L.DIVIDER_HALF), Vector3(edge, top, z + L.DIVIDER_HALF))
	for z in [z0, z1]:
		_box(_far, "facade", Vector3(L.TOWER_BACK, bottom, z - 0.3 if z == z0 else z), Vector3(out, top, z if z == z0 else z + 0.3))
	# Its back: windows like the city's towers, never seen from close.
	_box(_far, "city", Vector3(L.TOWER_BACK - 0.3, bottom, z0 - 0.3), Vector3(L.TOWER_BACK, top, z1 + 0.3))
	# Our floor's dividers are solid.
	for z in [0.0, L.UNIT_WIDTH]:
		_solid("Divider north" if z == 0.0 else "Divider south", Vector3(out, -L.SLAB, z - L.DIVIDER_HALF), Vector3(edge, L.STOREY, z + L.DIVIDER_HALF))
	# The roof and its parapet.
	_box(_far, "slab", Vector3(L.TOWER_BACK, top - L.SLAB, z0 - 0.3), Vector3(edge, top, z1 + 0.3))
	_box(_far, "facade", Vector3(edge - 0.15, top, z0 - 0.3), Vector3(edge, top + 1.0, z1 + 0.3))


## One unit's part of the face on one floor: its wall with the two sliders and its
## balcony. Ours only gets what the condo shell does not build.
func _unit(z: float, y: float, near: bool, ours: bool) -> void:
	var into := _near if near else _far
	var x0 := L.FACE_X - L.WALL / 2.0
	var x1 := L.FACE_X + L.WALL / 2.0
	var edge := L.FACE_X + L.BALCONY_DEPTH
	var b0 := z + L.DIVIDER_HALF
	var b1 := z + L.UNIT_WIDTH - L.DIVIDER_HALF
	if ours:
		_box(_near, "facade", Vector3(x0, y - L.SLAB, z), Vector3(x1, y, z + L.UNIT_WIDTH))
		_box(_near, "slab", Vector3(x1, y - L.SLAB, b0), Vector3(edge, y - 0.1, b1))
		return
	var cuts: Array = [z]
	for s in L.SLIDERS:
		cuts.append(z + s[0])
		cuts.append(z + s[1])
	cuts.append(z + L.UNIT_WIDTH)
	for i in range(0, cuts.size(), 2):
		_box(into, "facade", Vector3(x0, y - L.SLAB, cuts[i]), Vector3(x1, y + L.STOREY, cuts[i + 1]))
	for s in L.SLIDERS:
		var a: float = z + s[0]
		var c: float = z + s[1]
		_box(into, "facade", Vector3(x0, y - L.SLAB, a), Vector3(x1, y, c))
		_box(into, "facade", Vector3(x0, y + L.SLIDER_HEIGHT, a), Vector3(x1, y + L.STOREY, c))
		_box(into, _window(), Vector3(x0 + 0.03, y, a), Vector3(x1 - 0.03, y + L.SLIDER_HEIGHT, c))
	_box(into, "slab", Vector3(x1, y - L.SLAB, b0), Vector3(edge, y, b1))
	_box(into, "railing", Vector3(edge - 0.05, y, b0), Vector3(edge, y + L.RAILING_HEIGHT, b1))
	_clutter(into, y, b0, b1)


## The ground floor: a lobby, lit glass along the face.
func _lobby(y: float, z0: float, z1: float) -> void:
	var x0 := L.FACE_X - L.WALL / 2.0
	var x1 := L.FACE_X + L.WALL / 2.0
	_box(_far, "facade", Vector3(x0, y + L.STOREY - 0.6, z0), Vector3(x1, y + L.STOREY, z1))
	_box(_far, "lobby", Vector3(x0 + 0.03, y, z0), Vector3(x1 - 0.03, y + L.STOREY - 0.6, z1))


func _window() -> String:
	var r := _rng.randf()
	if r < L.WINDOW_TV:
		return "tv"
	return "lit" if r < L.WINDOW_TV + L.WINDOW_LIT else "glass"


## What stands on a neighbour's balcony: an AC unit at one end, laundry, a plant.
func _clutter(into: Dictionary, y: float, b0: float, b1: float) -> void:
	var x := L.FACE_X + L.WALL / 2.0
	if _rng.randf() < L.BALCONY_AC:
		var z := b0 + 0.2 if _rng.randf() < 0.5 else b1 - 1.2
		_box(into, "ac", Vector3(x + 0.1, y, z), Vector3(x + 0.7, y + 0.8, z + 1.0))
	if _rng.randf() < L.BALCONY_LAUNDRY:
		var z := _rng.randf_range(b0 + 2.0, b1 - 2.0)
		_box(into, "laundry", Vector3(x + 0.35, y, z), Vector3(x + 0.8, y + 1.2, z + 0.8))
	if _rng.randf() < L.BALCONY_PLANT:
		var z := _rng.randf_range(b0 + 0.5, b1 - 0.9)
		_box(into, "plant", Vector3(x + 0.7, y, z), Vector3(x + 1.1, y + 0.9, z + 0.4))


## The ground under the tower, far past the fog's end so its edge never shows
## (to be dressed: the street, its lights).
func _build_ground() -> void:
	var y := L.floor_y(1)
	_box(_far, "ground", Vector3(-1500.0, y - 0.1, -1500.0), Vector3(1500.0, y, 1500.0))


# --- The street (step 3) -----------------------------------------------------

func _build_street() -> void:
	var y := L.floor_y(1)
	var n := -L.STREET_LENGTH
	var s := L.STREET_LENGTH
	var road0: float = L.ROAD[0]
	var road1: float = L.ROAD[1]
	var far_walk := road1 + L.SIDEWALK
	# Our lot: grass, the driveway along the lobby, out through the gate.
	_box(_far, "grass", Vector3(L.FACE_X, y, L.LOT[0]), Vector3(L.LOT_WALL_X, y + 0.02, L.LOT[1]))
	_box(_far, "asphalt", Vector3(L.DRIVEWAY[0], y, L.LOT[0] + 4.0), Vector3(L.DRIVEWAY[1], y + 0.04, L.LOT[1] - 4.0))
	_box(_far, "asphalt", Vector3(L.DRIVEWAY[1], y, L.GATE[0]), Vector3(L.LOT_WALL_X, y + 0.04, L.GATE[1]))
	for wall in [[L.LOT[0], L.GATE[0]], [L.GATE[1], L.LOT[1]]]:
		_box(_far, "lot_wall", Vector3(L.LOT_WALL_X - 0.2, y, wall[0]), Vector3(L.LOT_WALL_X, y + L.LOT_WALL_HEIGHT, wall[1]))
	for z in [L.LOT[0], L.LOT[1]]:
		_box(_far, "lot_wall", Vector3(L.FACE_X, y, z - 0.1), Vector3(L.LOT_WALL_X, y + L.LOT_WALL_HEIGHT, z + 0.1))
	# The guardhouse inside the gate, its window lit, the barrier down.
	var g := Vector3(L.LOT_WALL_X - 3.2, y, L.GATE[1] + 0.6)
	_box(_far, "guardhouse", g, g + Vector3(2.6, 2.6, 2.6))
	_box(_far, "lit", g + Vector3(-0.02, 1.0, 0.4), g + Vector3(0.0, 1.9, 2.2))
	_box(_far, "slab", g + Vector3(-0.3, 2.6, -0.3), g + Vector3(2.9, 2.8, 2.9))
	_box(_far, "barrier", Vector3(L.LOT_WALL_X - 0.6, y + 0.9, L.GATE[0] + 0.3), Vector3(L.LOT_WALL_X - 0.5, y + 1.0, L.GATE[1]))
	for i in L.PALMS:
		var z := lerpf(L.LOT[0] + 4.0, L.LOT[1] - 4.0, (i + 0.5) / L.PALMS)
		if absf(z) < L.GATE[1] + 3.0:
			continue
		_palm(Vector3(_rng.randf_range(20.5, 22.8), y, z))
	# Sidewalks, the road and its markings, the far sidewalk; the side street.
	_box(_far, "sidewalk", Vector3(L.LOT_WALL_X, y, n), Vector3(road0, y + 0.15, s))
	_box(_far, "asphalt", Vector3(road0, y, n), Vector3(road1, y + 0.03, s))
	_box(_far, "sidewalk", Vector3(road1, y, n), Vector3(far_walk, y + 0.15, L.SIDE_STREET[0]))
	_box(_far, "sidewalk", Vector3(road1, y, L.SIDE_STREET[1]), Vector3(far_walk, y + 0.15, s))
	_box(_far, "asphalt", Vector3(road1, y, L.SIDE_STREET[0]), Vector3(s, y + 0.03, L.SIDE_STREET[1]))
	var middle := (road0 + road1) / 2.0
	_box(_far, "marking", Vector3(middle - 0.15, y + 0.03, n), Vector3(middle - 0.05, y + 0.04, s))
	_box(_far, "marking", Vector3(middle + 0.05, y + 0.03, n), Vector3(middle + 0.15, y + 0.04, s))
	var z := n
	while z < s:
		for x in [(L.LANES_SOUTH[0] + L.LANES_SOUTH[1]) / 2.0, (L.LANES_NORTH[0] + L.LANES_NORTH[1]) / 2.0]:
			_box(_far, "marking", Vector3(x - 0.06, y + 0.03, z), Vector3(x + 0.06, y + 0.04, z + 3.0))
		z += 9.0
	# Streetlights on both sidewalks, staggered.
	for side in [[L.LOT_WALL_X + 0.6, 1.0], [far_walk - 0.6, -1.0]]:
		var at := n + (0.0 if side[1] > 0.0 else L.STREETLIGHT_EVERY / 2.0)
		while at < s:
			if side[1] > 0.0 or at < L.SIDE_STREET[0] - 2.0 or at > L.SIDE_STREET[1] + 2.0:
				_streetlight(Vector3(side[0], y, at), side[1])
			at += L.STREETLIGHT_EVERY
	# Cars parked along the far curb.
	for i in L.PARKED_CARS:
		var at := _rng.randf_range(-90.0, 90.0)
		if at > L.SIDE_STREET[0] - 6.0 and at < L.SIDE_STREET[1] + 3.0:
			continue
		_car(Vector3(road1 - 1.2, y, at), _rng.randi() % L.CAR_COLOURS.size())


## A streetlight: its pole on the sidewalk, its arm over the road (`toward` +1
## east, -1 west); near us it really lights the road below.
func _streetlight(at: Vector3, toward: float) -> void:
	var h := L.STREETLIGHT_HEIGHT
	_box(_far, "pole", at + Vector3(-0.08, 0.0, -0.08), at + Vector3(0.08, h, 0.08))
	var arm_end := at + Vector3(toward * 1.8, h, 0.0)
	_box(_far, "pole", Vector3(minf(at.x, arm_end.x), at.y + h - 0.1, at.z - 0.05), Vector3(maxf(at.x, arm_end.x), at.y + h, at.z + 0.05))
	_box(_far, "lamp", arm_end + Vector3(-0.35, -0.18, -0.15), arm_end + Vector3(0.35, -0.02, 0.15))
	if absf(at.z - 4.5) <= L.LIT_WITHIN:
		var light := SpotLight3D.new()
		light.name = "Streetlight %d" % get_child_count()
		light.position = arm_end + Vector3(0.0, -0.3, 0.0)
		light.rotation.x = -PI / 2.0
		light.light_color = L.STREETLIGHT_COLOUR
		light.light_energy = 14.0
		light.spot_range = 20.0
		light.spot_angle = 60.0
		light.shadow_enabled = false
		add_child(light)


func _palm(at: Vector3) -> void:
	var h := _rng.randf_range(4.0, 6.5)
	_box(_far, "trunk", at + Vector3(-0.15, 0.0, -0.15), at + Vector3(0.15, h, 0.15))
	_box(_far, "fronds", at + Vector3(-1.6, h - 0.3, -0.4), at + Vector3(1.6, h + 0.1, 0.4))
	_box(_far, "fronds", at + Vector3(-0.4, h - 0.3, -1.6), at + Vector3(0.4, h + 0.1, 1.6))


## A parked car, along the street (placeholder boxes).
func _car(at: Vector3, colour: int) -> void:
	var paint := "car_%d" % colour
	_box(_far, paint, at + Vector3(-0.9, 0.3, -2.2), at + Vector3(0.9, 0.95, 2.2))
	_box(_far, "car_glass", at + Vector3(-0.8, 0.95, -1.1), at + Vector3(0.8, 1.45, 1.0))


# --- The city (step 4) --------------------------------------------------------

func _build_city() -> void:
	var y := L.floor_y(1)
	# Kept clear: our lot and tower, the street and the side street.
	_taken.append(Rect2(-40.0, -50.0, L.ROAD[1] + L.SIDEWALK + 48.0, 100.0))
	_taken.append(Rect2(L.LOT_WALL_X, -L.STREET_LENGTH, L.ROAD[1] + L.SIDEWALK - L.LOT_WALL_X + 6.0, L.STREET_LENGTH * 2.0))
	_taken.append(Rect2(L.ROAD[1], L.SIDE_STREET[0] - 6.0, L.STREET_LENGTH, L.SIDE_STREET[1] - L.SIDE_STREET[0] + 12.0))
	for t: Array in L.NEAR_TOWERS:
		_building(Rect2(t[0], t[1], t[2], t[3]), t[4] * L.FLOOR_HEIGHT, y, true)
	_street_rows(y)
	var tallest: Array = []
	for ring in [L.CITY_MID, L.CITY_FAR]:
		var placed := 0
		var tries := 0
		while placed < ring[0] and tries < ring[0] * 40:
			tries += 1
			var east := _rng.randf() < L.CITY_EAST
			var angle := _rng.randf_range(-1.9, 1.9) if east else _rng.randf_range(0.0, TAU)
			var distance := _rng.randf_range(ring[1], ring[2])
			var w := _rng.randf_range(16.0, 38.0)
			var d := _rng.randf_range(16.0, 38.0)
			var centre := Vector2(5.0, 4.5) + Vector2(cos(angle), sin(angle)) * distance
			var foot := Rect2(centre - Vector2(w, d) / 2.0, Vector2(w, d))
			if _taken.any(func(r: Rect2) -> bool: return r.grow(8.0).intersects(foot)):
				continue
			var floors := _rng.randi_range(ring[3][0], ring[3][1])
			_building(foot, floors * L.FLOOR_HEIGHT, y, false)
			placed += 1
			if ring == L.CITY_MID:
				tallest.append([foot, floors * L.FLOOR_HEIGHT])
	# The billboard: on the mid-ring building nearest its point, facing us.
	var best: Array = []
	for b in tallest:
		if best.is_empty() or (b[0] as Rect2).get_center().distance_to(L.BILLBOARD_NEAR) < (best[0] as Rect2).get_center().distance_to(L.BILLBOARD_NEAR):
			best = b
	if not best.is_empty():
		var foot: Rect2 = best[0]
		var top: float = y + best[1]
		var c := foot.get_center()
		_box(_far, "pole", Vector3(foot.position.x + 1.0, top, c.y - 0.2), Vector3(foot.position.x + 1.4, top + 4.0, c.y + 0.2))
		_box(_far, "billboard", Vector3(foot.position.x + 0.6, top + 3.0, c.y - 7.0), Vector3(foot.position.x + 0.9, top + 9.0, c.y + 7.0))


## Buildings side by side along both sides of the street, north and south of
## our lot, so looking along the balcony there is a street of towers, not sky
## (user, 2026-12-27). Their own random numbers, so the rings stay as they were.
func _street_rows(ground: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = L.SEED + 2
	var side_street := Rect2(L.ROAD[1], L.SIDE_STREET[0] - 3.0, L.STREET_LENGTH, L.SIDE_STREET[1] - L.SIDE_STREET[0] + 6.0)
	var near: Array[Rect2] = [side_street]
	for t: Array in L.NEAR_TOWERS:
		near.append(Rect2(t[0], t[1], t[2], t[3]).grow(3.0))
	var far_walk: float = L.ROAD[1] + L.SIDEWALK
	for row in [[L.LOT_WALL_X - 0.5, -1.0], [far_walk + 1.0, 1.0]]:
		for way in [-1.0, 1.0]:
			var z: float = (L.LOT[1] + 4.0) if way > 0.0 else (L.LOT[0] - 4.0)
			while absf(z) < L.STREET_ROWS_TO:
				var length := rng.randf_range(L.STREET_ROW_WIDTH[0], L.STREET_ROW_WIDTH[1])
				var depth := rng.randf_range(L.STREET_ROW_DEPTH[0], L.STREET_ROW_DEPTH[1])
				var x: float = row[0] if row[1] > 0.0 else row[0] - depth
				var foot := Rect2(x, minf(z, z + way * length), depth, length)
				z += way * (length + rng.randf_range(L.STREET_ROW_GAP[0], L.STREET_ROW_GAP[1]))
				if near.any(func(r: Rect2) -> bool: return r.intersects(foot)):
					continue
				var floors := rng.randi_range(L.STREET_ROW_FLOORS[0], L.STREET_ROW_FLOORS[1])
				_building(foot, floors * L.FLOOR_HEIGHT, ground, false, rng)


## A tower: a box whose walls show windows (city_windows.gdshader), a smaller
## box on its roof, a red light on top if tall.
func _building(foot: Rect2, height: float, ground: float, near: bool, rng: RandomNumberGenerator = null) -> void:
	_taken.append(foot)
	var from := Vector3(foot.position.x, ground, foot.position.y)
	var to := Vector3(foot.end.x, ground + height, foot.end.y)
	_box(_far, "city", from, to)
	var c := foot.get_center()
	var roof := Vector3(c.x, to.y, c.y)
	if near or (rng if rng else _rng).randf() < 0.6:
		var half := Vector3(foot.size.x * 0.2, 0.0, foot.size.y * 0.2)
		_box(_far, "slab", roof - half, roof + half + Vector3(0.0, 3.5, 0.0))
		roof.y += 3.5
	if height >= L.BEACON_ABOVE:
		_box(_far, "beacon", roof + Vector3(-0.3, 0.0, -0.3), roof + Vector3(0.3, 0.6, 0.3))


# --- Helpers ------------------------------------------------------------------

## A box from one corner to the other, merged into `into` under its colour.
func _box(into: Dictionary, colour: String, from: Vector3, to: Vector3) -> void:
	var size := (to - from).abs()
	var key := "%.3f,%.3f,%.3f" % [size.x, size.y, size.z]
	if not _boxes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_boxes[key] = mesh
	if not into.has(colour):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		into[colour] = st
	(into[colour] as SurfaceTool).append_from(_boxes[key], 0, Transform3D(Basis(), (from + to) / 2.0))


func _solid(node_name: String, from: Vector3, to: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = (to - from).abs()
	shape.shape = box
	shape.position = (from + to) / 2.0
	body.add_child(shape)
	add_child(body)


func _commit(surfaces: Dictionary, node_name: String, shadows: bool) -> void:
	var mesh := ArrayMesh.new()
	for colour: String in surfaces:
		(surfaces[colour] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _material(colour))
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _material(colour: String) -> Material:
	if colour == "city" or colour == "beacon":
		var shaded := ShaderMaterial.new()
		shaded.shader = CityShader if colour == "city" else BeaconShader
		if colour == "city":
			shaded.set_shader_parameter("ground_y", L.floor_y(1))
		return shaded
	var material := StandardMaterial3D.new()
	material.albedo_color = L.CAR_COLOURS[colour.to_int()] if colour.begins_with("car_") and colour != "car_glass" \
			else L.COLOURS[colour]
	material.roughness = 0.2 if colour in ["glass", "lit", "tv", "lobby", "car_glass"] or colour.begins_with("car_") else 0.9
	if L.LIT_ENERGY.has(colour):
		material.emission_enabled = true
		material.emission = L.COLOURS[colour]
		material.emission_energy_multiplier = L.LIT_ENERGY[colour]
	return material
