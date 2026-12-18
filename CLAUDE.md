# Unit 2B

A ~30-minute first-person supernatural horror game with a time-loop mechanic, set entirely in condo Unit 2B. A short standalone game, separate from Tadhana.

## Source of truth

Read these before building anything:

- [docs/Condo time-loop horror Godot build plan.md](docs/Condo%20time-loop%20horror%20Godot%20build%20plan.md): milestones, project structure, systems, tuning values
- [docs/Condo time-loop horror lore bible.md](docs/Condo%20time-loop%20horror%20lore%20bible.md): story, time-travel rules, puzzles, open questions
- [docs/Condo floor plan.md](docs/Condo%20floor%20plan.md): room sizes, chase loops, hiding spots
- [docs/assets.md](docs/assets.md): the asset rule, and what is already downloaded

The lore bible has open questions (cult symbol, box password, phone location, names, etc.). Do not invent final answers; use clearly-marked placeholders in resources.

## Workflow

- Build **one milestone at a time** (M1 to M9 in the build plan). Each one must end playable. Stop and let the user playtest before starting the next.
- Phase 1 is **graybox only**: CSG/MeshInstance3D primitives, no imported art.
- **Assets: only Quixel Megascans and the Old Furniture Pack (BB Arts).** Many are already in `/mnt/d/projects/tadhana`; docs/assets.md lists which, and which of Tadhana's are not allowed here. Log every asset brought in there.
- Keep all story values (timers, dialogue lines, puzzle answers, AI tuning) in `.tres` resources, not in code.

## Engine

- Godot 4.x, GDScript, Forward+. Plan targets 4.8; the local editor is 4.7.1 (`godot` on PATH). Keep the project 4.7-compatible until the editor is upgraded.
- Check that scripts parse and the project imports: `godot --headless --import` (run from the repo root).
- Run the game: `godot` (or `godot --editor` to open the editor).

## Architecture rules

