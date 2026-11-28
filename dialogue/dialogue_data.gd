class_name DialogueData
extends RefCounted
## Loads dialogue from JSON (data/dialogue) into lines for DialogueManager.play().
##
## speakers.json:  { "<speaker>": { "name": "Gaston", "portraits": { "<mood>": "res://...png" } } }
## <client>.json:  { "<key>": [ { "speaker": "bernard", "mood": "idle", "text": "..." }, ... ], ... }
##
## Keys per client job: intro, hint, happy, unhappy, funny, retry. Optional reason keys such as
## "unhappy_too_dark" or "unhappy_passersby_visible" (reasons from ClientJob.judge) are used when present.
## "mood" is optional: missing or unknown -> the speaker's first portrait, or none.

const SPEAKERS_FILE := "res://data/dialogue/speakers.json"

static var _speakers := {}
static var _files := {} # path -> parsed Dictionary


## Lines for `key` in `file`, ready for DialogueManager.play(). Empty (with a warning) if missing.
static func lines(file: String, key: String) -> Array:
	var data := _load(file)
	if not data.has(key):
		push_warning("Dialogue key '%s' not found in %s" % [key, file])
		return []
	var out := []
	for raw: Dictionary in data[key]:
		out.append(_resolve(raw))
	return out


static func has_key(file: String, key: String) -> bool:
	return _load(file).has(key)


## First key in `keys` that exists, e.g. ["unhappy_too_dark", "unhappy"]. Empty if none do.
static func first_lines(file: String, keys: Array) -> Array:
	for k in keys:
		if has_key(file, k):
			return lines(file, k)
	push_warning("None of %s found in %s" % [keys, file])
	return []


static func _resolve(raw: Dictionary) -> Dictionary:
	var speakers := _speakers_data()
	var id: String = raw.get("speaker", "")
	var sp: Dictionary = speakers.get(id, {})
	var portraits: Dictionary = sp.get("portraits", {})
	var path: String = portraits.get(raw.get("mood", ""), "")
	if path == "" and not portraits.is_empty():
		path = portraits.values()[0]
	return {
		"name": sp.get("name", id.capitalize()),
		"portrait": load(path) if path != "" else null,
		"text": raw.get("text", ""),
	}


static func _speakers_data() -> Dictionary:
	if _speakers.is_empty():
		_speakers = _load(SPEAKERS_FILE)
	return _speakers


static func _load(file: String) -> Dictionary:
	if _files.has(file):
		return _files[file]
	var text := FileAccess.get_file_as_string(file)
	if text == "":
		push_error("Dialogue file missing or empty: %s" % file)
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("Dialogue file is not valid JSON: %s" % file)
		return {}
	_files[file] = parsed
	return parsed
