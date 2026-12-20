class_name PuzzleData
extends Resource
## The answers to the puzzles, in one place.

## Four digits: their child's birthday, month then day.
@export var box_password := ""
## Her phone's pattern: the sign on the cover of the cult's book, a spiral. Dots
## are numbered 1 to 9 from the top left.
@export var phone_pattern := PackedInt32Array()
