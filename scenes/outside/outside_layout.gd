extends RefCounted
## The outside of the unit (user, 2026-12-27): placeholders for now. Unit 1302,
## the 13th floor's second unit. Our tower's east face, the one the balcony is
## on: the units beside us (1301 north, 1303 south, and one more each way), each
## with the same two sliders and balcony as ours, a divider wall between
## balconies, every floor from 2 to the top; the ground floor a lit lobby. The
## condo's plan coordinates (x east, y south = Godot z); our floor at y 0.

## Our floor, and the tower's top floor.
const FLOOR := 13
const TOP_FLOOR := 24
## Floor to floor; the slab's thickness (our ceiling is 2.7 m up, the next floor 3.0).
const FLOOR_HEIGHT := 3.0
const SLAB := 0.3
const STOREY := 2.7

## The east face's wall line (our east wall's centreline) and thickness.
const FACE_X := 12.0
const WALL := 0.15
## Each unit along the face: where it starts (z) and its number on our floor.
## Ours is built by the condo shell; here only what is outside it.
const UNIT_WIDTH := 9.0
const UNITS := [[-18.0, "1300"], [-9.0, "1301"], [0.0, "1302"], [9.0, "1303"], [18.0, "1304"]]
const OURS := "1302"
## A unit's two sliders along the face, from its start (z), and their height.
const SLIDERS := [[1.0, 3.6], [5.6, 8.2]]
const SLIDER_HEIGHT := 2.2
## Balconies: how far out from the face, the railing's height; between two
## units a divider wall the balcony's depth, full height (half its thickness).
const BALCONY_DEPTH := 1.4
const RAILING_HEIGHT := 1.1
const DIVIDER_HALF := 0.375
## How far the tower goes back west from the face: units on both sides of the
## building corridor (condo_layout.gd's CORRIDOR_*), so a back wall at -16.
const TOWER_BACK := -16.0

## What a neighbour's slider shows: lit warm, lit by a TV, or dark (chances).
const WINDOW_LIT := 0.4
const WINDOW_TV := 0.08
## What stands on a neighbour's balcony (chances).
const BALCONY_AC := 0.6
const BALCONY_LAUNDRY := 0.35
const BALCONY_PLANT := 0.3
## The same every run.
const SEED := 1302

## --- The street (step 3) ---------------------------------------------------
## East of the tower, all along z: our lot (a driveway along the lobby, palms,
## grass) up to its wall with the gate and guardhouse, then the sidewalk, the
## road (two lanes each way, driving on the right), the far sidewalk; a side
## street goes east from it. x values; the street runs from -STREET_LENGTH to
## STREET_LENGTH along z.
const STREET_LENGTH := 600.0
const DRIVEWAY := [14.5, 19.5]
const LOT_WALL_X := 24.0
const LOT_WALL_HEIGHT := 1.6
const LOT := [-30.0, 40.0]
const GATE := [-3.0, 3.0]
const SIDEWALK := 2.5
const ROAD := [26.5, 40.0]
## Lane middles: southbound (+z) on the west half, northbound (-z) on the east.
const LANES_SOUTH := [28.2, 31.5]
const LANES_NORTH := [35.0, 38.3]
## The side street: its z, from the far sidewalk east.
const SIDE_STREET := [62.0, 74.0]
## Streetlights on both sidewalks; the ones within LIT_WITHIN of us really light.
const STREETLIGHT_EVERY := 24.0
const STREETLIGHT_HEIGHT := 8.0
const LIT_WITHIN := 75.0
const STREETLIGHT_COLOUR := Color(1.0, 0.7, 0.42)
## Palms in our lot, cars parked along the far curb, cars driving past.
const PALMS := 7
const PARKED_CARS := 10
const TRAFFIC := 4
const TRAFFIC_SPEED := [8.0, 14.0]
const TRAFFIC_WAIT := [1.0, 10.0]
const CAR_COLOURS := [Color(0.55, 0.55, 0.57), Color(0.08, 0.08, 0.09), Color(0.85, 0.85, 0.83),
		Color(0.45, 0.08, 0.07), Color(0.12, 0.18, 0.32)]

## --- The city (step 4) -----------------------------------------------------
## The towers across the street: x, z, width, depth, floors. The first is right
## in front of the balcony: taller than our floor, it hides the ground behind it
## (user, 2026-12-27); the second is south-east of us.
const NEAR_TOWERS := [[52.0, -40.0, 24.0, 53.0, 18], [52.0, 16.0, 22.0, 30.0, 30]]
## Buildings along both sides of the street, north and south of our lot, out
## to this far (m) each way: how long each is along the street, how deep, the
## gaps between them, how many floors.
const STREET_ROWS_TO := 300.0
const STREET_ROW_WIDTH := [18.0, 36.0]
const STREET_ROW_DEPTH := [16.0, 28.0]
const STREET_ROW_GAP := [3.0, 10.0]
const STREET_ROW_FLOORS := [8, 32]
## Towers round us: how many, nearest and farthest (m), how many floors, and
## the share of them east of us (the balcony's view). Nothing on our lot, the
## street or the side street; the far ring is mostly in the haze.
const CITY_MID := [30, 95.0, 260.0, [8, 40]]
const CITY_FAR := [45, 270.0, 430.0, [12, 55]]
const CITY_EAST := 0.75
## Taller than this (m) gets a red light on top.
const BEACON_ABOVE := 60.0
## One lit billboard on a rooftop, facing us: on the building nearest this point.
const BILLBOARD_NEAR := Vector2(150.0, -20.0)

## Placeholder colours.
const COLOURS := {
	"facade": Color(0.6, 0.6, 0.57),
	"slab": Color(0.52, 0.52, 0.5),
	"divider": Color(0.56, 0.56, 0.53),
	"railing": Color(0.35, 0.35, 0.36),
	"glass": Color(0.05, 0.06, 0.08),
	"lit": Color(1.0, 0.78, 0.5),
	"tv": Color(0.45, 0.55, 1.0),
	"lobby": Color(1.0, 0.9, 0.75),
	"ac": Color(0.75, 0.75, 0.72),
	"laundry": Color(0.5, 0.45, 0.42),
	"plant": Color(0.16, 0.24, 0.12),
	"ground": Color(0.025, 0.025, 0.028),
	"asphalt": Color(0.09, 0.09, 0.095),
	"sidewalk": Color(0.3, 0.3, 0.29),
	"grass": Color(0.05, 0.08, 0.04),
	"marking": Color(0.75, 0.75, 0.7),
	"lot_wall": Color(0.42, 0.41, 0.39),
	"guardhouse": Color(0.6, 0.58, 0.54),
	"barrier": Color(0.8, 0.2, 0.15),
	"pole": Color(0.2, 0.2, 0.21),
	"lamp": Color(1.0, 0.75, 0.48),
	"trunk": Color(0.3, 0.24, 0.18),
	"fronds": Color(0.08, 0.16, 0.07),
	"car_glass": Color(0.04, 0.05, 0.06),
	"headlight": Color(1.0, 0.95, 0.85),
	"taillight": Color(0.9, 0.05, 0.03),
	"billboard": Color(0.35, 0.6, 0.85),
}
## Emission strength of the lit windows.
const LIT_ENERGY := {"lit": 0.9, "tv": 0.7, "lobby": 1.2, "lamp": 3.0, "headlight": 3.0,
		"taillight": 2.0, "billboard": 0.8}


## Height of a floor's floor (ours is 0).
static func floor_y(level: int) -> float:
	return (level - FLOOR) * FLOOR_HEIGHT
