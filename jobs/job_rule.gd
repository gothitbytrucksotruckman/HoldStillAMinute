class_name JobRule
extends Resource
## One condition on a photo subject's visibility (0..1), e.g. "bernard at least 0.8",
## "passersby at most 0.2". Judging lives in T-203.

enum Op { AT_LEAST, AT_MOST }

@export var subject_id: StringName # a PhotoSubject id in the client's scene
@export var op := Op.AT_LEAST
@export_range(0.0, 1.0, 0.05) var value := 0.8


func describe() -> String:
	return "%s %s %.2f" % [subject_id, "≥" if op == Op.AT_LEAST else "≤", value]
