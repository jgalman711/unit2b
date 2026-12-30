extends Node
## Global signal bus. Emit and connect here instead of wiring scenes to each other.

signal timeline_changed(timeline: int)
signal flag_changed(flag_name: String, value: Variant)
## GameState.learn() taught him something new.
signal learned(key: String)
signal power_cut
signal killer_entered(route: StringName)
signal player_died
signal police_called
## The emergency call went through (PoliceCall takes it from there).
signal call_connected
## A call is on (her phone up in his hand, PhoneView), and over again.
signal call_started
signal call_ended
## R during the call, while the dispatcher waits for an answer: he answers.
signal call_answered
## R during the call otherwise: her phone up in his hand, or down (the call
## stays on; user 2026-12-23).
signal call_phone_toggled
## What R does during the call ("" = nothing now).
signal call_prompt_changed(text: String)
## A key the player has to press now, shown where the call's prompt is ("" = none).
signal key_hint_changed(text: String)
## Hidden, he holds his breath (Space, Act 3): how much he has left (0 to 1),
## and whether he is holding it now.
signal breath_changed(amount: float, holding: bool)
## Something the killer can hear, as far as `radius` metres, through walls.
signal noise_made(at: Vector3, radius: float)
signal siren_started
signal objective_changed
## The pause menu opened (true) or closed.
signal pause_changed(paused: bool)
signal checkpoint_reached(id: String)
## Text for the centre interact prompt; "" hides it.
signal interact_prompt_changed(text: String)
## A short line shown on the HUD (interaction results, locked doors, debug).
signal message_shown(text: String)
## The dialogue line to show as a subtitle; null clears it.
signal subtitle_changed(line: DialogueLine)
## A conversation holds the player still, looking at `face`, until it ends.
signal conversation_started(face: Node3D)
signal conversation_ended
## The options of a talk, to pick from with Dialogue.choose(); hidden once picked.
signal choices_shown(choices: Array[DialogueChoice])
signal choices_hidden
## A letter fills the screen and holds the player until he puts it down.
signal letter_opened(letter: LetterText)
signal letter_closed(id: String)
## Something he works with up close, with the mouse (HeldView), holds the player
## until he leaves it: the box's lock, her phone. `walkable`: he can still walk
## (her phone in his hand), only not look round or use anything.
signal held_view_opened(walkable: bool)
signal held_view_closed
## A four-number lock to work: anything with fits(code) and open() (CultBox,
## DoorKeypad).
signal code_lock_opened(lock: Node)
## The box's dial of signs (DialLockView): lock has combination_size(), fits(signs) and open().
signal dial_lock_opened(lock: Node)
signal phone_opened(phone: WifePhone)
## He uses the mirror he carries: it takes him to the other timeline.
signal mirror_used
## He gets into a hiding place (HideSpot), and out again.
signal player_hid(spot: HideSpot)
signal player_left_hiding(spot: HideSpot)
## He takes out her phone, which he carries.
signal phone_used
## A dialogue sequence played to its end (not when it was cut off).
signal dialogue_finished(id: String)
