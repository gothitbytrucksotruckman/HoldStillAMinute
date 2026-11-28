class_name ClientJob
extends Resource
## One client's photo job, as data so designers tune it without code (PRD section 7, "Client job data").
## One .tres per client in jobs/.

@export var id: StringName # e.g. &"bernard"; also the GameState / album key
@export var display_name := "" # e.g. "Bernard the Bronze"
@export_multiline var request_text := "" # one line for the note card, e.g. "Capture my art!"
@export var sketch: Texture2D # small drawing on the note card (optional)

@export var rules: Array[JobRule] = []
@export var band: ExposureBand # ideal open time for this job
@export_range(1, 9) var plates := 3

## Dialogue lines live in a JSON file (format in T-205). Expected keys: intro, hint, happy, unhappy,
## funny, retry.
@export_file("*.json") var dialogue_file := ""

## Finale: the item or action that calms this client (PRD section 3, "Finale").
@export var finale_trick := ""
