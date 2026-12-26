# Condo floor plan

A 2-bedroom unit of about 108 square meters, built around two loops so the player can always break line of sight during hide and seek. The mirror is hidden in the master bedroom; the locked nursery holds the cult's secrets.

First blockout. Sizes are in meters and meant as a starting point for the level. Props marked draft (metal shelf, calendar, plant) are placed for testing and can move.

Original drawing: [Condo floor plan artifact](https://claude.ai/artifact/Y3iSfeRicSHuqNUCerD12K). The layout section below is taken from it.

## Chase loops

- **Main loop:** foyer, hallway, kitchen, dining, living, back to foyer. The wall between the hallway and the living room is solid, so the player can run either way around and break line of sight.
- **Balcony loop:** dining, master bedroom, balcony, living. Two sliding doors make a second circuit away from the bathroom, useful for drawing the killer to the far side of the unit first.
- **Mirror rule:** the player carries the mirror and can use it anywhere, even near the killer. But the past is paused while he is in the present: if the killer was on him when he left, he is killed the moment he returns.
- **Killer entry:** front door if unlocked, otherwise a balcony window that is not locked (the living room's first), otherwise the living-room window, broken by the latch.

## Hiding spots

1. **Nursery wardrobe.** Only once the nursery is unlocked. The killer never opens it.
2. **Hallway linen cabinet.** Tight fit, right next to the bathroom.
3. **Foyer coat closet.** Close to the front door, where the killer may enter.
4. **Behind the kitchen island.** Crouch and circle; no door between you and him.
5. **Hidden space behind the wardrobe.** Tight and dark. Only once its panel is open; the killer does not know of it.
6. **Under the master bed.** Good view of his feet at the door.
7. **Balcony, behind the AC units.** Exposed if he steps outside.

Behind the living room sofa was one until 2026-12-27, when the sofa was pushed against the wall (user): the living room has no hiding spot now.

The killer sees through the dark. A hiding spot fails if he spots the player's flashlight on, saw him get in, walks into him, or opens it: he opens the spots near a noise he heard, and now and then one as he roams (built 2026-12-21).

## Rooms

| Room | Size (m) | Role |
| --- | --- | --- |
| Nursery | 3.4 × 3.6 | Second bedroom, the dead child's room. Locked; the killer picks it in the past, and in the present it stands slightly open once he has. Crib, ritual circle, the box and the cult lore. Once the killer has checked it he does not search it again: safe unless he sees the player. |
| Bathroom | 2 × 3.6 | An ordinary room. The door never locks. |
| Kitchen | 3 × 4.8 | Two openings and an island to circle. The goodbye (intro) and the warning (first trip) happen here. Calendar on the wall. |
| Master bedroom | 3.6 × 4.8 | Built-in wardrobe with a hidden space behind it, where the mirror hangs. |
| Hallway | 5.4 × 1.2 | Links foyer, nursery, bathroom and kitchen. Linen cabinet. |
| Foyer | 2.8 × 4.2 | Front door (peephole; the killer will not pick its lock), coat closet, intercom. Her body lies here in the present once she has left the unit in the past. |
| Living and dining | 9.2 × 4.2 | Where her body is found in the present. Plant, a dining table for four; the sofa, an armchair and a floor lamp in an L. Sliding door to the balcony. |
| Balcony | 1.4 × 8.2 | AC condensers, laundry rack, metal shelf. Possible second entry. |

## Outside (2026-12-27)

Unit 1302, on the 13th floor of a 24-floor tower (floor to floor 3 m; the ground 36 m below our floor). The balcony side (east) is the tower's face: units 1300 to 1304 side by side, 9 m each, the same two sliders and 1.4 m balcony each, a 0.75 m divider wall the balcony's depth and the tower's height between neighbouring balconies (ours at z 0 and z 9, solid). Data: `scenes/outside/outside_layout.gd`. The night sky and fog: `scenes/outside/night_sky.gdshader`, `scenes/condo/env_power_*.tres`.

Below, east of the tower (x along the street's width; the street runs along z, ±600 m):

| What | x | z |
| --- | --- | --- |
| Our lot (grass, palms) | 12 to 24 | -30 to 40 |
| Driveway along the lobby, out to the gate | 14.5 to 19.5 | -26 to 36 |
| Lot wall (1.6 m), gate and guardhouse | 24 | gate -3 to 3 |
| Sidewalk | 24 to 26.5 | all |
| Road, two lanes each way (+z on the west half) | 26.5 to 40 | all |
| Far sidewalk, cars parked along its curb | 40 to 42.5 | all but the side street |
| Side street, east | from 40 | 62 to 74 |
| Buildings side by side along both sides of the street (8 to 32 floors) | west: up to 23.5; east: from 43.5 | north and south of our lot, to 300 m |
| The tower in front of the balcony (18 floors: taller than our floor, it hides the ground behind it) | 52 to 76 | -40 to 13 |
| The tower across the street (30 floors) | 52 to 74 | 16 to 46 |

Inside, the 13th floor's corridor (not in the drawing): the short piece outside our front door opens west onto the building corridor behind the units. Doors (none open): 1303 across from ours on the short piece; on the corridor's east side 1300 (z -13.5), 1301 (z -4.5), 1304 (z 22.5); on its west side 1305 to 1309; the lift lobby across from our short piece; a fire exit at each end.

Streetlights every 24 m on both sidewalks (those within 75 m of us really light the road). Four cars drive past, one per lane. Round all that, a city of seeded random towers, three quarters of them east (our view), 95 to 430 m away, their windows (and lit shopfronts along the ground floor) drawn by `scenes/outside/city_windows.gdshader`, red blinking lights on those over 60 m (`beacon.gdshader`), one billboard.

## Layout for the blockout

Coordinates in meters, taken from the original drawing. Origin is the nursery's outer top-left corner; **x** runs east and **y** runs south. In Godot use x → `x` and y → `z`. Lines are wall centrelines.

**Rooms** (x, y, width, depth):

| Room | x | y | Width | Depth |
| --- | --- | --- | --- | --- |
| Nursery | 0 | 0 | 3.4 | 3.6 |
| Bathroom | 3.4 | 0 | 2 | 3.6 |
| Kitchen | 5.4 | 0 | 3 | 4.8 |
| Master bedroom | 8.4 | 0 | 3.6 | 4.8 |
| Built-in wardrobe (inside master) | 10.4 | 0 | 1.6 | 1.6 |
| Hallway | 0 | 3.6 | 5.4 | 1.2 |
| Foyer | 0 | 4.8 | 2.8 | 4.2 |
| Living and dining | 2.8 | 4.8 | 9.2 | 4.2 |
| Balcony | 12 | 0.4 | 1.4 | 8.2 |
| Corridor outside the front door (not in the drawing; the intro ends there) | -1 | 9 | 4 | 1.8 |
| Building corridor (13th floor; fire exits at both ends) | -2.8 | -17 | 1.8 | 43.5 |
| Lift lobby (two lifts on its west wall) | -5.8 | 8 | 3 | 4 |

**Openings:**

| Between | Type | Wall line | Span |
| --- | --- | --- | --- |
| Nursery and hallway | Door (locked) | y = 3.6 | x 2.2 to 3.0 |
| Bathroom and hallway | Door (never locks) | y = 3.6 | x 3.8 to 4.6 |
| Hallway and kitchen | Open | x = 5.4 | y 3.8 to 4.6 |
| Hallway and foyer | Open | y = 4.8 | x 0.4 to 2.0 |
| Kitchen and dining | Open | y = 4.8 | x 6.4 to 8.0 |
| Master bedroom and dining | Door | y = 4.8 | x 8.8 to 9.6 |
| Wardrobe and master bedroom | Door | y = 1.6 | x 10.8 to 11.6 |
| Foyer and living | Open | x = 2.8 | y 6.0 to 8.4 |
| Front door (killer entry 1) | Front door | y = 9.0 | x 0.6 to 1.6 |
| Master bedroom and balcony | Slider | x = 12 | y 1.0 to 3.6 |
| Living and balcony (killer entry 2) | Slider | x = 12 | y 5.6 to 8.2 |

**Furniture and props** (x, y, width, depth; names marked * are guesses where the drawing has no label):

| Item | x | y | Width | Depth |
| --- | --- | --- | --- | --- |
| Crib | 0.3 | 0.3 | 0.9 | 0.6 |
| Box | 0.15 | 2.95 | 0.5 | 0.35 |
| Nursery wardrobe | 2.85 | 0.2 | 0.5 | 1.8 |
| Shower* | 3.5 | 0.1 | 1.8 | 0.9 |
| Toilet* | 3.6 | 1.4 | 0.5 | 0.6 |
| Vanity* | 4.9 | 2.0 | 0.45 | 1.0 |
| Kitchen counter, top run* | 5.5 | 0.1 | 2.8 | 0.6 |
| Kitchen counter, side run* | 5.5 | 0.1 | 0.6 | 1.4 |
| Fridge* | 7.6 | 0.8 | 0.7 | 0.7 |
| Kitchen island | 6.3 | 2.3 | 1.2 | 0.8 |
| Master bed (queen size) | 8.6 | 2.38 | 2.0 | 1.5 |
| Linen cabinet | 0.1 | 3.65 | 0.9 | 0.4 |
| Coat closet | 0.1 | 5.0 | 0.6 | 1.8 |
| TV console* | 4.2 | 4.9 | 2.0 | 0.3 |
| TV (on the console, every act) | 4.55 | 5.02 | 1.3 | 0.06 |
| Rug (under the coffee table and the sofa's front, no collision) | 4.25 | 6.45 | 2.9 | 1.9 |
| Sofa (against the south wall, back on its south side) | 4.4 | 8.1 | 2.4 | 0.8 |
| Floor lamp (in the corner between the sofa and the armchair) | 6.86 | 8.38 | 0.35 | 0.35 |
| Armchair (at the sofa's east end, facing west: an L, the reading nook) | 7.25 | 7.35 | 0.8 | 0.8 |
| Coffee table | 5.05 | 6.9 | 1.1 | 0.5 |
| Dining table* (for four, long side north-south) | 9.25 | 6.0 | 0.8 | 1.2 |
| Dining chairs, two each side (west facing east, east facing west) | 8.81 / 10.05 | 6.08, 6.68 | 0.44 | 0.44 |
| Water dispenser (in the kitchen's south-east corner) | 7.94 | 4.32 | 0.38 | 0.38 |
| Plant (draft) | 3.1 | 8.4 | 0.5 | 0.5 |
| AC condenser 1 | 12.2 | 0.6 | 1.0 | 0.6 |
| AC condenser 2 | 12.2 | 1.3 | 1.0 | 0.6 |
| Metal shelf (draft) | 12.9 | 4.6 | 0.4 | 1.0 |

**Light switches** (2026-12-27), 1.2 m up on the room's side of the wall, one per ceiling light (`LIGHT_SWITCHES`): nursery (3.2, 3.52), bathroom (4.8, 3.52), kitchen (6.2, 4.72), master bedroom (9.8, 4.72), wardrobe, from the bedroom (11.75, 1.68), hallway (2.2, 4.72), foyer, by the front door (2.25, 8.92), living room and dining, side by side by the foyer opening (2.88, 5.82 and 5.68). The floor lamp is its own switch.

**Points** (x, y):

| Point | x | y |
| --- | --- | --- |
| Mirror, on the wall of the hidden space behind the wardrobe | 11.56 | 0.13 |
| Loose panel, the false back of the wardrobe (its east half opens) | 11.2 | 0.76 |
| Where he wakes up in the intro, inside the wardrobe | 11.54 | 1.17 |
| First arrival in the past (kitchen) | 6.55 | 1.95 |
| Nightstand (the nursery key under its false bottom was dropped and removed 2026-12-18) | 11.65 | 4.5 |
| Her phone, charging on the nightstand (2026-12-19) | 11.58 | 4.5 |
| Ritual circle centre (radius 0.75) | 1.7 | 1.3 |
| Calendar (kitchen wall, draft) | 6.9 | 0.95 |
| Her body (present), sitting on the sofa | 5.6 | 8.47 |
| Occult circle (present), on the floor under the sofa (radius 1.55) | 5.6 | 8.5 |

Hiding spot markers, in the order of the list above: (3.1, 1.1), (0.55, 3.85), (0.4, 5.9), (6.9, 2.7), (11.2, 0.8), (9.6, 3.1), (5.6, 8.3), (12.7, 2.15).

The master bedroom slider opens on its south half (y 2.3 to 3.6), because the AC condensers sit outside its north half. The living-room slider opens on its north half.

**Moved from the drawing (2026-12-16)** so a 0.6 m wide player fits through, with about 0.7 m or more on each way round: the bed (it sealed off the mirror corner), the nightstand, the kitchen side counter and island (the island could not be circled, nor the calendar reached) and the dining table (it blocked the way from the bedroom door to the kitchen). The sofa came 0.7 m forward (2026-12-17) so the circle under it fits on the floor; that also made room to get behind it. `tests/m1_test.gd` checks that every room and important prop can be walked to.

The metal shelf is not in the original drawing. It is placed beside the living-room slider as a draft; in the present it has fallen across that slider unless the player fixed it in the past.
