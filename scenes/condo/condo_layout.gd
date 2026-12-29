extends RefCounted
## Graybox layout of Unit 2B, from docs/Condo floor plan.md ("Layout for the blockout").
## Plan coordinates in meters: origin at the nursery's outer top-left corner,
## x runs east, y runs south. In Godot, plan x -> x and plan y -> z.
## Wall lines are centrelines.

const WALL_HEIGHT := 2.7
const WALL_THICKNESS := 0.15

## Height of the wall gap for each opening type; the wall above it is a header.
const OPENING_TOPS := {
	"door": 2.1,
	"front": 2.1,
	"slider": 2.2,
	"open": 2.4,
}

## [x1, y1, x2, y2] wall centrelines. Openings are cut out of these.
const WALLS := [
	[0.0, 0.0, 12.0, 0.0],    # north exterior
	[0.0, 0.0, 0.0, 9.0],     # west exterior
	[0.0, 9.0, 12.0, 9.0],    # south exterior (front door)
	[12.0, 0.0, 12.0, 9.0],   # east exterior (balcony sliders)
	[0.0, 3.6, 5.4, 3.6],     # nursery and bathroom / hallway
	[3.4, 0.0, 3.4, 3.6],     # nursery / bathroom
	[5.4, 0.0, 5.4, 4.8],     # bathroom and hallway / kitchen
	[8.4, 0.0, 8.4, 4.8],     # kitchen / master bedroom
	[0.0, 4.8, 12.0, 4.8],    # hallway, kitchen, master / foyer, living
	[2.8, 4.8, 2.8, 9.0],     # foyer / living
	[10.4, 0.0, 10.4, 1.6],   # built-in wardrobe, west side
	[10.4, 1.6, 12.0, 1.6],   # built-in wardrobe, south side
	[-1.0, 9.0, -0.15, 9.0],  # corridor outside the front door, north side
	[3.0, 9.0, 3.0, 10.8],    # corridor, east end
	[-1.0, 10.8, 3.0, 10.8],  # corridor, south side (1303's door)
	[-1.0, -17.0, -1.0, 9.0], # building corridor, east side, north of ours
	[-1.0, 10.8, -1.0, 26.5], # building corridor, east side, south of ours
	[-2.8, -17.0, -2.8, 26.5], # building corridor, west side (lift lobby)
	[-2.8, -17.0, -1.0, -17.0], # building corridor, north end (fire exit)
	[-2.8, 26.5, -1.0, 26.5], # building corridor, south end (fire exit)
	[-5.8, 8.0, -2.8, 8.0],   # lift lobby, north side
	[-5.8, 12.0, -2.8, 12.0], # lift lobby, south side
	[-5.8, 8.0, -5.8, 12.0],  # lift lobby, west side (the lifts)
]

## id, x1, y1, x2, y2, type, label, unlock flag ("" = never locked).
## Hinged doors are hinged at (x1, y1) and swing north into the room.
const OPENINGS := [
	["nursery_door", 2.2, 3.6, 3.0, 3.6, "door", "Nursery door", "nursery_unlocked"],
	["bathroom_door", 3.8, 3.6, 4.6, 3.6, "door", "Bathroom door", ""],
	["hall_kitchen", 5.4, 3.8, 5.4, 4.6, "open", "", ""],
	["hall_foyer", 0.4, 4.8, 2.0, 4.8, "open", "", ""],
	["kitchen_dining", 6.4, 4.8, 8.0, 4.8, "open", "", ""],
	["master_door", 8.8, 4.8, 9.6, 4.8, "door", "Bedroom door", ""],
	["wardrobe_door", 10.8, 1.6, 11.6, 1.6, "door", "Wardrobe door", ""],
	["foyer_living", 2.8, 6.0, 2.8, 8.4, "open", "", ""],
	["front_door", 0.6, 9.0, 1.6, 9.0, "front", "Front door", ""],
	["lift_lobby", -2.8, 8.3, -2.8, 11.7, "open", "", ""],
	["master_slider", 12.0, 1.0, 12.0, 3.6, "slider", "Balcony window", ""],
	["living_slider", 12.0, 5.6, 12.0, 8.2, "slider", "Balcony window", ""],
]

## Doors that, in the present, are unlocked and stand ajar while a flag is true
## (Door.present_ajar_flag). The nursery: once the killer has picked its lock that
## night; he forgot to lock it again.
const PRESENT_AJAR := {"nursery_door": "nursery_unlocked"}

