# Condo time-loop horror: Godot build plan

Dec 16, 2026 · @Claude Jermaine · updated Dec 16, 2026 with design decisions

A build plan for Unit 2B (working title), the 30-minute first-person horror game set in condo Unit 2B, described in the [lore bible](https://claude.ai/artifact/Qgu48udEgozBi3jxtRCaFS) and [floor plan](https://claude.ai/artifact/Y3iSfeRicSHuqNUCerD12K), written to be handed to Claude Code one milestone at a time.

## Scope and tech choices

Build a playable graybox of the whole game first, then swap in free Megascans art once the loop is fun.

| Choice | Decision |
| --- | --- |
| Engine | Godot 4.8 stable (released December 10, 2026), GDScript, Forward+ renderer |
| Camera | First person, walk, crouch, sprint, interact with raycast |
| Length | About 30 minutes for a first playthrough |
| Structure | Linear. No countdown timers: each story beat triggers the next. The only timed stretch is waiting for the police after the call, and it is never shown. |
| Time of day | Night in both timelines. Departure is at night. |
| Power | On in the past until the wife has left; then the killer cuts it. Off for the whole present. |
| Saving | Checkpoints at story beats. Mirror travel does not save. |
| Art pass 1 | Placeholder primitives (CSG and MeshInstance3D boxes, capsules, cylinders) |
| Art pass 2 | Only free Quixel Megascans from Fab and the Old Furniture Pack (see [assets.md](assets.md)), plus simple modelled pieces where Megascans has no match |
| HUD | Objective list in the upper left; interact prompt at screen centre |
| Out of scope | Combat, inventory grids, multiple endings, voice acting beyond placeholder lines |

## Phases and milestones

Each milestone ends with something playable. Hand Claude Code one milestone at a time and playtest before moving on.

| Phase | Milestone | Done when |
| --- | --- | --- |
| 1. Graybox | M1 Player and condo blockout | You can walk the whole 2BR unit in primitives, open doors, crouch and interact with labelled boxes. |
| 1. Graybox | M2 Timelines and mirror | Using the mirror swaps past and present, each timeline pauses while the other plays, checkpoints save, and death reloads the last checkpoint. |
| 1. Graybox | M3 State and small changes | Plant, cabinets, metal shelf and calendar carry over from past to present. |
| 1. Graybox | M4 Wife and power | The wife follows her routine, brushes off his warning, and leaves for good to the neighbor; the killer then cuts the power. |
| 1. Graybox | M5 Killer | After the power cut, the executioner picks his entry from lock states, plays its sound cue, searches, chases, and kills on contact. Hiding works. |
| 1. Graybox | M6 Puzzles and ending | Nursery (picked by the killer), box, phone pattern, police call, the wait, the final chase, the wife killing the killer, Act 3 and the ending all play start to finish. |
| 2. Art | M7 Megascans pass | Graybox meshes are swapped for Megascans props and surfaces room by room, with gaps filled by simple modelled pieces. |
| 2. Art | M8 Lighting and audio | Night lighting before and after the power cut, flashlight, ambient sound, entry cues, the phone ringing. |
| 3. Polish | M9 Playtest and tune | A first-time player finishes in about 30 minutes. Hints, AI and the police wait tuned from playtests. |

## Project structure and core systems

One condo layout is shared by both timelines. A single `GameState` autoload owns every flag, and each scene reads it on load.

```
res://
  autoload/
    game_state.gd      # flags, timeline, checkpoints
    events.gd          # signal bus
    objectives.gd      # HUD objective list
  scenes/
    main.tscn          # loads condo + timeline overlay
    condo/condo_shell.tscn        # walls, floors, doors (shared)
    condo/past_overlay.tscn       # wife, lights on, killer, past-only props
    condo/present_overlay.tscn    # body, symbols, power off, present-only props
    player/player.tscn
    npc/wife.tscn
    npc/killer.tscn
    ui/hud.tscn
  props/               # interactables: door, lock, box, phone...
  art/graybox/  art/megascans/
  audio/
```

**GameState** (autoload) holds:

- `timeline`: `PAST` or `PRESENT`.
- `flags` (set in the past) and `present_flags` (set in the present, only seen there): a dictionary of booleans and small values, for example `front_locked`, `living_slider_locked`, `master_slider_locked`, `mirror_taken`, `wife_left`, `phone_taken` (and `phone_taken_present`, only in the present), `power_cut`, `killer_inside`, `nursery_unlocked`, `box_opened`, `phone_unlocked`, `police_called`, `killer_fled`, `plant_watered`, `shelf_fixed`, `cabinets` (id to open or closed), `calendar_marks` (list of stroke data).
- `player_positions`: where the player was in each timeline when he left it, so each trip resumes in place.
- `knowledge`: what the player has learned in any timeline, such as `box_password_known`. Knowledge is never lost on death.
- `save_checkpoint(id)` writes the whole state to `user://checkpoint.json` at a story beat.
- `load_checkpoint()` restores that file after a death, keeping knowledge.

**Rules for every interactable:** it reads its state from `GameState` in `_ready()`, writes changes back through `GameState.set_flag()`, and never stores lasting state on itself.

**Events** (signal bus): `timeline_changed`, `flag_changed(name, value)`, `power_cut`, `killer_entered(route)`, `player_died`, `police_called`, `siren_started`, `objective_changed`, `checkpoint_reached(id)`.

## Mirror travel and past-to-present changes

The past is one continuous night. While the player is in one timeline, the other is paused: nothing in the past moves until he comes back, and nothing is reset.

1. **Finding it:** the mirror is behind a loose panel at the back of the bedroom wardrobe (`wardrobe_panel`), in both timelines, and has to be taken once in each (`mirror_taken`). The player sees the place in the intro, when he puts the mirror back. Scrapes on the floor also give the panel away. Nothing he says does: the player has to think of it.
2. **Using it** (changed and built 2026-12-17): the `use_mirror` key (Q), anywhere, in both directions, even near the killer; not during a conversation, a letter or a scene. He brings the mirror up and looks into it, black, and he opens his eyes (`eyelids.gdshader`) where he last stood on the other side, with empty hands: the mirror only shows while he uses it. `main.gd` keeps both overlays loaded and hides and pauses the one he is not in, so the past resumes exactly as he left it.
3. **First trip:** the first arrival is in the kitchen, in front of his wife. He warns her and gets the mirror, and can stay until he uses it.
4. **Objectives:** from the warning on there is one, "Prevent the murder of your wife", for as long as she is dead. The next step is for the player to work out (2026-12-18).
5. **Returning into danger:** if the killer was chasing the player or within reach when he left, the player is killed on arrival in the past. Tune "within reach" in a resource.
6. **Death:** play a short death sting, then `load_checkpoint()`. (Built 2026-12-18 in `main.gd`: black, "He found you." from `hunt_data.tres`, then the checkpoint; the overlays and the part are built anew. Without a checkpoint, as when testing from a later part, it starts again with that part.)
7. **Memory blanks:** on arrival in the past after the first trip, play a brief disorientation effect. This sells the "blanks in memory" theme cheaply.

**Checkpoints** (user, 2026-12-23; `CHECKPOINTS`, `RESUME` in `main.gd`): homecoming (after the intro), the first trip, the power cut (Act 2), once the police are on their way (held while the killer chases him; from it the wait starts again in full), and the start of Act 3. One slot; a death goes back to the last one, with knowledge kept. Never while the killer is chasing the player, never on mirror travel. "Saving..." shows for a moment. Continue between sessions needs the title screen (not built).

**The present between trips:** the player checks what his changes in the past did, and finds clues for what to do next in the past. The present holds no cult evidence: the killer took the cult's bible out of the box, and everything else. What the present does give is the box's password, still in the open box.

**Small changes**, each a flag plus two prop variants. They show in the present the next time the player arrives there:

| Change | Past action | Present result | Flag |
| --- | --- | --- | --- |
| Plant | Water it | Alive instead of dead | `plant_watered` |
| Cabinets | Open or close any cabinet door | Same doors open or closed | `cabinets` |
| Metal shelf (balcony) | Fix it so it cannot fall | Standing instead of fallen across a balcony slider | `shelf_fixed` |
| Calendar | Draw on it | Same drawing appears | `calendar_marks` |

**Calendar drawing:** render strokes into a `SubViewport` texture on the calendar mesh. Save strokes as point lists in `calendar_marks` and redraw them in the present.

## Wife, the neighbor and power cut

**Wife** (`npc/wife.tscn`): a simple state machine on a `NavigationAgent3D`, no combat.

| State | Behaviour |
| --- | --- |
| `KITCHEN` | Idles in the kitchen. On the first trip the player has to warn her: someone is coming to kill her. She laughs it off (`wife_warned`). This is the "weird" thing she mentions in the intro. |
| `WARNED` | After the warning. She does not believe him; nothing changes. |
| `LEAVING` | After `wife_neighbor.tres`. Walks the markers of `WayOut` in `past_overlay.tscn` and out of the front door. Her phone stays behind. |
| `GONE` | Leaves the unit and does not come back while the killer hunts; she comes back only for the end of Act 2 (2026-12-23). Sets `wife_left`, which starts the killer's sequence. |

**The note** (built 2026-12-18): `NeighborNote` in `present_overlay.tscn`, there once `front_locked` is set and both balcony windows are locked, It stays there once `wife_left`, in the same place, even if her body covers it. In the past, 2A knocks and slips the same note under the door some time after the break-in, while the killer is inside (built 2026-12-18 in `hunt.gd`: about 30 s into the hunt; he stands still and listens). Reading it teaches `neighbor_note_known`, which adds the option to send her down to the delivery lounge for the package (`wife_past.tres`).

**Power cut:** after `wife_left`, the killer cuts the power after a scripted beat of 15 seconds (`power_cut_delay` in `nursery_search_data.tres`; at least 15, user 2026-12-18; it is not a countdown the player races). That is where Act 2 begins. Emit `power_cut`: turn off all `Light3D` nodes in the `house_lights` group, stop appliance hums, play a breaker clunk, switch the WorldEnvironment to the dark profile. The present always loads with the dark profile.

**Lighting setup:**

- Past, power on: warm interior lights, city glow through windows.
- Past and present, power off: moonlight and city glow only, plus the player's phone flashlight (a `SpotLight3D` on the camera).
- Graybox (phase 1): no global illumination. Direct lights and a WorldEnvironment ambient term only, with a separate environment for power on and power off. This keeps iteration fast and needs no baking.
- Art pass (M8): bake `LightmapGI` twice, once for power on and once for power off, and swap the baked data when the power is cut. The flashlight and any moving light stay dynamic. Fall back to `VoxelGI` only if lightmap bakes cause problems; it is slower to run but quicker to iterate.

## Killer AI and hide and seek

The executioner is one `CharacterBody3D` with a `NavigationAgent3D` and a small state machine. There is no arrival timer: he comes only after the wife has left, cuts the power, then enters and hunts the player from that moment until the wife kills him at the end of Act 2.

**Entry route**, chosen from lock flags at the moment he enters:

| Front door | Balcony | Route | Extra delay | Sound cue |
| --- | --- | --- | --- | --- |
| Unlocked | Any | Front door | None | Latch click, door creak in the foyer |
| Locked | | He tries it and gives up: he will not pick a lock out in the corridor, where he could be seen | | The handle catching on the lock |
| Locked | Unlocked | Balcony slider | Short | Slider rattling on its track |
| Locked | Both locked | Living-room window, breaking the glass by the latch | Longer | Glass cracking, then the latch |

Cues are positional `AudioStreamPlayer3D` nodes at each entry, so the player can hear where he is coming from. Locking both only buys time.

**States:**

| State | Behaviour |
| --- | --- |
| `CUT_POWER` | Off screen. Waits the scripted beat after `wife_left`, then emits `power_cut` (built: `nursery_search.gd`). |
| `ENTER` | Built as Act 2's break-in (`break_in.gd`): tries the front door, then the window, breaks the glass if it is locked, walks in. |
| `SEARCH` | Searches the rooms in a fixed order, nearest first: the master bedroom, the kitchen, then the locked nursery, where he kneels and picks the lock (`nursery_unlocked`). He destroys nothing. After the nursery he roams the unit and does not search it again, so the player is safe there unless seen (2026-12-19). Built (`hunt.gd`). Roaming, now and then he opens a hiding spot near where he looks (`roam_open_chance`, built 2026-12-21). |
| `INVESTIGATE` | Walks to the last noise the player made (sprinting, knocked props, doors). Built 2026-12-21 for the police call: answering, and the dispatcher's voice when he does not answer, are noises (`Events.noise_made`); he goes along his roam points to the nearest one, blade raised, looks round, opens the hiding spots near the noise (2026-12-21), and goes back to what he was doing. |
| `CHASE` | Sees the player via raycast vision cone (around 90 degrees, 12 m, blocked by walls only; he sees in the dark). Runs at slightly under sprint speed so chase loops work. Built (`hunt.gd`): walls, closed doors and furniture block his sight; closer than 1 m, or with the flashlight on, he notices from any side. He runs straight at the player, sliding along walls (no navmesh yet), and opens doors in his way. Lost, he runs to where he last saw him, looks round, and walks back along his trail to his search. |
| `KILL` | Contact, or finding the player in a hiding spot. Player dies and reloads the last checkpoint. Built (2026-12-21): contact (0.8 m); opening the spot the player is in; walking into him there; seen getting in, or with the flashlight on, he pulls him out. |
| `FINAL` | The final chase (user, 2026-12-23; built, `Hunt.final_chase()`): from the police's last call on, he knows where the player is and comes straight for him, along his roam points where a wall is in the way, opening doors; walking a little faster than the player walks (`final_walk_speed` 2.6), and if the player runs, faster than his sprint (`final_run_speed` 5.0). Hiding does not help. Reaching him is not a death: the cutscene plays (`reached_player`). The chase setting does not stop it. |
| `DOWN` | Replaces `FLEE`: the hunt is over; in the cutscene the wife kills him (`Hunt.end()`, `police_arrival.gd`). |

**Player stealth:** crouching halves noise; sprinting is loud (not built). Darkness does not hide the player. Hiding spots (built 2026-12-21, `props/hide_spot.gd`, set up from `HIDING` in `condo_layout.gd`) put the camera at a fixed spot, looking a set way, a little look-round allowed: wardrobe hidden space, under the bed, linen cabinet, coat closet, behind the kitchen island, balcony behind AC units, nursery wardrobe (behind the sofa until 2026-12-27, when the sofa went against the wall). A hidden player is found if his flashlight is on while the killer can see the spot, if the killer saw him get in, walks into him, or opens the spot (near a noise, or now and then roaming; not the nursery wardrobe nor the hidden space). Her phone works in a hiding spot. The bathroom is not a hiding spot and never locks.

**The wait and the end of Act 2 (user, 2026-12-23; replaces the totems and the signal, which were too complicated):** after `police_called` the police drive for `drive_time` (150 s, 2 to 3 minutes), never shown: no countdown, for unease. The killer hunts as before and can still catch the player. Then her phone rings (a noise) and the final chase starts (`FINAL` above); the call connects by itself: they are almost there (`call_almost_there`). When the killer reaches the player, wherever he is, hidden or not, a cutscene with no player control: by the sofa, the killer raises his blade; the wife, already behind him (she came in quietly through the front door), stabs him in the neck; he drops to the floor in front of the sofa (`Killer.fall()`). She looks at the player. The police come in by themselves; she tells them it was self-defense. Then she tells him to go back now, it is all right; he is confused. Only the mirror (Q) is left to him; with it, white light, and Act 3 (user, 2026-12-23; `act2_done`, `Player.mirror_only`). Built 2026-12-23 (`police_arrival.gd`, `ending_data.tres`, `WifeReturns` and `Arrival` in `past_overlay.tscn`; `tests/ending_test.gd`). Lines are drafts.

## Puzzles, ending and HUD

**Intro** (built 2026-12-16, revised 2026-12-18, `scenes/intro/`): on the night he leaves, he is ready to go in the master bedroom and talks to his wife in the kitchen. He blacks out on her line about the charger, the same line Act 2 opens with, in the same place. He wakes up in the wardrobe holding the mirror (click-through lines), puts it back in the compartment, says goodbye (she teases him about something "weird" he said earlier) and walks out of the front door. Black, "3 days later", then the present. All world flags are cleared at its end.

**The acts** (2026-12-18; Act 1 is complete in graybox): Act 1 runs from his homecoming until his wife leaves the unit in the past (to the neighbor). Act 2 starts with the power cut, 15 seconds after she is gone: the break-in (built), then the hunt (not built). Act 1's three parts:

**Act 1, coming home** (built 2026-12-17, `scenes/act1/homecoming.gd`): the present, power out. Objective "Find your wife"; he calls out, then the flashlight hint. Walking into the living room he sees her body sitting slumped on the sofa in the moonlight, a large occult circle on the floor under it: the camera turns to her and he speaks (click through). Sets `body_found`, objective "Investigate the murder of your wife". Her phone is in her hand, locked, with only the number of messages and missed calls (`wife_phone.tres`, teaches `phone_locked_known`). He finds the mirror in the wardrobe and uses it: black, and he is in the past. He can take the mirror before the phone or the body, but only uses it once he has found her.

**Act 1, the first trip** (built 2026-12-17, `scenes/act1/first_trip.gd`): he is suddenly in the kitchen, confused, while his wife casually talks about his trip; once he understands, he warns her (`wife_warned.tres`). Objective "Prevent the murder of your wife": he can lock the front door (`front_locked`), and this part only ends when he travels back after doing so. He needs the mirror to get back, from the same hiding place.

**Act 1, the key and the nursery** (built 2026-12-17, `scenes/act1/nursery_search.gd`): The objective stays "Prevent the murder of your wife" for as long as she is dead. Because of `front_locked` a balcony window stands open (she stays on the sofa; the dining-table place was removed 2026-12-21) (`entry_window.gd`): the living room's, or the bedroom's if only the first is locked (latches, in the past). With both locked the living-room glass is broken by the latch. Seeing her he says nothing (2026-12-21; sets `still_dead_known`). He can go back and talk to her (`dialogue/topics/wife_past.tres`). The nursery key option was removed on 2026-12-18, and later that day the key itself was dropped: the killer opens the nursery in Act 2, and the key and the false bottom were removed with the hunt. The nursery stays locked in Act 1. With the neighbor's note he sends her away (`wife_left`); 15 seconds later the power goes out (`power_cut`) and Act 2 begins.

**Act 1's new end and the new Act 2's opening** (user, 2026-12-28; built the same day; replaces the errand, the neighbor and the break-in, which stay in the code unreachable): with the front door and both windows locked, the killer comes through the nursery ceiling (`props/ceiling_hatch.gd`). In the present the panel hangs down, the nursery stands ajar, the cult's things are gone, her head is tilted; looking at the ceiling he says he has to catch him (`act2_started`), and the sub-objective "Find a way to catch the killer" shows under the objective. That night she stands still in the living room; the nursery is locked, its key left on the kitchen counter (built 2026-12-30, `props/nursery_key.gd`, `Door.key_flag`). Then the binding (built 2026-12-30): the cult's book has a binding page (`binding_known`); with salt from the kitchen and his blood he alters her ritual circle (`props/ritual_circle.gd`, `circle_altered`). It is useless: a cutscene follows at once (built 2026-12-30, `scenes/act2/binding_scene.gd`, `binding_data.tres`): the killer drops in through the ceiling, walks into the circle, nothing happens, he comes at the player, and the wife kills him before he strikes; she tells him to go back, and the mirror takes him to Act 3 (no police, no wound, user 2026-12-30). Act 3 is to become a chase and hide-and-seek with her (not designed). Start with `act = 2`, `part = 11`; `tests/binding_test.gd`. Start with `act = 2`, `part = 10`; `tests/act2_opening_test.gd`.

**Act 2, the break-in** (built 2026-12-18, `scenes/act2/break_in.gd`, part 4; start with `act = 2`): the past, the power out, she is gone, everything locked. Time only counts in the past. About 20 s after the power cut someone tries the front door: the handle catches on the lock three times (the slab jolts), with a caption. About 20 s later the killer appears on the balcony by the AC units, only once the player cannot see that spot (off screen or behind a wall, not through glass), so he is never seen popping up; walks to the window he comes by (`EntryWindow.way_in()`; the living room's, since both are locked) and tries it twice. Then he breaks the glass by the latch (`living_slider_broken`), reaches in, undoes the latch, slides it open and walks into the living room (`killer_in`, `killer_entered`), and the hunt begins. The present stays as it was: there that window has always been broken. Timings and captions are in `break_in_data.tres`; the captions (`dialogue/lines/act2_*.tres`, no speaker) stand in for sound until M8. How he gets onto the balcony does not matter (user, 2026-12-18): he is just there.

**Act 2, the hunt** (decided 2026-12-18; built the same day, `scenes/act2/hunt.gd`, part 5; start with `act = 2`, `part = 5`): he searches the master bedroom, the kitchen, then the nursery: he kneels at its door and picks the lock with his lockpick. He destroys nothing in the past; the player gets into the nursery after he has moved on and sees it as it was. While he picks it, 2A knocks: startled, he goes to the peephole, ready to kill whoever is there; the neighbor leaves, he goes back to the lock, and misses the note that comes under the front door meanwhile. He does not pick the front door because out in the corridor he could be seen (why he gave up on it in the break-in). The front door gets a peephole: the player can look through it into the corridor (a mechanic only; nothing is scripted to be seen yet; `props/peephole.gd`). The nursery key is dropped and removed. Built: his route is the markers under `KillerWay/Hunt` in `past_overlay.tscn` (actions in their metadata); after the nursery he pulls its door to without locking it and roams the unit, looking for the wife, at random between the points under `KillerWay/Roam` (user, 2026-12-18). Timings, sight, chase and captions are in `hunt_data.tres`. From then on he does not search the nursery, so the player is safe there unless seen; seen, he is followed in. The box, the cult's bible, her phone and the police call are built (2026-12-19; `tests/phone_test.gd`). Built 2026-12-21: noise (`INVESTIGATE`), hiding spots and the killer opening them. What follows the call: the wait and the end of Act 2 (2026-12-23, below).

**The present once she has left** (decided 2026-12-18; built the same day in `present_overlay.tscn`, `Door.present_ajar_flag` and `scenes/act2/aftermath.gd`; placeholders: the debris, the draft lines): from `wife_left` on, the present is the night where she was out when he broke in. She lies dead by the front door (he waited for her to come back). The nursery stays locked until the killer picks its lock in the past (`nursery_unlocked`); from then on its door stands slightly open (he forgot to lock it). The room is ransacked, with the open, empty box and its password, and what is left of the cult's things: the circle, the symbol on the wall, candles, torn pages. The nursery is always intact in the past and always ransacked in the present; the order he sees them in is up to the player. Her phone lies where she left it (cracked, glitchy; the killer has no interest in it). The package she fetched from the delivery lounge lies beside her body, torn open by the killer (what was in it stays a mystery). The neighbor's note is still in its place, even if her body covers it.

**Starting later:** `act` (0 intro, 1 Act 1) and `part` (1 to 3) in `game_config.cfg`. What each part leaves behind is set in `main.gd`.

**Critical path of the winning run:**

1. Find the mirror in the master bedroom, in the present.
2. Warn the wife in the kitchen; she brushes it off.
3. Lock the door and the window; find the neighbor's note in the present; send her down to the delivery lounge for the package it mentions. Her phone stays behind.
4. The killer cuts the power, comes in and starts hunting. Steps 5 to 10 are all done while he hunts.
5. In the present, after she has left: she lies dead by the front door. Once the killer has picked the nursery lock in the past: the nursery stands ajar, ransacked. Learn the box's password there.
6. In the past, keep out of the killer's way while he searches; once he has picked the nursery lock and moved on, slip in and learn the cult lore.
7. Open the box with the signs found in the present (a dial of six occult signs, user 2026-12-28). Inside (built 2026-12-28): her diary, four pages, lying on the bible; its last page is the child's supposed birthday, the phone's passcode. Inside is the cult's bible; its front cover shows the occult sign (no longer the phone's lock: that is a passcode since 2026-12-28).
8. Take her phone from the bedroom nightstand (possible as soon as she has left) and unlock it with the occult sign. R takes it out anywhere.
9. Call the police.
10. Survive until the police come; when they are almost there the killer comes for him, and the wife kills the killer (end of Act 2; user 2026-12-23).
11. Act 3, the finale (rebuilt 2026-12-30, `scenes/act3/act3.gd`, `tests/act3_test.gd`): only the present, no mirror. In the dark (the power stays out, user 2026-12-30). He wakes hidden in the coat closet, she outside calling him, then listening at its door (he holds his breath, Space); then she hunts him through the unit (Act 2's `Hunt`, run in the present, `wife_hunt.tscn`), calling to him now and then. Added to the hunt for her (user, 2026-12-30; `act3_hunt_data.tres`, `tests/act3_hunt_test.gd`): guarding (back to the front door, `ByDoor`, and the living room, `SofaFront`, every two places), close calls (state `LINGER`: she stops outside his spot and listens; breathing, he is found; `Player.holding_breath`, `breath_time`, a gasp is a noise), remembering (caught in a spot, she always opens it after), escalation (`Hunt.escalate()`: the drawer, the keypad, the first chase; faster, opening more, silent from level 2), the flashlight seen from 14 m (8 m without), noise makers (`props/noise_maker.gd`: the alarm clock, the kitchen tap; she turns them off) and the keypad's beeps. The front door's keypad wants the code on her purchase order, hidden in the TV console's drawer (`props/stash.gd`); the door open, black, the end. The old Act 3 described next is replaced.
11. Act 3, the conclusion (designed 2026-12-23, not built): back in the present she is alive and never lets him out of her sight; the front door is locked (in the present by a code lock, user 2026-12-24). Built 2026-12-23 (`scenes/act3/`, `tests/act3_test.gd`): he wakes on the sofa in light, she in the kitchen watching him; the mirror takes him beside her on the sofa, the TV on, the day after the incident. He talks with her, learns who she is and lets slip that he wants to get away from her (no divorce, user 2026-12-24), checks the pot for her while she locks herself in the master bedroom texting the locksmith; then she blocks the front door and peeks in at him from the doorways, her phone left on the bedroom nightstand; he unlocks it with the pattern he knows and reads the code of the front door's new keypad in her messages, and finds the mirror on the nursery crib to come back. He enters the code in the present and opens the front door: a cutscene, he is hit on the head, the end. No chase, no puzzles beyond the code (the key under the pillow was dropped, user 2026-12-24).

**Puzzle implementation:**

| Puzzle | Interaction | Answer source | Sets |
| --- | --- | --- | --- |
| Nursery | None: in the past the killer picks the lock during the hunt; in the present it stands ajar once he has (key dropped 2026-12-18) | None | `nursery_unlocked` |
| Box (built 2026-12-19; dial 2026-12-28) | Close-up UI: a dial of six occult signs (`DialLockView`); four signs in order | Present: in the box itself, which stands open and empty there | `box_opened` |
| Phone (built 2026-12-19; passcode 2026-12-28) | Six-digit passcode pad (`PasscodePad`); codes can be entered at any time; the right one opens it whether or not he has found it | The day their baby was supposed to be born, MMDDYY (`phone_code`, placeholder; the last page of her diary in the box) | `phone_unlocked` |
| Police call (built 2026-12-19, reworked 2026-12-21/23) | Emergency in the phonebook of the unlocked phone, nothing to dial. The phone comes up in his hand ("Connected"); R puts it down and up again while the call stays on (up, he cannot look round; down, it is at his ear, its bottom just in view at the bottom right; user 2026-12-23). When the call ends it is put down. The dispatcher asks three questions, he answers each with R, phone up or down, and each answer is a noise the killer comes to check. Unanswered, the dispatcher asks again, louder. It always goes through, hidden too (the signal was removed 2026-12-23). The call goes on in the present, waiting. | None | `police_called` |

Store the answers in one `puzzle_data.tres` resource so they can change without touching code. The box password and the rest of the box's contents are still open in the lore; a placeholder is fine for the graybox.

**Ending:** Act 2 ends with the wife killing the killer (above). Act 3 (lore bible step 11): the present, the wife watching him, one trip to the day after, the code in her messages, and the front door, where she always wins (user 2026-12-23).

**HUD** (`ui/hud.tscn`, a `CanvasLayer`):

- Upper left: objective list from `objectives.gd`. Each shows for a while and fades, and shows again while paused (Esc: resume, options, quit). One current objective in bold, finished ones fade out. Examples: "Find out what happened", "Get her out of the unit", "Open the box", "Unlock her phone", "Call the police", "Survive until the police arrive".
- Centre: small dot and an interact prompt when the raycast hits an interactable.
- Timeline indicator: a subtle tint or icon showing past or present.
- No health bar; one hit kills.

## Graybox and Megascans art plan

**Graybox (phase 1).** Build the shell from the floor plan's layout section at 1 Godot unit = 1 m, walls 2.7 m high and 0.15 m thick, doors 0.9 x 2.1 m. Use CSG boxes for walls and big furniture, then convert to meshes once the layout is final. Colour-code: grey for structure, blue for interactables, yellow for hiding spots, red for killer entries.

| Room | Size (m) | Graybox contents |
| --- | --- | --- |
| Master bedroom | 3.6 x 4.8 | Bed, built-in wardrobe with hidden space, dresser, mirror behind the wardrobe's false back, nightstand, balcony slider |
| Nursery | 3.4 x 3.6 | Crib, ritual circle decal, box (past: locked, holds the cult bible; present: open, empty except the signs scratched inside the lid), wardrobe, locked door |
| Bathroom | 2 x 3.6 | Shower, toilet, vanity, door that never locks |
| Kitchen | 3 x 4.8 | L counter, island, fridge, calendar on wall |
| Hallway | 5.4 x 1.2 | Linen cabinet |
| Foyer | 2.8 x 4.2 | Front door with lock, coat closet |
| Living and dining | 9.2 x 4.2 | Sofa, TV console, dining table, water dispenser, plant, body spot (present) |
| Balcony | 1.4 x 8.2 | AC condensers, laundry rack, metal shelf, two sliders |

**Megascans (phase 2).** Megascans became free again on Fab in November 2026, and coverage says the whole library of about 23,000 assets is now free. Before downloading, check that each Fab listing shows a free price and the Standard license, and keep a log of every asset used. Download as FBX or glTF with 2K textures for most props (4K only for hero items like the mirror), and let Godot import them.

Megascans is strong on scanned surfaces, small props, food and plants, and weak on modern furniture and appliances. Plan for that:

| Room | Megascans can cover | Gap: model simply and texture with Megascans surfaces |
| --- | --- | --- |
| All rooms | Floor tiles, wood flooring, plaster and painted walls, concrete ceiling, fabric and leather surfaces, dust and stain decals | Walls, doors, door frames, windows, sliders, light switches, outlets |
| Master bedroom | Books, bottles, candles, clothes and fabric scans, small decor | Bed, built-in wardrobe, dresser, the ancient mirror frame (or find an antique scan) |
| Nursery | Toys and fabric scans if available, candles, bones or occult-feeling debris, chalk and paint decals for the ritual circle, old books for the cult bible | Crib, box, wardrobe |
| Bathroom | Ceramic tiles, toiletries, towels, grime decals | Toilet, sink, shower, vanity cabinet |
| Kitchen | Food, dishes, cutlery, jars, bottles, cleaning items | Counters, cabinets, fridge, stove, calendar |
| Living and dining | Plants (Megaplants), books, rugs, cushions, glass and ceramics | Sofa, TV, console, dining set, water dispenser and jug, phone |
| Balcony | Potted plants, concrete, rust and grime decals | AC condensers, laundry rack, railing, metal shelf |
| Present only | Blood and stain decals, debris, scattered items | Body (simple mannequin), police tape |

Keep every gap item as a simple low-poly model so the art pass stays small, and swap graybox meshes room by room.

## Handing this to Claude Code

1. Create an empty Godot 4.8 project and a git repository, and add a `CLAUDE.md` that points to this plan and the lore bible.
2. Give Claude Code one milestone per session, for example: "Build M2 from the plan: mirror travel and checkpoints. Keep everything graybox."
3. Ask it to keep all story values (lines, puzzle answers, AI tuning, the police wait) in resources, not in code.
4. After each milestone, playtest in the editor and note what felt wrong before starting the next.
5. Before the art pass, have Claude Code list every graybox mesh by room so it can be matched to the Megascans table above.

## Sources

- [Godot 4.8 stable release coverage](https://www.warp2search.net/story/godot-48-stable-release-putting-all-the-pieces-together-lands-december-10-2026/)
- [Epic has made Megascans free again, CG Channel](https://cgchannel.com/2026/11/epic-has-made-megascans-free-again-for-good-this-time)
