# TASK — Phase 1: Core camera (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): still prop comes out sharp · moving sprite comes out as a ghost · exposure meter reacts correctly · it runs smoothly in the web build.

Order: the exposure renderer is the core risk, so the spike (T-101 to T-104) comes first (PRD section 7, "Spike first").

### Spike: exposure renderer
- [x] T-101 | Test scene: ground, one still Quaternius prop, one crowd sprite walking a loop, fixed camera | Rangga | done
- [x] T-102 | Second camera in a SubViewport (640×360) copying the main camera each frame | Rangga | done
- [x] T-103 | Accumulation buffer: running average while the shutter is open; compare "never-clear viewport" vs ping-pong, pick one | Rangga | done
- [x] T-104 | Web check of the spike: export, measure FPS in the browser; if slow, lower resolution or accumulate every 2nd frame | Rangga | done

### Player and camera input
- [x] T-105 | Input map: WASD, mouse look, right click, left click, E, F, Esc | Rangga | done
- [x] T-106 | First-person controller: WASD movement, mouse look, mouse capture (Esc releases) | Rangga | done
- [x] T-107 | PhotoCamera: raise/lower on right click, viewfinder frame, placeholder hands, 3 plate icons | Rangga | done
- [ ] T-108 | Hold left click to expose: open/close shutter, ticking indicator, track total open time, use one plate | Rangga | todo

### Photo
- [ ] T-109 | Exposure band: brightness from open time vs an ideal range (too dark / good / washed out) | Rangga | todo
- [ ] T-110 | Old-photo shader: grayscale, grain, vignette, slight warm tint | Rangga | todo
- [ ] T-111 | Develop: copy the result to a saved image, slow fade-in reveal | Rangga | todo
- [ ] T-112 | Peek screen (E): photo large, exposure meter, Keep / Discard | Rangga | todo

### Scoring
- [ ] T-113 | PhotoSubject node: id, "is still" state; crowd sprite reports moving/still | Rangga | todo
- [ ] T-114 | Scoring per physics frame: in frame, not blocked (raycast), still → visible-still time; visibility = still time / open time | Rangga | todo
- [ ] T-115 | Debug readout of scoring numbers and exposure on the peek screen (dev only) | Rangga | todo

### Art for Phase 1
- [ ] T-116 | Redraw crowd sprite to art/STYLE.md (512 px = 1.7 m, 6 px line, #E7E7E7 fill): idle 2 frames + walk 4 frames | Rangga | todo
- [ ] T-117 | Placeholder first-person hands holding the box (line art, art/STYLE.md screen-space rules) | Rangga | blocked (hands no longer shown while aiming; keep for lowered state or cut? see questions)

### Close
- [ ] T-118 | Run the Phase 1 "Done when" checks in the web build and record results in LOG.md | Rangga | todo

## Blocked / questions

- T-117: hands are gone from the aiming view. Show them while walking with the camera lowered, or cut the hands entirely?

- Owners default to Rangga; reassign as needed (art tasks T-116, T-117 especially).
- Which tester also handles content tasks (PRD "Still open").
- Ideal exposure range for the test scene: start at 2.0–6.0 s (PRD example), tune in T-109.