## Doors that, in the past, are unlocked and stand open once something is known
## (Door.past_open_known). The nursery: Act 2 begins with her in there at the
## crib, its door left open (user, 2026-12-28). Must match CeilingHatch.ACT2_KNOWN.
const PAST_OPEN := {"nursery_door": "act2_started"}

## Doors he can unlock in the present with a key (Door.key_flag): the flag that
## says he has it there. The nursery's: hidden that night in the tin box behind
## the wardrobe, taken from it in the present (NurseryKey, user 2026-12-28).
const KEY_DOORS := {"nursery_door": "nursery_key_taken_present"}

## The front door's peephole: height above the floor.
const PEEPHOLE_HEIGHT := 1.5

## Sliders whose far (south) half opens instead of the near half. The master
## slider opens south because the AC condensers sit outside its north half.
const SLIDERS_OPEN_FAR := ["master_slider"]

## name, x, y, width, depth. Floors are laid per room.
const ROOMS := [
	["Nursery", 0.0, 0.0, 3.4, 3.6],
	["Bathroom", 3.4, 0.0, 2.0, 3.6],
	["Kitchen", 5.4, 0.0, 3.0, 4.8],
	["Master bedroom", 8.4, 0.0, 3.6, 4.8],
	["Hallway", 0.0, 3.6, 5.4, 1.2],
	["Foyer", 0.0, 4.8, 2.8, 4.2],
	["Living and dining", 2.8, 4.8, 9.2, 4.2],
	["Corridor", -1.0, 9.0, 4.0, 1.8],
	["Building corridor", -2.8, -17.0, 1.8, 43.5],
	["Lift lobby", -5.8, 8.0, 3.0, 4.0],
]

## The 13th floor's corridor (placeholders, user 2026-12-27): the short piece
## outside our front door (CORRIDOR: x, y, width, depth) opens west onto the
## building corridor, which runs north-south behind the units, a fire exit at
## each end and the lift lobby across from ours. He hardly walks it: it is seen
## through the peephole, as he leaves in the intro and at the end. Its rooms
## (ROOMS) get a ceiling; its lights are the building's, not in house_lights:
## x, y, shadows.
const CORRIDOR := [-1.0, 9.0, 4.0, 1.8]
const CORRIDOR_ROOMS := ["Corridor", "Building corridor", "Lift lobby"]
const CORRIDOR_LIGHTS := [[1.0, 9.9, true], [-1.9, 9.9, true], [-4.3, 10.0, true], [-1.9, 3.5, false],
		[-1.9, -3.5, false], [-1.9, -10.5, false], [-1.9, 17.0, false], [-1.9, 23.5, false]]
## Our door's number, on its corridor side.
const OUR_NUMBER := "1302"
## The doors on the corridor (not ours): number or what, x, y of the door's
## middle, which way it faces (n, s, e, w), what it is: "unit", "exit" or "lift".
## Nothing opens: dummy slabs on the wall. Across from ours, 1303.
const CORRIDOR_DOORS := [
	["1303", 1.1, 10.8, "n", "unit"],
	["1301", -1.0, -4.5, "w", "unit"],
	["1300", -1.0, -13.5, "w", "unit"],
	["1304", -1.0, 22.5, "w", "unit"],
	["1305", -2.8, -13.5, "e", "unit"],
	["1306", -2.8, -4.5, "e", "unit"],
	["1307", -2.8, 3.5, "e", "unit"],
	["1308", -2.8, 16.5, "e", "unit"],
	["1309", -2.8, 22.5, "e", "unit"],
	["Fire exit", -1.9, -17.0, "s", "exit"],
	["Fire exit", -1.9, 26.5, "n", "exit"],
	["Lift", -5.8, 9.0, "e", "lift"],
	["Lift", -5.8, 11.0, "e", "lift"],
]
## The floor's number, shown over the lifts and on the lobby wall.
const FLOOR_NUMBER := "13"

## Room name labels painted on the floor: name, x, y.
const ROOM_LABELS := [
	["Nursery", 1.7, 3.1],
	["Bathroom", 4.4, 1.3],
	["Kitchen", 6.9, 1.6],
	["Master bedroom", 9.7, 0.9],
	["Wardrobe", 11.2, 1.3],
	["Hallway", 4.0, 4.25],
	["Foyer", 1.4, 8.1],
	["Living and dining", 10.3, 8.3],
	["Balcony", 12.5, 4.0],
]

