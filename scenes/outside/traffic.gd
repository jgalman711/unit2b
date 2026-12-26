extends Node3D
## Cars driving past on the street below (placeholders, 2026-12-27): boxes with
## lit headlights and taillights, each on a lane, along it at its own speed; past
## the end of the street it waits a moment and comes again from the other end.
## Built only in the game, not in the editor.

const L := preload("res://scenes/outside/outside_layout.gd")

## How far along the street a car drives before it turns back up at the start.
const ENDS := 450.0

var _cars: Array[Dictionary] = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = L.SEED + 1
	var lanes: Array = []
	for x: float in L.LANES_SOUTH:
		lanes.append([x, 1.0])
	for x: float in L.LANES_NORTH:
		lanes.append([x, -1.0])
	for i in L.TRAFFIC:
		var lane: Array = lanes[i % lanes.size()]
		var car := _car(_rng.randi() % L.CAR_COLOURS.size())
		car.name = "Car%d" % i
		add_child(car)
		var entry := {"node": car, "x": lane[0], "way": lane[1], "speed": 0.0, "wait": 0.0}
		_cars.append(entry)
		_start(entry)
		car.position.z = _rng.randf_range(-ENDS, ENDS)


func _process(delta: float) -> void:
	for car in _cars:
		var node: Node3D = car.node
		if car.wait > 0.0:
			car.wait -= delta
			if car.wait <= 0.0:
				node.visible = true
			continue
		node.position.z += car.way * car.speed * delta
		if absf(node.position.z) > ENDS:
			_start(car)


## Puts a car back at the start of its lane, hidden for a moment.
func _start(car: Dictionary) -> void:
	var node: Node3D = car.node
	car.speed = _rng.randf_range(L.TRAFFIC_SPEED[0], L.TRAFFIC_SPEED[1])
	car.wait = _rng.randf_range(L.TRAFFIC_WAIT[0], L.TRAFFIC_WAIT[1])
	node.visible = false
	node.position = Vector3(car.x, L.floor_y(1), -car.way * ENDS)
	node.rotation.y = 0.0 if car.way > 0.0 else PI


## A car facing +z: body, cabin, headlights in front, taillights behind, and a
## light on the road ahead.
func _car(colour: int) -> Node3D:
	var car := Node3D.new()
	_part(car, Vector3(1.8, 0.65, 4.4), Vector3(0.0, 0.62, 0.0), _paint(L.CAR_COLOURS[colour], 0.0))
	_part(car, Vector3(1.6, 0.5, 2.1), Vector3(0.0, 1.2, -0.05), _paint(L.COLOURS["car_glass"], 0.0))
	for side in [-0.65, 0.65]:
		_part(car, Vector3(0.35, 0.14, 0.04), Vector3(side, 0.75, 2.21), _paint(L.COLOURS["headlight"], L.LIT_ENERGY["headlight"]))
		_part(car, Vector3(0.35, 0.12, 0.04), Vector3(side, 0.8, -2.21), _paint(L.COLOURS["taillight"], L.LIT_ENERGY["taillight"]))
	var beam := SpotLight3D.new()
	beam.position = Vector3(0.0, 0.8, 2.3)
	beam.rotation.x = deg_to_rad(-12.0)
	beam.rotation.y = PI
	beam.light_color = L.COLOURS["headlight"]
	beam.light_energy = 2.0
	beam.spot_range = 22.0
	beam.spot_angle = 30.0
	beam.shadow_enabled = false
	car.add_child(beam)
	return car


func _part(car: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = material
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	car.add_child(part)


func _paint(colour: Color, glow: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	material.roughness = 0.3
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = colour
		material.emission_energy_multiplier = glow
	return material
