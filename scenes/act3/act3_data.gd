class_name Act3Data
extends Resource
## Act 3's story values (act3.gd; the finale, user 2026-12-30). Lines are drafts.

@export_group("Arriving")
## In seconds: the light the present opens on, fading.
@export var light_time := 2.5
## Shown as it starts.
@export var objective := "Get out of the unit"
## He wakes hidden in here (a HideSpot in condo_layout.gd HIDING).
@export var start_spot := "Coat closet"

@export_group("Her")
## Where she stands as he wakes, close to his hiding place, and the point she
## faces.
@export var start_at := Vector3(2.3, 0.0, 6.3)
@export var start_face := Vector3(0.4, 0.0, 5.9)
## What she says there, before she moves on (in passing).
@export var opening_lines: DialogueSequence
## Said now and then while she searches (one line at a time, at random), not
## while she runs after him.
@export var calls: DialogueSequence
@export var call_every_min := 9.0
@export var call_every_max := 16.0
## Her placeholder (the killer's figure, in her colour).
@export var colour := Color(0.45, 0.25, 0.6)

@export_group("Escalation")
## She hunts harder (Hunt.escalate()) the first time each of these happens: a
## flag set (the drawer opened), the keypad used, the first chase.
@export var escalate_flags: Array[String] = ["console_drawer_open"]
@export var escalate_on_keypad := true
@export var escalate_on_chase := true
## From this level on she says nothing any more (no calls).
@export var silent_from := 2

@export_group("The way out")
## The front door's code, on her purchase order (dialogue/letters/
## act3_purchase_order.tres): change both together. Draft.
@export var door_code := "0917"
## Each key of the keypad beeps, a noise she hears this far (DoorKeypad).
@export var keypad_noise := 5.0

@export_group("The end")
## In seconds: the front door open, the corridor before him, before black.
@export var door_hold := 1.5
## In seconds: black before the end text.
@export var black_hold := 2.0
## Draft (user, 2026-12-30: he escapes through the front door; what comes after
## is open).
@export var end_text := "The End"