## Balcony slab (x, y, width, depth) and railing height. Open to the sky.
const BALCONY := [12.0, 0.4, 1.4, 8.2]
const RAILING_HEIGHT := 1.1

## The wardrobe's back is a false one, with the hidden space behind it: x from, x
## to, y. Its east half slides open.
const WARDROBE_PANEL := [10.475, 11.925, 0.76]

## Furniture and props.
## kind: "structure" (grey), "interact" (blue), "hide" (yellow), "entry" (red).
## rect is [x, y, width, depth]; h is height; base lifts it off the floor.
## scene is a scene placed at the middle of rect instead of a box; script replaces
## the prop's own script.
## yaw (degrees) turns a scene piece about its middle.
## msg is what interacting shows (placeholder until the milestone that builds it).
## Hiding spots ("hide") are set up from HIDING below instead.
const FURNITURE := [
	# Nursery
	{"name": "Crib", "rect": [0.3, 0.3, 0.9, 0.6], "h": 1.0, "kind": "structure"},
	{"name": "Box", "rect": [0.15, 2.95, 0.5, 0.35], "h": 0.4, "kind": "interact",
		"scene": "res://props/cult_box.tscn"},
	# Against the south wall, beside the door: she leaves the nursery key on it
	# that night in Act 2 (NurseryKey, user 2026-12-28).
	{"name": "Cabinet", "rect": [1.45, 3.05, 0.55, 0.45], "h": 0.85, "kind": "structure"},
	{"name": "Nursery wardrobe", "rect": [2.85, 0.2, 0.5, 1.8], "h": 2.0, "kind": "hide"},
	# Bathroom
	{"name": "Shower", "rect": [3.5, 0.1, 1.8, 0.9], "h": 0.12, "kind": "structure"},
	{"name": "Toilet", "rect": [3.6, 1.4, 0.5, 0.6], "h": 0.75, "kind": "structure"},
	{"name": "Vanity", "rect": [4.9, 2.0, 0.45, 1.0], "h": 0.85, "kind": "structure"},
	# Kitchen
	{"name": "Counter", "rect": [5.5, 0.1, 2.8, 0.6], "h": 0.9, "kind": "structure"},
	{"name": "Counter", "rect": [5.5, 0.7, 0.6, 0.8], "h": 0.9, "kind": "structure"},
	{"name": "Fridge", "rect": [7.6, 0.8, 0.7, 0.7], "h": 1.8, "kind": "structure"},
	# The cabinet door under the counter with the screwdriver in it (user, 2026-12-28).
	{"name": "Kitchen cabinet", "rect": [6.75, 0.7, 0.5, 0.025], "base": 0.12, "h": 0.66, "kind": "interact",
		"script": "res://props/kitchen_cabinet.gd"},
	{"name": "Kitchen island", "rect": [6.3, 2.3, 1.2, 0.8], "h": 0.9, "kind": "hide"},
	{"name": "Calendar", "rect": [6.65, 0.08, 0.5, 0.03], "base": 1.3, "h": 0.6, "kind": "interact",
		"msg": "The calendar. Drawings made in the past show in the present. (M3)"},
	# Master bedroom
	{"name": "Dresser", "rect": [8.5, 0.4, 0.5, 1.0], "h": 0.8, "kind": "structure"},
	{"name": "Ancient mirror", "rect": [11.41, 0.085, 0.3, 0.08], "base": 1.2, "h": 0.5, "kind": "interact",
		"gone_flag": "mirror_taken", "script": "res://props/ancient_mirror.gd"},
	# On the floor of the hidden space, under the mirror: where he hides the
	# nursery key that night for the present (user, 2026-12-28).
	{"name": "Tin box", "rect": [11.6, 0.1, 0.26, 0.18], "h": 0.12, "kind": "interact",
		"script": "res://props/key_box.gd", "msg": "I can put items in here."},
	{"name": "Master bed", "rect": [8.6, 2.38, 2.0, 1.5], "h": 0.55, "kind": "hide"},
	{"name": "Nightstand", "rect": [11.42, 4.3, 0.45, 0.4], "h": 0.6, "kind": "interact",
		"scene": "res://props/nightstand.tscn"},
	# Hallway
	{"name": "Linen cabinet", "rect": [0.1, 3.7, 0.9, 0.4], "h": 2.0, "kind": "hide"},
	# Foyer
	{"name": "Coat closet", "rect": [0.1, 5.0, 0.6, 1.8], "h": 2.2, "kind": "hide"},
	# Living and dining
	{"name": "TV console", "rect": [4.2, 4.9, 2.0, 0.3], "h": 0.5, "kind": "structure"},
	{"name": "TV", "rect": [4.55, 5.02, 1.3, 0.06], "h": 0.75, "kind": "structure",
		"scene": "res://props/tv.tscn"},
	{"name": "Rug", "rect": [4.25, 6.45, 2.9, 1.9], "h": 0.012, "kind": "structure",
		"scene": "res://props/rug.tscn"},
	# The sofa against the south wall, the armchair at its east end facing west (an
	# L), the floor lamp in the corner between them: a reading nook (user, 2026-12-27).
	{"name": "Sofa", "rect": [4.4, 8.1, 2.4, 0.8], "h": 0.85, "kind": "structure",
		"scene": "res://props/sofa.tscn"},
	{"name": "Floor lamp", "rect": [6.86, 8.38, 0.35, 0.35], "h": 1.6, "kind": "structure",
		"scene": "res://props/floor_lamp.tscn"},
	{"name": "Armchair", "rect": [7.25, 7.35, 0.8, 0.8], "h": 0.85, "kind": "structure",
		"scene": "res://props/armchair.tscn", "yaw": 90},
	{"name": "Coffee table", "rect": [5.05, 6.9, 1.1, 0.5], "h": 0.42, "kind": "structure",
		"scene": "res://props/coffee_table.tscn"},
	{"name": "Dining table", "rect": [9.25, 6.0, 0.8, 1.2], "h": 0.75, "kind": "structure",
		"scene": "res://props/dining_table.tscn"},
	{"name": "Dining chair", "rect": [8.81, 6.08, 0.44, 0.44], "h": 0.88, "kind": "structure",
		"scene": "res://props/dining_chair.tscn", "yaw": -90},
	{"name": "Dining chair", "rect": [8.81, 6.68, 0.44, 0.44], "h": 0.88, "kind": "structure",
		"scene": "res://props/dining_chair.tscn", "yaw": -90},
	{"name": "Dining chair", "rect": [10.05, 6.08, 0.44, 0.44], "h": 0.88, "kind": "structure",
		"scene": "res://props/dining_chair.tscn", "yaw": 90},
	{"name": "Dining chair", "rect": [10.05, 6.68, 0.44, 0.44], "h": 0.88, "kind": "structure",
		"scene": "res://props/dining_chair.tscn", "yaw": 90},
	{"name": "Water dispenser", "rect": [7.94, 4.32, 0.38, 0.38], "h": 1.1, "kind": "interact",
		"msg": "The water dispenser."},
	{"name": "Plant", "rect": [3.1, 8.4, 0.5, 0.5], "h": 1.0, "kind": "interact",
		"scene": "res://props/plant.tscn"},
	# Balcony
	{"name": "AC condenser", "rect": [12.2, 0.6, 1.0, 0.6], "h": 0.8, "kind": "structure"},
	{"name": "AC condenser", "rect": [12.2, 1.3, 1.0, 0.6], "h": 0.8, "kind": "structure"},
	{"name": "Metal shelf", "rect": [12.9, 4.6, 0.4, 1.0], "h": 1.6, "kind": "interact",
		"msg": "The metal shelf. Fix it in the past or it falls across the slider. (M3)"},
	{"name": "Laundry rack", "rect": [12.4, 8.0, 0.8, 0.45], "h": 1.2, "kind": "structure"},
]

