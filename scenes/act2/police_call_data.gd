class_name PoliceCallData
extends Resource
## The call to the police (police_call.gd): what the dispatcher asks, what he
## whispers back, and how loud that is. Seconds are counted in the past only.

## Asked in order; each waits for him to answer (R) with the answer of the same
## index.
@export var questions: Array[DialogueSequence] = []
@export var answers: Array[DialogueSequence] = []
## The dispatcher, louder, when he has not answered for a while.
@export var hello_lines: DialogueSequence
## His answer was not understood (too little signal): asked to say it again.
@export var garbled_lines: DialogueSequence
## Once he has answered everything: the police are coming.
@export var closing_lines: DialogueSequence
@export var answer_hint := "[R]  Answer"
## The call dropped (no signal): the line beeping.
@export var dropped_lines: DialogueSequence
## Called again after it dropped: the dispatcher says so, then asks the question
## she was at again (user 2026-12-22).
@export var reconnected_lines: DialogueSequence

@export_group("Timing")
## From the call connecting to the first question.
@export var first_question_after := 0.5
## From his answer to the next question.
@export var next_question_after := 1.2
## Not answered this long, the dispatcher asks again, louder.
@export var hello_after := 8.0

@export_group("Signal")
## Where the signal can be (PhoneSignal): one at a time, picked at random. On the
## floor (y 0). None in the nursery. Draft places (2026-12-21).
@export var signal_spots: PackedVector3Array = []
## Rooms with no signal at all, wherever it is: [x, y, width, depth] on the
## floor. The nursery: hiding in there is safe, so no calling from there.
@export var no_signal_rooms: Array[Rect2] = []
## Within each distance of it, in metres: 4 bars, 3, 2, 1; further, none.
@export var signal_ranges: PackedFloat32Array = [1.0, 2.5, 4.5, 7.0]
## How long it stays in one place, in past seconds.
@export var spot_time_min := 20.0
@export var spot_time_max := 40.0
## Once it has moved, where it was loses a bar this often.
@export var fade_time := 1.5
## A call only goes through with this many bars (3 = good, user 2026-12-22).
@export var connect_bars := 3
## His answers are only understood with this many; at 0 the call drops.
@export var understood_bars := 3

@export_group("Noise")
## How far away the killer hears him whisper, in metres; through walls.
@export var answer_noise := 7.0
## How far away he hears the dispatcher calling out from the phone.
@export var hello_noise := 11.0