- `GameState` (autoload) owns every lasting flag, the current timeline and the save. `Events` is the signal bus. `Objectives` drives the HUD objective list. `Dialogue` plays subtitles.
- Every interactable reads its state from `GameState` in `_ready()`, writes changes with `GameState.set_flag()`, and never stores lasting state on itself.
- **Past and present flags:** what is set in the past shows in the present, never the other way round. `set_flag()` in the present writes to `present_flags`. Always read with `get_flag()`. Changing timeline, or loading a checkpoint, emits `flag_changed` for every flag that differs, so props only need to listen. What he must remember in both is `GameState.learn()` (emits `Events.learned`).
- Flag and knowledge keys are `String`s. Values must survive a JSON round trip (`user://checkpoint.json`): bools, numbers, strings, arrays, dictionaries. JSON loads all numbers as floats, and Vector2 etc. must be stored as plain arrays.
- Time model: the past is one continuous night that **pauses** while the player is in the present; it is never reset. Each trip resumes where the player left. Saving is **checkpoints at story beats only**; mirror travel never saves. Never save a checkpoint while the killer is chasing the player.
- The game is linear: no countdown timers. Story beats trigger the next step. The only timed wait is the police siren.
- One condo shell (`scenes/condo/condo_shell.tscn`) is shared by both timelines; past and present differ only by overlay scenes.
- Communicate across scenes through `Events`, not direct node paths.
- **Dialogue:** each conversation is a `DialogueSequence` in `dialogue/lines/<id>.tres` (`is_draft` = wording not settled), each character a `DialogueSpeaker` in `dialogue/speakers/` (names are set there). `Dialogue.converse(sequence, face)` is a conversation: the player is held, the camera turns to `face`, E or a click goes to the next line. `Dialogue.play(sequence)` is for lines said in passing: timed, the player stays in control. `Dialogue.talk(topics, face)` is a conversation where the player picks what to say: a `DialogueTopics` in `dialogue/topics/`, whose `DialogueChoice`s can need knowledge to show and teach knowledge when answered. Wait for `Events.dialogue_finished(id)`. A new sequence cuts off the one playing, and a cut-off one sends no `dialogue_finished`.
- **Wife and killer** (`scenes/npc/`) are placeholder figures; the ones that play are in `past_overlay.tscn` (the killer, `killer.gd`, is not there until the break-in), and there are copies under `Previews` in `main.tscn` (hidden; F11). Swap their `Figure` node for the real model. There, talking to the wife plays her dialogues in turn, for previewing only.
- **Present overlay** (`scenes/condo/present_overlay.tscn`): what is only in the present (her body and the occult circle under it, `occult_circle.svg`: placeholders). `present_overlay.gd` puts her on the sofa or, once `front_locked` is set in the past, on the floor by the dining table; a balcony window (`props/entry_window.gd`) then stands open: the living room's, or the bedroom's if only the first is locked. With both locked the living-room glass is broken by the latch, and the neighbor's note is there. Get the point to look at from `body_face()`. `main.gd` turns the power off there (group `house_lights`, `env_power_off.tres`); the moon (`Moon` in `main.tscn`) shines in through the balcony sliders and is aimed to light her body, so check it after moving either slider, the dining table, the sofa or the body.
- **Act 1** (`scenes/act1/`) runs until his wife leaves the unit in the past and, 15 seconds later, the power goes out; Act 2 starts with the power cut (see below). It is played in parts, run by `main.gd`:
  - **Homecoming** (`homecoming.gd`): he finds her (`body_found`), looks at the locked phone in her hand (`phone_locked_known`), takes the mirror (possible at any time) and uses it (only after `body_found`). Texts, timings and distances in `homecoming_data.tres`.
  - **First trip** (`first_trip.gd`): he warns his wife in the kitchen, then finds the mirror there too and goes back when he likes; this part ends only if he has locked the front door.
  - **Nursery search** (`nursery_search.gd`): she is still dead. He can talk to her (mirror, phone, plant), but not about the nursery key (removed 2026-12-18): how he learns where it is (`key_spot_known`) is for Act 2, and until then the nursery and the box's password in it (`box_password_known`) cannot be reached in play. If he also locked both balcony windows, the neighbor's note (`neighbor_note_known`) lets him send her to 2A: she walks out (`wife.gd`, `wife_left`); 15 seconds later (`power_cut_delay`, at least 15, user 2026-12-18; counted only in the past) the power goes out (`power_cut`) and `main.gd` moves on to Act 2. The box in the past comes with Act 2.