## Hiding spots (props/hide_spot.gd), by the name of their furniture or marker.
## at: where he is hidden (x, y), eye: how high his eyes are there, look: what he
## faces, out: where he stands once he leaves it, and where the killer stands to
## open it. needs: a flag it needs (the hidden space only once the wardrobe's
## loose panel is open).
const HIDING := {
	"Nursery wardrobe": {"at": [3.1, 1.1], "eye": 1.5, "look": [1.0, 1.1], "out": [2.45, 1.1],
		"prompt": "Hide in the wardrobe", "safe": true},
	"Kitchen island": {"at": [6.9, 1.95], "eye": 0.75, "look": [6.9, 4.5], "out": [6.9, 1.95],
		"prompt": "Hide behind the island"},
	"Master bed": {"at": [9.6, 3.1], "eye": 0.22, "look": [9.2, 4.8], "out": [9.6, 4.35],
		"prompt": "Hide under the bed"},
	"Linen cabinet": {"at": [0.45, 3.85], "eye": 1.5, "look": [0.55, 4.8], "out": [0.55, 4.4],
		"prompt": "Hide in the linen cabinet"},
	"Coat closet": {"at": [0.4, 5.9], "eye": 1.5, "look": [2.0, 5.9], "out": [1.05, 5.9],
		"prompt": "Hide in the coat closet"},
	"Hidden space behind wardrobe": {"at": [11.2, 0.4], "eye": 1.5, "look": [11.2, 2.0], "out": [11.2, 1.15],
		"prompt": "Hide in the hidden space", "needs": "wardrobe_panel_open", "safe": true},
	"Behind the AC units": {"at": [12.7, 2.2], "eye": 0.7, "look": [12.0, 5.0], "out": [12.7, 2.2],
		"prompt": "Hide behind the AC units"},
}

