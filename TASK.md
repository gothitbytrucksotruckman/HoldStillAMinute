# TASK — Phase 3c: Chapter 3, Festival Night (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): all 3 jobs are solvable. **Feature freeze at the end of day 7.**

Builds on Phase 3b (closed 2026-12-02, RaymonT's call; its task list is in LOG.md): staging (place spots, lures, gate), restocking stall goods, the Chapter 2 end (Margot, "Day Three" card). Chapter 3's mechanics are **crowds, blocking and double exposure** (PRD section 3, Chapter 3), and the Tambourines review all three chapters.

**Where it starts (RaymonT, 2026-12-02):** Day Three opens in the town. SceneFlow area "festival" uses levels/bernard_square.tscn with chapter 3; the town's node "Chapter3Director" runs then (the Day One "ChapterDirector" stays quiet). Arrival line + quest "Find three last clients at the festival (0/3)" (clients mayor / ondine / band, ids reserved) already work (T-342).

### Area
- [x] T-351 | Festival in the town: decide with RaymonT where in the town (Market Square or Statue Plaza), then dress it from the packs (lamps, bunting/crates/barrels, food stalls); place the wooden stage (T-338) for the band; flood-fill check; keep Day One's look for area "square" | Asher | done (Statue Plaza: stage on the west side facing the plaza, two food stalls east, lamps/barrels/crates/pumpkins; benches and Tree_68 leave on Day Three; node "Festival" in bernard_square.tscn, levels/festival_only.gd)
- [x] T-352 | Festival time of day: evening/night look for area "festival" only (Day One unchanged); check browser FPS (shadows double draw calls) | Asher | done
- [x] T-353 | Festival crowd: walkers that cross in front of the Mayor's spot and mill round the square (PhotoSubject "festival_crowd") | Asher | done (7 walkers in Festival/Crowd; the Mayor speaks on the stage)

### Clients
- [x] T-354 | Mayor Bouffant: holds his speech pose; the crowd walking in front must be erased (long exposure); job data + dialogue | Asher | done (jobs/mayor.tres, data/dialogue/mayor.json, Festival/Mayor on the stage)
- [x] T-355 | Double exposure redesign for unlimited photos (PRD section 4 still talks about plates): how a second exposure is added to the same photo and when it's finished | Asher | done (from Chapter 3: the plate waits after release; click adds, E or lowering develops; tutorial card)
- [x] T-356 | Ondine: twirls, pauses in two poses; "dancing twice in one picture" via double exposure; job data + dialogue | Asher | done (characters/ondine.gd/.tscn, jobs/ondine.tres, data/dialogue/ondine.json, Festival/Ondine)
- [x] T-357 | The Tambourines, phase 1 (backstage): meet Lucien, Tito, Noël, Mimi & Momo; learn their habits; place Tito's snack and a prop so Noël can't hide | Asher | done (Festival/Band north of the stage: levels/band.gd, characters/band_member.gd/.tscn, data/dialogue/band.json; croissant and cupcake at the stalls, stool backstage; Babette runs the food stall)
- [x] T-358 | The Tambourines, phase 2 (live show): no talking; band loop with Lucien's long note on a cymbal cue (code-triggered, PRD section 6); one band photo judged on all members | Asher | done (silent 120 BPM beat clock in levels/band.gd; sound slots empty until T-361; jobs/band.tres)

### Story
- [ ] T-359 | Chapter 3 dialogue and end beat (Vermillon, Margot; sets up the exhibition night / finale) | Asher | todo

### Art and audio (team; placeholders OK until drawn)
- [ ] T-360 | Chapter 3 art: Mayor Bouffant, Ondine, Lucien, Tito, Noël (world sprites + portraits; Lucien's long-note pose, Ondine's poses) | team | todo
- [ ] T-361 | Band audio: instrumental loop, cymbal hit, Lucien's "laaa" (human-made; team may record it) | team | todo
  - Brief (Asher, 2026-12-03): upbeat French guinguette / swing-folk (guitar, drums, tambourine; no vocals in the loop), 120 BPM 4/4, seamless ~60 s (32 bars) OGG loop; a separate crash cymbal; a separate ~4 s held "laaa". The code cues them every 8 bars (cymbal at 11.5 s, note 12–16 s of each 16 s cycle), so any 120 BPM loop fits. CC0/CC-BY, credited in CREDITS.md, no AI audio. Drop them into Festival/Band's band_loop, cymbal, long_note.
- [ ] T-312 | (carried from 3a) Biscuit (walk + sitting), Margot (portrait), Vermillon (world sprite) | team | in progress: Margot (2026-12-03) and Vermillon (2026-12-04, + grumpy face) in; Biscuit to go
- [x] T-313 | (carried from 3a) Babette, Jules & Amélie (world sprites + portraits), the calming item | team | done 2026-12-04 (the calming item stays the flower model already in the square)
- [ ] T-331 | (carried from 3b) Auntie Minou, Farmer Bastien, Duchess, Mimi & Momo (world sprites + portraits); Biscuit and Duchess eating poses | team | in progress: Minou, Bastien, Mimi & Momo (running + cupcake poses) in (2026-12-04); Duchess, Biscuit and Duchess eating poses to go

### Close
- [ ] T-362 | Self-check: Chapter 3 start to end on desktop and web (extend game/chapter1_check.gd) | Asher | todo
- [ ] T-363 | Playtest: new players finish Chapter 3 | Asher | todo

## Blocked / questions

- **Carried from 3b:** Chapter 2 wasn't re-played by new players after the T-339–T-341 fixes; RaymonT closed the phase on the self-check plus their own playtest. Duchess only counts in a photo taken from right at the pen fence (RaymonT: no hint, on purpose).
- **Continue (Phase 4):** a save made on Day Three has area "festival": Continue must load it with `SceneFlow.go_to(&"festival")` (not by loading the scene file), or the town comes up as Day One.
- Assets in hand: Quaternius Dock + Kenney Stairs (levels/assets/buildings/dock, stairs) used by levels/props/wooden_stage.tscn (T-338, done 2026-12-02). Anything else (bunting, lanterns, instruments) needs a check of the packs first, or permission before a download.
- Owners: code by whoever is prompting Claude (RaymonT, Rangga, Asher); art and audio go to the team.
- Carried: web index.pck 62 MB; 60 FPS in a small browser pane on market and farm (a full-screen browser or a slower PC untested); thin character lines fade at ~6 m.
