class_name PuzzleData
extends Resource
## The answers to the puzzles, in one place.

## The box's combination (user, 2026-12-28; it was four digits): signs of its
## dial (OccultSigns.IDS), in order. A placeholder; scratched inside the lid in
## the present.
@export var box_combination: Array[String] = []
## Her phone's passcode, six digits (user, 2026-12-28; replaces the pattern): the
## day their baby was supposed to be born, month, day, year (MMDDYY). The date is
## a placeholder. It is the last page of her diary in the box (box_diary.tres): change both together.
@export var phone_code := ""
