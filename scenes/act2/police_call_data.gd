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
## Once he has answered everything: the police are coming.
@export var closing_lines: DialogueSequence
@export var answer_hint := "[R]  Answer"

@export_group("Timing")
## From the call connecting to the first question.
@export var first_question_after := 0.5
## From his answer to the next question.
@export var next_question_after := 1.2
## Not answered this long, the dispatcher asks again, louder.
@export var hello_after := 8.0

@export_group("Noise")
## How far away the killer hears him whisper, in metres; through walls.
@export var answer_noise := 7.0
## How far away he hears the dispatcher calling out from the phone.
@export var hello_noise := 11.0
