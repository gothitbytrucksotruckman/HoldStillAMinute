class_name ClientJob
extends Resource
## One client's photo job, as data so designers tune it without code (PRD section 7, "Client job data").
## One .tres per client in jobs/.

@export var id: StringName # e.g. &"bernard"; also the GameState / album key
@export var display_name := "" # e.g. "Bernard the Bronze"
@export_multiline var request_text := "" # one line for the note card, e.g. "Capture my art!"
## Short line for the quest list (T-319), after the client's name, e.g. "a photo of him with no passersby".
@export var quest_text := ""
@export var sketch: Texture2D # small drawing on the note card (optional)

@export var rules: Array[JobRule] = []
@export var band: ExposureBand # ideal open time for this job

## Dialogue lines live in a JSON file (format in T-205). Expected keys: intro, hint, happy, unhappy,
## funny. ("retry" lines are unused since T-317 removed the plate limit.)
@export_file("*.json") var dialogue_file := ""

## Subjects that count as "the client" for the FUNNY see-through reaction. Empty = just [id].
## For a couple, e.g. [&"jules", &"amelie"].
@export var client_subjects: Array[StringName] = []

## Staging: an item this client accepts (e.g. &"flower" for the newlyweds). Empty = none.
## Giving it plays the dialogue key "given" and emits Client.item_given (T-309 calms the client).
@export var wants_item: StringName = &""

## Finale: the item or action that calms this client (PRD section 3, "Finale").
@export var finale_trick := ""

enum Reaction { HAPPY, UNHAPPY, FUNNY }

## Below this the client simply isn't in the photo; between this and their rule they're a see-through
## ghost, which gets the FUNNY reaction ("Why am I see-through?!").
const GHOST_MIN := 0.15


## How good an accepted photo is, to keep the best one in the album (higher = better):
## how clearly the client shows (their lowest visibility), minus how far the exposure is from the
## middle of the band (seconds, scaled small so clarity matters most).
func quality(scores: Dictionary, open_time: float) -> float:
	var clarity := 1.0
	for sid in (client_subjects if not client_subjects.is_empty() else [id]):
		var vals: Array = scores.get(sid, [0.0])
		clarity = minf(clarity, vals.min() if not vals.is_empty() else 0.0)
	var mid := (band.min_time + band.max_time) / 2.0
	return clarity - absf(open_time - mid) * 0.01


## Judges a photo. scores = ExposureScorer.results() (id -> visibilities, one per subject).
## Returns {reaction: Reaction, reasons: Array[String]}; reasons feed hint dialogue, e.g.
## "too_dark", "washed_out", "bernard_missing", "bernard_ghost", "passersby_visible".
func judge(scores: Dictionary, open_time: float) -> Dictionary:
	var reasons: Array[String] = []
	match band.rate(open_time):
		ExposureBand.Rating.TOO_DARK:
			reasons.append("too_dark")
		ExposureBand.Rating.WASHED_OUT:
			reasons.append("washed_out")
	var ghost := false
	for rule in rules:
		var vals: Array = scores.get(rule.subject_id, [])
		if vals.is_empty():
			vals = [0.0] # subject not in the scene counts as never seen
		if rule.op == JobRule.Op.AT_LEAST:
			var worst: float = vals.min() # every subject with this id must be clear (e.g. both twins)
			if worst < rule.value:
				var is_client := rule.subject_id in client_subjects if not client_subjects.is_empty() else rule.subject_id == id
				if is_client and worst >= GHOST_MIN:
					ghost = true
					reasons.append("%s_ghost" % rule.subject_id)
				else:
					reasons.append("%s_missing" % rule.subject_id)
		else:
			if vals.max() > rule.value: # one clearly visible passerby is enough to spoil it
				reasons.append("%s_visible" % rule.subject_id)
	var reaction := Reaction.HAPPY
	if ghost:
		reaction = Reaction.FUNNY
	elif not reasons.is_empty():
		reaction = Reaction.UNHAPPY
	return {"reaction": reaction, "reasons": reasons}
