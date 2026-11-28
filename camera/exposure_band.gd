class_name ExposureBand
extends Resource
## A job's ideal exposure range (PRD section 4, "Exposure band"). Too short = dark, too long = washed out.
## Client jobs (Phase 2) will each carry one; designers tune min_time/max_time per client.

enum Rating { TOO_DARK, GOOD, WASHED_OUT }

@export var min_time := 2.0 # seconds of open shutter for a correctly exposed plate
@export var max_time := 6.0
@export var wash_span := 4.0 # seconds past max_time until the plate is almost white


func rate(open_time: float) -> Rating:
	if open_time < min_time:
		return Rating.TOO_DARK
	if open_time > max_time:
		return Rating.WASHED_OUT
	return Rating.GOOD


## Brightness multiplier: grows with time up to min_time (1 s of a 2 s minimum = half as bright).
func brightness(open_time: float) -> float:
	return clampf(open_time / min_time, 0.0, 1.0)


## How far the plate is pushed toward white: 0 inside the band, 1 at max_time + wash_span.
func wash(open_time: float) -> float:
	return clampf((open_time - max_time) / wash_span, 0.0, 1.0)