## Floor markers that do not block movement: name, x, y, kind, message.
const MARKERS := [
	["Hidden space behind wardrobe", 11.2, 0.4, "hide", ""],
	["Behind the AC units", 12.7, 2.15, "hide", ""],
	["Killer entry: front door", 1.1, 8.55, "entry", "Killer entry 1: the front door, if it is not locked. (M5)"],
	["Killer entry: balcony", 12.6, 6.9, "entry", "Killer entry 2: the balcony window, if the front door is locked. (M5)"],
]

## Ritual circle decal in the nursery: x, y, radius.
const RITUAL_CIRCLE := [1.7, 1.3, 0.75]

## Ceiling lights (the house_lights group): x, y.
const LIGHTS := [
	[1.7, 1.8], [4.4, 1.8], [6.9, 2.4], [10.0, 3.2], [11.2, 1.15],
	[2.7, 4.2], [1.4, 6.9], [5.5, 6.9], [9.5, 6.9],
]

## Wall light switches (user, 2026-12-27), on the room's side of the wall by its
## way in: what it lights (for the prompt), x, y, the way its front faces (n, s,
## e, w), and its lights (indexes into LIGHTS). The floor lamp is its own switch.
const LIGHT_SWITCHES := [
	["nursery light", 3.2, 3.519, "n", [0]],
	["bathroom light", 4.8, 3.519, "n", [1]],
	["kitchen light", 6.2, 4.719, "n", [2]],
	["bedroom light", 9.8, 4.719, "n", [3]],
	["wardrobe light", 11.75, 1.681, "s", [4]],
	["hallway light", 2.2, 4.719, "n", [5]],
	["foyer light", 2.25, 8.919, "n", [6]],
	["living room light", 2.881, 5.82, "e", [7]],
	["dining light", 2.881, 5.68, "e", [8]],
]
## The bathroom's ceiling access panel (user, 2026-12-28; props/ceiling_hatch.gd):
## x, y of its middle, its side. Over the toilet's end, where the killer steps
## down; clear of the bathroom light.
const CEILING_HATCH := [3.95, 1.75, 0.6]

## Which switches are on to begin with, by scene (user, 2026-12-27): on only
## where someone is or has just been, the rest dark. That night (intro, Act 1,
## the past before the power cut; the present has no power then): the kitchen
## (she is there), the living room, the bedroom (he packed there). Act 3's
## present: the kitchen, where she stands, and the floor lamp by the sofa he
## wakes on. Act 3's past, the evening of the day after: the kitchen (her pot)
## and the floor lamp by the TV; the bedroom's comes on when she shuts herself
## in there (act3.gd). By `what` (LIGHT_SWITCHES; the floor lamp is "lamp").
const LIGHTS_ON := {
	"night": ["kitchen light", "living room light", "bedroom light"],
	"act3_present": ["kitchen light", "lamp"],
	"act3_past": ["kitchen light", "lamp"],
}
## Light switches' middle, above the floor.
const SWITCH_HEIGHT := 1.2


static func opening_top(type: String) -> float:
	return OPENING_TOPS.get(type, 2.1)
