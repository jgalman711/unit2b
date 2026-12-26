# Assets

**Rule (Jermaine, 2026-12-16):** only Quixel Megascans and BB Arts' Old Furniture Pack. Nothing from other makers, even if Tadhana uses it. What neither covers is a simple modelled piece wearing Megascans surfaces (build plan, "Graybox and Megascans art plan").

Art started at M7 (2026-12-26): only what an allowed asset covers is swapped; the rest stays graybox. When an asset is brought in, copy it into this repo (never link into Tadhana) and log it at the bottom. Take Tadhana's cleaned-up mesh and maps (`assets/models_modern/`, `assets/textures_modern/`), never its `material.tres` (its own shader): materials here are Godot's own, in `assets/materials/`. Copy each map's `.import` settings too (Fab's converted scans need `normal_map_invert_y`), then take the `.import` files Godot rewrites back into the repo.

## Already downloaded, in the Tadhana project

Paths are from `/mnt/d/projects/tadhana/`. `models/` holds the original downloads (glTF, 2K; not in Tadhana's git). `assets/models_modern/` and `assets/textures_modern/` hold cleaned-up versions; their `material.tres` files use Tadhana's own shader, so take the mesh and maps, not the material.

### Megascans models

| Asset | Where | Could be used for |
| --- | --- | --- |
| Wooden Chair, Wooden Stool, Old Wooden Bench | `models/` | Dining chairs, balcony |
| Wooden Table With Drawer | `models/` | Nightstand (the nursery key spot) |
| Wooden Crate | `models/` | The box (no lid: needs a modelled one) |
| Cardboard Box, Cardboard Box Slightly Used | `models/` | Nursery, closets |
| Old Book | `models/` | The cult's bible, shelves |
| Old Metal Pot | `models/` | Kitchen |
| Flower Pot, Lady Fern, Fan Palm, Wild Grass | `models/` | The plant (alive) |
| Trash Bag 1 and 2 | `models/` | Kitchen, balcony |
| Military Water Bottle | `models/` | Unlikely |
| Wood Plank, Old Wooden Window | `models/` | Unlikely: too old for a condo |
| Doors: Panelled, Worn Wooden, Urban Gas Station, and six old hand-made ones | `assets/models_modern/` | Room doors: the Panelled Door fits best |

### Megascans surfaces (`assets/textures_modern/`)

- **Walls and ceilings:** wall_plaster, painted_wall_plaster, plaster_wall, old_painted_wall, flaked_paint_wall, stained_concrete_wall
- **Floors:** white_ceramic_tiles, black_and_white_tiles, clean_wood_planks, red_wood_planks, dusty_concrete_floor, concrete_pavement
- **Wood for modelled furniture:** wooden_plank_boards, painted_wooden_planks, old_damaged_wood, flaked_wood_planks
- **Metal for the balcony:** rusty_metal_sheet, rusty_corrugated_metal, corrugated_roofing_sheet
- **Outdoor, unlikely here:** brick_wall_worn, stone_wall, layered_rock, stony_soil, soil_cracked, uncut_grass

### Old Furniture Pack (`models/oldfurniturpack/`, one OBJ, 15 pieces)

| Piece | Size (w × h × d, m) | Could be used for |
| --- | --- | --- |
| Couch (L-shaped, broken) | 2.89 × 1.69 × 2.20 | The sofa: far bigger than the plan's 2.4 × 0.8 |
| Table_01, Table_02 | about 2.0 × 1.0 × 1.1 | Dining table (plan: 1.6 × 1.0) |
| Chair_01, Chair_02 | about 0.6 × 1.1 × 0.6 | Dining chairs |
| Carpet_01, Carpet_02 | 3.6 × 2.2 | Living room, master bedroom |
| WoodenShelf_01 to 04 | from 1.4 × 1.1 to 3.2 × 2.7 | Dresser, cabinets |
| Drawr_01, Drawr_02, CabinetDoor_L, CabinetDoor_R | 0.6 wide | Parts for cabinets and wardrobes |

Its licence still has to be confirmed in Fab's My Library (also open in Tadhana's todo): if it is CC BY, BB Arts must be in the credits.

### In Tadhana but not allowed here

