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
## until he leaves it: the box's lock, her phone.
signal held_view_opened
signal held_view_closed
signal code_lock_opened(box: CultBox)
signal phone_opened(phone: WifePhone)
## He uses the mirror he carries: it takes him to the other timeline.
signal mirror_used
## He takes out her phone, which he carries.
signal phone_used
## A dialogue sequence played to its end (not when it was cut off).
signal dialogue_finished(id: String)
