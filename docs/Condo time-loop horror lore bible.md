# Condo time-loop horror: lore bible

Dec 15, 2026 · @Claude Jermaine · updated Dec 16, 18 and 19, 2026 with design decisions

## Premise

A man comes home at night from a 3-day business trip and finds his wife dead in the living room of their condo, with occult symbols near her body. While investigating, he finds an ancient occult mirror that sends his mind back into his own body on the night he left, and he tries to change what happens.

The truth he uncovers: after their child died, his wife turned to a cult. She was trying to leave it, and in this cult leaving means death. The killer is the cult's executioner, and he hunts the husband too.

- **Genre:** first-person supernatural horror with a time-loop mechanic. Working title: Unit 2B.
- **Length:** about 30 minutes.
- **Engine:** Godot.
- **Core loop:** learn in the present, act in the past, see the result in the present.
- **Structure:** linear. No countdown timers; each story beat triggers the next.
- **Project note:** a short standalone game, separate from the larger game Tadhana.

## Setting

The whole game takes place in Unit 2B, a 2-bedroom condo unit in the Philippines, about 108 square meters, built with two chase loops and many hiding spots. Both timelines are at night.

| Room | Role in the game |
| --- | --- |
| Master bedroom | Where the mirror is hidden, in the wardrobe. The built-in wardrobe has a narrow hidden space behind its back panel, used for hiding. |
| Nursery (second bedroom) | Their dead child's room. Baby things and ritual circles. Holds the cult lore and the box. Locked; in the past the killer picks the lock during the hunt. In the present, once he has, it stands slightly open and ransacked. |
| Bathroom | An ordinary room. Its door never locks. |
| Living, dining and kitchen | Where the wife spends her evening and where her body is found in the present. Water dispenser, calendar and plant are here. |
| Front door | Killer's first choice of entry. He will not pick its lock: out in the building's corridor he could be seen (2026-12-18). So once it is locked he does not come in this way. It has a peephole: he can look through it into the corridor (a mechanic only, for now). |
| Balcony | Killer's entry if the front door is locked. A metal shelf stands here. |

Two timelines share the same layout:

- **Present:** night, 3 days later. The power is out, so the unit is lit only by flashlight, moonlight and city glow. The killer has taken the cult's bible and every other piece of evidence of the cult. The crime scene and small details change after each trip to the past.
- **Past:** the night he left for the trip. Power is on at first. On the original night, the killer cut the power while the wife was still inside, then killed her; that is why the present has no power. Once the player gets her out of the unit, the killer cuts the power after she has left.