- **Act 2** (`scenes/act2/`), so far only part 4, **the break-in** (`break_in.gd`, timings and captions in `break_in_data.tres`; time counts in the past only): about 20 s after the power cut someone tries the front door (`Door.rattle()`, three times; it holds). About 20 s later the killer appears on the balcony by the AC units (`KillerWay/Start` in `past_overlay.tscn`), but only once the player cannot see that spot (off screen or behind a wall; glass does not hide it; user 2026-12-18), walks to the window he comes by (`EntryWindow.way_in()`), tries it (`SliderDoor.rattle()`), and if it is locked breaks the glass by the latch (`living_slider_broken`, `EntryWindow.broken_flag()`; the latch then no longer holds, but the `_locked` flags stay as they are, since the present depends on them), slides it open and walks in (`KillerWay/<window>_inside`), setting `killer_in` and emitting `killer_entered`. Then he stands still and a note says the hunt comes next. No sound yet: each sound is a caption without a speaker (`dialogue/lines/act2_*.tres`, speaker `sound.tres`, which has no name).
- **The mirror:** once taken (`mirror_taken`) it is used anywhere with Q: `Events.mirror_used`, and `main.gd` swaps the timelines. It is hidden behind the loose panel in the bedroom wardrobe (`wardrobe_panel`, built in `condo_shell.gd`) and has to be taken once in each timeline. It only shows while he uses it. Both overlays stay loaded, the other one hidden and paused. He can travel at any time, so story code must not assume the timeline.
- **Puzzle answers** are in `props/puzzle_data.tres` (the box password is a placeholder). The box (`props/cult_box.tscn`) is open in the present, locked in the past until `box_opened`.
- **Where to start:** `game_config.cfg`, `[start]`: `act` = 0 intro, 1 Act 1, 2 Act 2 (the break-in, part 4); `part` = 1 homecoming, 2 first trip, 3 nursery search (Act 1 only). `LAST_PART` in `main.gd` is Act 1's last part (the parts before it end on the mirror); `BREAK_IN_PART` starts on the power cut. Set in `main.gd` what the parts before a new one leave behind (`_set_act1_done()` for Act 2). Tests set `start_part` (0 = intro, 4 = break-in) on `main.tscn`'s root instead, and `play_story = false` for the unit without its story.
- **Pause menu** (`scenes/ui/pause_menu.gd`, Esc): stops the tree; resume, options, quit. The player's own settings (mouse speed, volume, fullscreen) are in the `Settings` autoload, saved to `user://settings.cfg`. On the HUD an objective fades after `OBJECTIVE_TIME`, and shows again while paused.
- **The objective** stays "Prevent the murder of your wife" for as long as she is dead; do not add step-by-step objectives (user, 2026-12-18).
- **Conversation options** only appear right after he does or finds something, and something in the game must point back to her (user, 2026-12-18).
- **Letters** are `LetterText` resources in `dialogue/letters/`, read full screen (`LetterView`; `on_phone` shows it on a lock screen, `PhoneScreen`); wait for `Events.letter_closed(id)`.
- **The nursery key** is under the false bottom (`props/false_bottom.gd`) of the top drawer in `props/nightstand.tscn`, which has no prompt until `GameState.knows("key_spot_known")`. Nothing teaches that yet; Act 2 will.
- **Intro** (`scenes/intro/`): runs first (start act 0). Timings, texts and its dialogue are in `intro_data.tres`. While flag `intro_playing` is on, `LabelledProp`s have no label, prompt or message. He blacks out talking to his wife (his future self taking over) and wakes up in the wardrobe holding the mirror. The last line of `intro_packed` and the first of `wife_warned` must stay the same: it is the same moment, seen twice. It ends with `GameState.clear_flags()`.

## Level building

- The graybox condo is generated from data: edit `scenes/condo/condo_layout.gd` (walls, openings, rooms, furniture, markers, lights), not nodes. `condo_shell.gd` is a `@tool` script, so the layout also shows in the editor (ceiling hidden there).
- Doors and sliders are `AnimatableBody3D`s. Animate the body's own transform, never its parent's, or its collision will not follow.
- Interactables are any node with `interact(player)` and `get_prompt()`; the player's ray finds the collider or one of its 2 parents. Physics layers: 1 world, 2 interactable, 3 player, 4 npc (solid to the player, but not to sight rays on layer 1).
- Debug builds: F9 unlocks the nursery, F10 skips the intro, F11 shows the wife and killer placeholders in the present.
- The player is 0.6 m wide: leave gaps of 0.7 m or more. `tests/m1_test.gd` walks the unit and fails if a room or key prop is cut off.

## Tests

- Each milestone gets a headless check script in `tests/`, run from the repo root, e.g. `godot --headless -s tests/m1_test.gd`. It prints PASS/FAIL lines and exits non-zero on failure. Rerun earlier ones after changes.

## Level conventions

- 1 Godot unit = 1 m. Walls 2.7 m high, 0.15 m thick. Doors 0.9 × 2.1 m.
- Graybox colours: grey = structure, blue = interactable, yellow = hiding spot, red = killer entry.

## Input actions

`move_forward/back/left/right` (WASD), `sprint` (Shift), `crouch` (C / Ctrl), `interact` (E or left click), `flashlight` (F), `use_mirror` (Q), `pause` (Esc). Mouse look is handled in the player script. When the mouse is free (after Esc), the first click only captures it again.