Vintage Sofa (Zillious), Tiffany Lamp (Michaela Blanchfield), Old Rusty Key (Alex Krush), Retro CRT Television (crow), and the Poly Haven models: Gothic Bed, Old Bed Frame, School Chair, Gallinera Chair. Also the PSX house interior pack.

## Still needed

Nothing allowed covers these yet: bed, crib, wardrobes, kitchen counters and fridge, toilet, shower and vanity, TV, water dispenser, phone, AC condensers, laundry rack, metal shelf, mirror, nursery key, and the characters (wife, killer).

## Log of assets used

2026-12-26 (M7, the first pass: what we have):

| Asset | In this repo | Used for |
| --- | --- | --- |
| Painted Wall Plaster (Megascans) | `assets/textures/painted_wall_plaster/` | Every wall (`SURFACES` in `condo_shell.gd`) |
| Wall Plaster (Megascans) | `assets/textures/wall_plaster/` | Ceilings |
| Clean Wood Planks (Megascans) | `assets/textures/clean_wood_planks/` | Floors: nursery, master bedroom, hallway, foyer, living and dining |
| White Ceramic Tiles (Megascans) | `assets/textures/white_ceramic_tiles/` | Floors: bathroom, kitchen |
| Concrete Pavement (Megascans) | `assets/textures/concrete_pavement/` | The balcony floor |
| Dusty Concrete Floor (Megascans) | `assets/textures/dusty_concrete_floor/` | The building corridor outside the front door |
| Panelled Door (Megascans decal) | `assets/models/panelled_door/` | Both faces of every door slab, the front door's too |
| Flower Pot, Lady Fern var_i (Megascans) | `assets/models/flower_pot/`, `assets/models/lady_fern/` | Her plant (`props/plant.tscn`): fresh, or dry (the fern tinted brown and slumped) |
| Old Metal Pot (Megascans) | `assets/models/old_metal_pot/` | The pot she cooks in Act 3 (`act3_past.tscn`). Its scan is a black cast-iron pot with a pentagram cast on its side. |

2026-12-27 (the living room reorganised; the user found the pack's table too old for a condo): modelled here, no new download.

| Piece | Scene | Made of |
| --- | --- | --- |
| Dining table, 0.8 × 0.75 × 1.2 m | `props/dining_table.tscn` | A Clean Wood Planks top on four black square legs (replaces the Old Furniture Pack table, removed) |
| Four dining chairs | `props/dining_chair.tscn` | Clean Wood Planks seat and backrest on a black frame; turned by `"yaw"` in `condo_layout.gd` |
| Rug, 2.6 × 1.7 m | `props/rug.tscn` | Plain charcoal (the pack's carpets are old Persian ones) |
| Floor lamp | `props/floor_lamp.tscn` | Black pole, lit shade; its light is one of the unit's (`house_lights`) |
| Sofa, armchair | `props/sofa.tscn`, `props/armchair.tscn` | Plain grey fabric (`assets/materials/sofa_fabric.tres`, a colour: no allowed fabric scan), cushions, short black legs |
| Coffee table, 1.1 × 0.42 × 0.5 m | `props/coffee_table.tscn` | Clean Wood Planks top and shelf on black legs |

The layout moved with them: the TV and its console 0.2 m west (clear of the kitchen opening), the water dispenser into the kitchen's south-east corner, the dining table east of the armchair with its long side north-south. Then (user, same day) the sofa against the south wall (1.2 m south: her body, the circle, the Act 3 seats and her way to the bedroom moved with it; no hiding behind it any more), an armchair at its east end facing west, the floor lamp in the corner between them (a reading nook), a coffee table on the rug. The killer's ways round them are checked in `tests/m1_test.gd`.

Surfaces are mapped in world space (2 m a repeat), so no box needs UVs.

Not swapped, though something allowed exists: the nightstand (the Wooden Table With Drawer is 0.83 × 0.82 × 0.58 m against its 0.45 × 0.6 × 0.4, and it has two working drawers), the sofa (the pack's couch is L-shaped and broken), the dresser and TV console (the pack's old wooden shelves), the cult's box (the Wooden Crate has no lid). Not used: the Wooden Chair, the pack's tables, chairs and carpets (too old for a condo).