Full layout with room sizes, chase loops and hiding spots: [Condo floor plan](https://claude.ai/artifact/Y3iSfeRicSHuqNUCerD12K).

## Characters

- **The husband (player):** comes home from a 3-day business trip to find his wife dead. Only his mind travels, so in the past he is inside his own body. He never opened the nursery door after their child died; he has his own grief, and he knows nothing about the cult until he investigates. Name not set yet.
- **The wife:** turned to the occult after their child died. She later tried to leave the cult, and leaving means death. She does not believe the husband when he warns her about the murder. In the end she shows a dark side: she is capable of killing. At the end of Act 2 she kills the killer, coldly, and calls it self-defense; in Act 3 she is the final horror the player has to survive (user, 2026-12-23). What Act 3 shows of her (user, 2026-12-23): a member of the cult, used to killing, obsessed with the idea of a happy family. His letting slip, the day after that night, that he wants to get away from her is what turns her: caring and creepy at once, she will not let him out of her sight, and she will not let him leave. Name not set yet.
- **The killer:** the cult's executioner, sent to kill her for trying to leave. He is hostile to the player as well: he can kill him, and he is the presence that haunts the player in the past. He sees in the dark. Identity not set yet.

## Story

**Intro, the night he leaves (3 days before the present; revised 2026-12-18).** It opens in the master bedroom: he has changed and packed. He goes to his wife in the kitchen, and in the middle of their talk, just after she asks about his charger, he blacks out. This is his future self taking over his body (step 3); the game does not say so. He wakes up in front of the bedroom wardrobe with a mirror in his hands and a secret compartment open in front of him. He remembers nothing and never knew the compartment was there. Confused, he puts the mirror back. Then he says goodbye: she teases him about something "weird" he said earlier and promises that nothing bad will happen. She never says what it was, and for him the last thing she said was about the charger. It ends when he walks out of the front door. Then "3 days later" and the story below.

**Acts (2026-12-18):** the intro; Act 1, from his return until the power goes out after his wife leaves the unit (steps 1 to 6); Act 2, the hunt, from the power cut (step 7).

1. **Present, the return.** The husband comes home at night. The power is out. His wife is dead, sitting slumped on the living room sofa, with an occult circle on the floor under her. In her hand is her phone (2026-12-18; it replaces the letter in blood). It is cracked and glitchy (2026-12-18). It is locked with a six-digit passcode (user, 2026-12-28; it replaces the pattern): the day their baby was supposed to be born (draft; the date is a placeholder, and he finds it on the last page of her diary in the box). The lock screen only says how many messages and missed calls there are (3 and 8). They can be read once the phone is open (Act 2). Nothing on it points to the mirror.
2. **The mirror.** Nothing tells him about it: the player has to remember the one he woke up with that night, and where he put it: the compartment behind the bedroom wardrobe. From then on he has it. The nursery is locked.
   **Once she has left the unit in the past (2026-12-18),** the present changes: with her out when he broke in, the killer's night went in a different order. He searched the unit, picked the nursery lock, waited for her to come back from the delivery lounge and killed her by the front door; only then did he destroy the cult's things. This time he forgot to lock the nursery behind him: from the moment he has picked its lock in the past, its door stands slightly open in the present; before that it is still locked. Inside it is ransacked. The box is open and empty: the killer has taken the cult's bible out of it, along with the books and papers that mattered. The box's password is still in the box. What is left are the ritual circle, the symbol on the wall, candles and torn pages (2026-12-18). The nursery is always intact in the past and always ransacked in the present; which he sees first is up to the player. Her phone lies where she left it: the killer has no interest in it. The package she fetched lies beside her body: the killer tore it open (2026-12-18; what was in it stays a mystery). The neighbor's note is still where it lies in the other presents, inside the front door, even if her body covers it.
3. **First trip.** The mirror sends his mind back to the night he left. He is suddenly in the kitchen, in front of his wife, who is asking about his charger: the moment he blacked out in the intro (2026-12-18).
4. **The warning.** He does not understand it: for him it is three days later. She casually talks about the trip he has to leave for. Only then does he realise that it has not happened yet, and warns her that someone is coming to kill her. She thinks he had a bad dream. The circle is not mentioned (2026-12-17).
5. **The loop closes.** This is the "weird" thing she meant in the intro, and the player realises it here: she had already been warned that night, by him. Nothing is said about the nursery key on this trip. Before he leaves he locks the front door himself (2026-12-18). The killer will not pick it: out in the corridor he could be seen. He takes the mirror from its hiding place and uses it, hoping that he has saved her. That ends the blackout: his body is left holding the mirror, which is how he wakes up in the intro. But she is still dead: telling her is not enough.
   **The first change (2026-12-18).** The present is different, and he did it. The living room's balcony window stands open: with the front door locked, the killer came in that way. She is still dead on the sofa, the circle under her (2026-12-21: she no longer moves to the dining table; her body stays where it is and changes in small, wrong ways as he makes progress that night, a corrupted sacrifice; the poses are not decided). He says nothing (2026-12-21). If he goes back without locking the door, nothing has changed. His past self still leaves for the airport by that door; she locks it again behind him, as he begged her to.
   **Locking the windows too (2026-12-18).** The balcony has two windows, the living room's and the master bedroom's. With one of them locked, the killer comes by the other, which then stands open. Only with both locked does he break in: a hole in the living-room glass by the latch, just big enough for a hand, and that window open. She is dead each time. Nothing he locks keeps the killer out, so he has to find another way: getting her out of the unit.
   **Asking her (2026-12-17).** He goes back to the same night, just after the warning. Now he can talk to her freely, picking what to say from a list. He does not ask her about the nursery key (that option was removed 2026-12-18, and the key itself was dropped: the killer picks the nursery lock in Act 2).
   **The ceiling (user, 2026-12-28; replaces the broken glass and the neighbor's note).** Locking the front door and both balcony windows does nothing to save her: nothing is forced, and she is still dead. The killer came in through the access panel in the nursery ceiling, over the cabinet he stepped down on. In the present the nursery door stands open, the panel hangs down from its frame, with dust under it and a shoe print on the cabinet; the cult's things are gone from the nursery (he took them; the shelf and the box stay), and her head lies tilted differently, the first change in her body. Nothing he can do closes the ceiling (the screws and the screwdriver were dropped, user 2026-12-28). Looking at it he understands (draft): "He came down through the ceiling. Locking him out won't save her. I have to catch him." That is the end of Act 1; the objective stays, with a sub-objective under it: "Find a way to catch the killer". **Act 2 opens** (user, 2026-12-28): that night she has gone from the kitchen to the living room and stands there still, saying nothing. The nursery is locked that night, but she has left its key on the kitchen counter, where she stood (user, 2026-12-30): he takes it and unlocks the nursery with it. Nothing tells him what it opens. **The binding (user, 2026-12-30):** the cult's book in the box has a page on binding: a rite for members who turn from the cult and for the ones sent after them (drafts: "Break the circle of returning with salt. Close it again with the blood of the one who asks. Whoever of us steps into it is held there, and cannot raise his hand."). Once he has read it, he alters her ritual circle in the nursery: salt from the kitchen, and blood from his own hand. The binding is useless to begin with (user, 2026-12-30): right after he alters the circle, something moves in the ceiling, the panel drops and the killer drops in onto the cabinet. He walks into the circle and nothing happens. He comes at him, his blade raised; before he strikes, she, come in behind him, stabs him in the neck. She looks at him and tells him to go back. No police: they were never called in this story (user, 2026-12-30). Act 3 starts from here: the result of the build-up, a chase and the most horrifying hide-and-seek, with her (to be designed). The time-capsule key (hidden in a tin box behind the wardrobe) was dropped the same day. The errand below, the neighbor and the break-in are being replaced (user, 2026-12-28); Act 2 becomes build-up, the killer in the unit only briefly at its end, killed by her at once.
6. **Getting her out (2026-12-18; replaces the water dispenser).** Breaking the window made noise. So once he has locked the door and both windows, the present has a note on the floor inside the front door, from the neighbor in 2A: they heard glass break and knocked, and they saw a package for them down in the building's delivery lounge (2026-12-18). He uses it three days before it was found: "There's a package for us in the delivery lounge. Can you go get it?" She goes down to fetch it, and leaves her phone behind, charging on the bedroom nightstand (2026-12-19). Act 1 ends when the power goes out (step 7).
   **The same note in the past (2026-12-18):** 2A comes to the door that night too, while the killer is picking the nursery lock. At the knock he is startled, goes to the peephole and gets ready to kill whoever is there. The neighbor leaves. He goes back to the lock, and while he is busy with it the note comes under the door: he never sees it.
7. **Power cut.** About 15 seconds after she has left (at least 15; 2026-12-18), the killer cuts the electricity. Act 2 begins here. **The break-in (2026-12-18):** in the dark, after a while, someone tries the front door; the handle catches on the lock he turned. Some time later the killer is on the balcony. He tries the living-room window, then breaks the glass by the latch, reaches in, opens it and steps in: the broken window the player has seen in the present. How he got onto the balcony does not matter (2026-12-18): he is just there by the AC units, and the player never sees him arrive. Then he starts hunting the player. Everything from here on is done while he hunts.
   **The hunt (2026-12-18):** he searches the rooms one by one, nearest first: the master bedroom, then the kitchen, then the locked nursery, where he kneels and picks the lock. He looks round the nursery and leaves it, then roams the unit, looking for the wife. He destroys nothing yet: he only does that once he has killed her. The player has to keep out of his way.
8. **The nursery.** (Old Act 2.) There is no key for him to find (dropped 2026-12-18; in the new Act 2 she has it, 2026-12-28, see the ceiling paragraph above). Once the killer has picked the lock and moved on, the player slips in and sees the room as it was before it was ransacked: the baby things, the cult's things and the locked box. Everywhere are traces of the rituals she did to bring their daughter back: the child's dress laid out in the circle, candles, a bowl, and her diary, one page for now (2026-12-19). The killer does not search it again, so the player is safe in here unless the killer sees him (2026-12-19).
9. **The box and the phone.** He opens the locked box with the signs he found in the present (its lock is a dial of six occult signs; user, 2026-12-28). Inside (user, 2026-12-28) her diary lies on the bible: the baby, the loss, the cult's promise, and on its last page the day the baby should have been born, which unlocks her phone. Inside is the cult's bible, and its front cover carries the cult's occult sign. (Until 2026-12-28 the sign was her phone's unlock pattern; the phone now has a passcode, and the box's place in the story is being reworked with Act 2.) He unlocks her phone and calls the police: there is nothing to dial, Emergency is in the phonebook. **The call (2026-12-21):** with the phone in his hand (it shows "Connected"; 2026-12-22) he has to whisper answers to the dispatcher's questions, and the killer hears each one; if he waits too long, the dispatcher calls out louder. The dispatcher's lines are drafts. Besides that the phone only has her messages (2026-12-19). It only works that night: in the present no call goes through (draft).
10. **The wait, and the wife (user, 2026-12-23; replaces the totems and the signal: too complicated).** Once he has called, the police are on their way and he has to survive until they come. He is never told how long (2 to 3 minutes): the unease is the point. The killer hunts as before. Then the police call one last time: her phone rings, and the ring gives him away. From then on the killer knows where he is and comes straight for him, walking, or running if he runs; hiding does not help. The dispatcher says they are almost there. When the killer reaches him he raises his blade to stab him, and the wife, who has come back in quietly, stabs the killer in the neck from behind. He drops to the floor in front of the sofa. Without a word she looks at her husband. Then the police come in, and she tells them flatly that it was self-defense. Then she turns to him: he can go back now, it is all right. He does not understand. There is nothing left for him to do but use the mirror (the screen says to press Q), and as he does, white light (user, 2026-12-23). That ends Act 2. All lines are drafts. Why she came back just then is not decided.
11. **Act 3, the conclusion (user, 2026-12-23; not built).** The last act: time travel stays the main mechanic, but there are no more puzzles to solve beyond one code, and no chase. The killer does not come back: she killed him at the end of Act 2.
    - **The finale (user, 2026-12-30; replaces the present and the day after below).** Act 3 is the result of Act 2's build-up: a hide-and-seek with her, in the present only, without the mirror and without trips to the past. The unit is dark: the wire the killer cut that night was never fixed (user, 2026-12-30). He wakes hidden in the coat closet; she is right outside, calling him ("I know you're in here."), then steps up to its door and listens, and he has to hold his breath. Then she searches the unit for him, calling to him now and then as she goes (drafts: "I'm not angry.", "Where would you even go?"). She always comes back to the front door and the living room. His flashlight she sees from any side, and from farther. Passing close by where he hides, she may stop, whisper ("I can hear you breathing.") and listen: he holds his breath until she goes, and sometimes she pulls the door open anyway. Where she has found him once, she remembers, and looks there whenever she passes. The closer he gets to getting out (the drawer opened, the keypad tried, the first chase), the harder she hunts: faster, opening more, and at last she goes silent. Caught, he is back at the start of the act. All he has to do is get out through the front door, but it has a keypad now, whose keys beep: the code is on a purchase order she made two days ago for the keypad, hidden in the TV console's drawer. To get her away from the door he makes noise elsewhere: the alarm clock in the bedroom, the kitchen tap; she goes and turns them off. Why she hunts him (the lore drop) is to come in her words or letters. What happens once he is out is open (a draft "The End" for now). The old Act 3 below (the reunion, the day after, the pot, the peeking, the code in her messages, the blow at the door) is no longer played.
    - **The present.** After the end of Act 2 he is back in the present, three days later, and something has changed: she is alive and home. Light comes in as he arrives there, the first time after the killing; he wakes sitting on the right of the sofa, and she stands behind the kitchen counter, as at the start of Act 1 (user, 2026-12-23). She looks at him constantly and does not want him out of her sight. Talking to her (user, 2026-12-24) is plain conversations, no options: at first he is happy, she is alive, it worked; he has still not confirmed her ties to the cult. Once he has found the front door locked he asks her where the key is: "Not after what you said to me that day." He wonders what he said that day, and that he has to find the mirror: the answer is in the past, and finding the mirror becomes his objective. He has woken without it: she hid it in the nursery crib the day after, and three days later it is still there. All lines are drafts. The front door is locked, with a keypad. He does not know why she is like this.
    - **The mirror.** He can use it freely, in front of her too (she knows the mirror but not its powers). He has to get to it, or simply use it, to find out what happened. It never worked for her because it does not work for anyone with malice (user, 2026-12-23).
    - **The past: the day after the incident**, in the evening (user, 2026-12-27; not the night itself; a trip may arrive at a different moment). The lamp and the TV light the living room, the kitchen light is on for her pot; the rest of the unit is dark. She has hidden the mirror there, since it is an occult item, and he does not know where: to come back he has to find it again. He arrives sitting on the sofa beside her while she watches TV (user, 2026-12-23). She put the mirror away in the nursery, on the crib, so he has to go back there. It is not hidden carefully: going into the nursery is enough to find it, in both timelines (user, 2026-12-24). There he learns who she is (the cult, the killing, her idea of a happy family).
    - **Leaving her (user, 2026-12-23; revised 2026-12-24: no divorce).** In the past he talks to her, one conversation that flows on its own, no options: the long night with the police, what he saw in the nursery, the people who "listened" after they lost their daughter and said she could come back, the killer come because she wanted out, and that he was not the first to try to take what is hers. Shaken, he says he needs some time, somewhere else, to think. He never says he is leaving her; it is only implied, and she hears it. That is what turned her: the player learns that he caused the present he came from.
    - **The front door's code (user, 2026-12-24; replaces the key under the pillow).** In the present the front door has a keypad: she had a code lock put in. That day the front door is locked too, but he never finds that out: trying to go, he stops himself, before their talk because he has to talk to her, after it because she asked him to watch the pot (user, 2026-12-24). After their talk she gets up, asks him to check the pot she has on, and goes into the master bedroom with her phone, locking herself in: she is asking a locksmith for the keypad, today, and gives the code. Once he has checked the pot she is standing at the front door, blocking it, and the bedroom is open again: she has left her phone on the nightstand to charge. From then on, when he is in a room, her head peeks in round the doorway, and when he looks she pulls back; going out he finds her standing at the door as before (user, 2026-12-24). In the present she stays in the kitchen. Once each conversation is over (the day after, their talk; in the present, the code) she cannot be talked to any more (user, 2026-12-24). He already knows its passcode, so he can read her messages there, and the code is in them. He enters it in the present. The code itself is a placeholder.
    - **The end: she always wins.** With the code he opens the front door, and she catches him: a cutscene, he is hit on the head (user, 2026-12-23). The end. (Built: he sees the corridor, she is behind him, the blow cuts to black, then "The End"; what shows after the blow is a draft.)

## Time travel rules

The ancient mirror is an occult item, and the only way to move between past and present. The same mirror exists in both timelines.

- **Discovery:** nothing in the present points to the mirror; the player remembers it from the intro (2026-12-18). It is a cult item and she keeps it hidden in the compartment behind the wardrobe. He has seen it once, on the night he left, when he woke up with it in his hands, but he does not know what it is.
- **Mind only:** only his mind travels. Nothing physical comes with him.
- **Using it:** he looks into the mirror, everything goes black, and he opens his eyes on the other side, where he last was there (2026-12-17). Once he has it he uses it whenever and wherever he likes.
- **First arrival in the past:** in the kitchen, in front of his wife. He does not have the mirror there yet: it is in the same hiding place. Taking it does not send him back; he stays as long as he likes and uses it when he is ready. From then on he has it in both timelines.
- **In danger:** it also works with the killer close by.
- **Arrival times differ:** a trip does not have to arrive at the same moment as the one before. The first arrives at the moment of the blackout in the intro; the second shortly after the warning.
- **Time pauses:** from the second trip on, while he is in one timeline, the other is paused. The past is never reset: each trip back resumes at the exact moment and place he left, and everything he changed is still changed.
- **Leaving in danger is fatal:** because the past is paused, escaping to the present does not save him from the killer. If the killer was on him when he left, he is killed the instant he returns to the past.
- **Saving:** the game uses checkpoints. Travelling through the mirror does not save. Checkpoints (2026-12-23): after the intro, before the first trip, at the power cut, once the police are on their way, and at the start of Act 3.
- **The present between trips:** the player checks what his changes in the past did, and finds clues for what to do next in the past.
- **Death:** if he dies in the past, he also dies in that present. The player restarts from the last checkpoint.

## The nursery and the cult

The second bedroom was meant for their child. After the child died, the wife turned to the occult, and the room now holds baby things and ritual circles. The husband never opened the door because of his own grief.

- **Locked.** The wife has the key; the player never gets it (the key under the nightstand's false bottom was dropped 2026-12-18).
- **In the past** the killer opens it during the hunt: he kneels and picks its ordinary lock. He leaves everything as it is for now.
- **In the present** it is locked at first. Once the killer has picked its lock in the past, it stands slightly open and ransacked: he forgot to lock it again.
- **The lore:** the nursery is where the player learns about the cult, and that she wanted to bring their daughter back to life (2026-12-19). Her diary says so: since 2026-12-28 it is the four-page diary in the box (the one-page diary on the floor was removed); it is there only in the past, since the killer takes her papers.
- **Safe, unseen (2026-12-19):** once the killer has looked round it and left, he does not search it again. But if he sees the player in there, or going in, he comes after him.
- **The box:** in the past it is locked and holds the cult's bible. **Since 2026-12-28** her diary lies on it: four pages (draft): she is pregnant and they are happy; they learn it is a girl and paint the small room yellow, then she loses her (a late miscarriage; they let her hold her); the two of them stop talking, and the people from the support group (the cult) listen, then tell her the baby is not gone and can be brought back; the last page is only the day she should have been born, 11 · 04 · 19, her phone's passcode. In the present it stands open and empty, with its combination scratched inside the lid. Its lock is a dial of six occult signs (eye, moon, spiral, seven-point star, hourglass, candle; placeholders), opened by four of them in order (user, 2026-12-28).
- **The cult's bible:** kept inside the box. Its front cover carries the cult's occult sign. It exists only in the past; in the present the killer has taken it, along with the rest that mattered. He only does that after killing her, so during the hunt it is still in the box.
- **The occult sign:** a spiral. (It was her phone's unlock pattern until 2026-12-28; the phone now has a six-digit passcode, the day their baby was supposed to be born.)
- **The symbols near her body** are different from the occult sign. They are the first sign that her death is tied to the cult.

## Puzzles

| Order | Puzzle | Where the answer is | What it unlocks |
| --- | --- | --- | --- |
| 1 | The box | Its combination (four of the dial's six occult signs) is only in the present, inside the box, which stands open and empty there | In the past the box is locked; inside is the cult's bible, whose front cover shows the cult's sign |
| 2 | Her phone | Six-digit passcode: the day their baby was supposed to be born (user, 2026-12-28; on the last page of her diary in the box). The cult's details are to be on it as an app | Calling the police; learning about the cult |
| 3 | Surviving the wait | Nothing: he is never told how long the police take | Once they are almost there the killer comes for him; the wife kills the killer, and the police come in (end of Act 2) |

## How the wife survives

- **Getting her out:** he sends her down to the building's delivery lounge to fetch a package, which 2A's note says is there. She does not come back while the killer hunts; she comes back only at the very end of Act 2, to kill him (2026-12-23). This alone is not enough: in the present she came back later, the killer was waiting, and she lies dead by the front door.
- **Stopping the killer:** the player calls the police on her phone and survives until they come. In the end it is the wife who kills the killer (2026-12-23).
- **Telling her fails:** a direct warning does not work.
- **She is seen alive at the end of Act 2,** killing the killer (2026-12-23), and in Act 3.

## The killer's entry

Once the wife has left, the killer cuts the power and then comes in. His route depends on what the player left locked, and each entry has its own sound cue.

| Condition | Entry | Sound cue (draft) |
| --- | --- | --- |
| Front door unlocked | Front door | Latch click and the door creaking open in the foyer |
| Front door locked, a balcony window unlocked | That window (the living room's if neither is locked) | The window sliding on its track |
| Front door and both windows locked | Living-room window: he breaks the glass by the latch and reaches in | A short crack of glass, the latch, then the window on its track |

Locking everything only delays him, which buys time during hide and seek.

He carries a lockpick, but does not pick the front door: out in the building's corridor he could be seen. The nursery, inside the unit, he picks.

He sees in the dark, so darkness does not hide the player. A hiding spot keeps the player safe unless the killer sees his flashlight on, sees him get in, or opens it: he opens the spots near a noise he heard, and sometimes one as he roams. Calling the police is a risk: every whispered answer is a noise he can hear. Once they are almost there, hiding no longer helps: he knows where the player is (2026-12-23).

## What he can ask her

An option appears once he has found the thing it is about (2026-12-18).

| Option | After | Her answer (draft) |
| --- | --- | --- |
| The mirror | Taking it that night | He was not supposed to find it; put it back and do not look into it |
| Her phone's passcode | Seeing her locked phone in the present | Will not tell him |
| The plant | Looking at it | 2A gave it to her; she will water it tonight |
| The package in the delivery lounge | Reading the neighbor's note | Goes down to fetch it |

## Messages on her phone

Only to be read once it is unlocked (drafts, 2026-12-18; built 2026-12-19). These are on it in the present. That night there are no messages yet, only the unknown number's 2 missed calls (draft).

| From | When | What |
| --- | --- | --- |
| Hubby | 2 hours ago | On my way home. Can't wait to see you. |
| Hubby | Yesterday | You're not answering. Are you okay? |
| Hubby | Yesterday | 6 missed calls |
| Hubby | 3 days ago | Landed! Goodnight, love you. |
| Unknown number | 3 days ago | 2 missed calls |

## Small past changes

The big one, which the story needs, is locking the front door (story step 5). These are extra.

They are not needed to finish the story, but they show that the past shapes the present. Because the past is paused rather than reset, a change stays made once the player has made it.

- **Plant (built 2026-12-18):** the neighbor in 2A gave it to her. That night she says it has not been watered for days and that she will do it after he leaves. She dies before she can, so it is dried up in the present. If he waters it himself that night, it is alive.
- **Cabinets:** cabinet doors the player opens or closes in the past stay that way in the present.
- **Fallen metal shelf:** in the present a metal shelf on the balcony has fallen across a sliding door. Fixing it in the past keeps it from falling.
- **Calendar:** whatever the player draws on the calendar in the past appears on it in the present.

## Open questions

- [ ] What is in the package? (The killer opened it; kept a mystery for now, 2026-12-18.) Who is the neighbor in 2A?
- [x] Does 2A slip the note under the door in the past too, after the break-in? (Yes.)
- [ ] 2A heard the break-in. Why do they not call the police? (Draft: they take it for an accident.)
- [x] The past pauses when he goes back to the present, but the intro shows that night carrying on after his future self left the body. Which trip ends there? (The short first trip, which does not pause the past.)
- [x] Where is the mirror? (Hidden behind the false back of the bedroom wardrobe, in both timelines.)
- [ ] Where did the mirror come from, and how is it tied to the cult?
- [x] Act 3: why the mirror works for him and never worked for her. (It does not work for anyone with malice, user 2026-12-23.)
- [x] Act 3: where she hides the mirror in the past (the day after). (In the nursery, on the crib, in plain sight; not hidden carefully, user 2026-12-24.)
- [x] Act 3: how the front door is locked. (A keypad; its code is in her messages the day after, on her phone on the master bedroom nightstand, user 2026-12-24. The key under the pillow was dropped.)
- [ ] Act 3: the front door's code (placeholder 0917).
- [x] Act 3: what turns her. (He lets slip at the end of their one conversation in the past that he wants time away from her; no divorce, user 2026-12-24.)
- [x] Act 3: how she catches him at the door. (A cutscene: he is hit on the head; the end, user 2026-12-23.)
- [ ] Who is the unknown number that called her twice that night?
- [x] Why did the killer leave the phone in her hand? (He has no interest in it, least of all locked. It is cracked and glitchy.) (The messages are a draft: `dialogue/letters/wife_phone.tres`.)
- [x] What brings him to the bedroom, where he wakes up in the intro holding the mirror? (It is hidden in the wardrobe there. If the player uses it in another room, the blackout covers the difference.)
- [ ] What does the cult worship?
- [ ] What is the box's combination? (Draft: four of the dial's six occult signs, scratched inside the lid; user 2026-12-28. Which signs, and in what order, is a placeholder in `props/puzzle_data.tres`. The child's birthday is now her phone's passcode.)
- [x] What is left in the ransacked nursery? (The circle, the symbol on the wall, candles, torn pages, the empty box.)
- [ ] What does he kill with? (A plain blade as a placeholder.)
- [ ] Why did he leave symbols near her body?
- [x] Where does she leave her phone, and how does the player find it? (2026-12-19: on the nightstand in the master bedroom, charging on the charger he forgot to pack. It lies there all night; once she has gone out he can pick it up and carry it. Each timeline has its own: in the present it still lies there and has to be picked up again.)
- [ ] Which balcony slider does the fallen shelf block? (Draft: the living-room slider.)
- [ ] Who is the executioner, and why does he come after the husband too?
- [x] What exactly does the wife say in the kitchen, and when does the player learn what it meant? (The intro goodbye, `dialogue/lines/intro_goodbye.tres`; the player learns it when he warns her on the first trip.)
- [ ] How many trips make up the 30 minutes, and which clues are found in the present between trips?
- [ ] Names for the husband, wife and child.
- [ ] How does her body change as he makes progress that night? (2026-12-21: no more moving to the dining table; her pose changes instead, a corrupted sacrifice. Ideas so far: head tilted the other way, eyes open, facing him. Not decided.)
- [x] Is the neighbor's note still in the present once she has left? (Yes, in the same place, even under her body.)
- [ ] She goes down alone around the time the killer comes up, and a power cut could stop the elevator with her in it. (Left for now, 2026-12-18.)
- [x] After the nursery, where does the killer search next? (He roams the whole unit, looking for the wife.)
