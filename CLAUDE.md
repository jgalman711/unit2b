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
- Flag and knowledge keys are `String`s. Values must survive a JSON round trip (`user://checkpoint.json`): bools, numbers, strings, arrays, dictionaries. JSON loads all numbers as floats, and Vector2 etc. must be stored as plain arrays.
- Time model: the past is one continuous night that **pauses** while the player is in the present; it is never reset. Each trip resumes where the player left. Saving is **checkpoints at story beats only**; mirror travel never saves. Never save a checkpoint while the killer is chasing the player.
- The game is linear: no countdown timers. Story beats trigger the next step. The only timed wait is the police siren.
- One condo shell (`scenes/condo/condo_shell.tscn`) is shared by both timelines; past and present differ only by overlay scenes.
- Communicate across scenes through `Events`, not direct node paths.
- **Dialogue:** each conversation is a `DialogueSequence` in `dialogue/lines/<id>.tres` (`is_draft` = wording not settled), each character a `DialogueSpeaker` in `dialogue/speakers/` (names are set there). `Dialogue.converse(sequence, face)` is a conversation: the player is held, the camera turns to `face`, E or a click goes to the next line. `Dialogue.play(sequence)` is for lines said in passing: timed, the player stays in control. Wait for `Events.dialogue_finished(id)`. A new sequence cuts off the one playing, and a cut-off one sends no `dialogue_finished`.
- **Wife and killer** (`scenes/npc/`) are placeholder figures, under `Previews` in `main.tscn` (hidden; F11) until M2 makes the past overlay. Swap their `Figure` node for the real model. Talking to the wife plays her dialogues in turn, for previewing only.
- **Intro** (`scenes/intro/`): runs first (`play_intro` on `main.tscn`'s root turns it off; tests do). Timings, texts and its dialogue are in `intro_data.tres`. While flag `intro_playing` is on, `LabelledProp`s have no label, prompt or message: **nothing may comment on the mirror**. It ends with `GameState.clear_flags()`.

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

`move_forward/back/left/right` (WASD), `sprint` (Shift), `crouch` (C / Ctrl), `interact` (E or left click), `flashlight` (F), `pause` (Esc). Mouse look is handled in the player script. When the mouse is free (after Esc), the first click only captures it again.
