# TASK — Phase 3a: Opening + Chapter 1 (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): a new player finishes Chapter 1 without help.

Builds on Phase 2: client NPC + job data + judging + hand-over + retry + album + save all work (Bernard). Chapter 1 adds the opening, two more clients, the first staging puzzle, and the chapter's story beats.

### Flow between scenes
- [x] T-301 | Scene flow: load a chapter/area by id, fade out/in, set GameState.current_chapter, auto-save on chapter change | Rangga | done
- [x] T-302 | Chapter 1 progression: track the 3 clients; when all are satisfied → Vermillon/Margot beat → unlock Chapter 2 | Rangga | done

### Opening: Gaston's cabin (own area, replaces the placeholder levels/workshop.tscn)
- [x] T-303 | Cabin: one-room interior (Kenney Retro Fantasy wood floor/walls/roof + Quaternius furniture), workbench with the box, windowsill, vase; outside: a small forest clearing (colored Quaternius trees, bushes, rocks, logs) bounded by trees/rocks/fences | Rangga | done (levels/cabin.tscn; 2026-11-30 revision: shell is now the CreativeTrio cottage (CC0) with a Quaternius interior, room 5.8 x 8.7 m, see LOG; box = Kenney crate in plain brown, the "vase" is a Quaternius potted cactus (kept); front door: open arch + door leaf swung in; ring closed until T-316 opens the path)
- [x] T-304 | Biscuit walks along the windowsill past the vase (walker on a path) | Rangga | done (static sprite slid along the dresser top behind the vase, no stops; characters/biscuit.png)
- [x] T-305 | Opening sequence: wake-up 2D cutscene (levels/opening_wake, done as a test), Gaston wonders what to do, finds the box, opens it to a plate that already holds an image (his fireplace, captured in-engine), "Try it" prompt, first photo (cactus sharp, Biscuit a ghost), Gaston's line, Margot suddenly there looking at the photo (no cutscene), exhibition in 3 days, then out the door | Rangga | done (levels/opening_director.gd in the cabin; Margot is a crowd placeholder until T-312; exit path is T-316)
- [x] T-316 | Forest path from the clearing to town: walk it, fade at the end (SceneFlow, the load is fine), arrive at the start of South Street | Rangga | done (edited in levels/cabin.tscn directly; levels/area_exit.gd)

### Chapter 1: Town Square
- [ ] T-306 | Town level: grow bernard_square into the Chapter 1 town (South Street, Statue Plaza, Market Square with Babette's shop, walled garden for Jules & Amélie, props that block/cover) | Rangga | doing (town with route built and tested; 2026-11-30: 3D cobbles + Quaternius garden wall, see LOG; tune after playtest)
- [x] T-307 | Babette job: shop sign as the subject, customers going in and out (busy walkers), "no customers, not overexposed"; band + rules tuned like Bernard | Rangga | done (placeholder sprite; shop placement provisional until T-306)
- [x] T-308 | Held item: pick up (F) one item, show it in the corner, give it (F) to a client | Rangga | done
- [x] T-309 | Jules & Amélie job: two subjects; Amélie fidgets (manual PhotoSubject) until given the calming item found in the square; then both hold still | Rangga | done (placeholder sprites; positions provisional until T-306)
- [x] T-310 | Sir Vermillon mocks Gaston in public; Margot vows the exhibition will happen (camera move + dialogue) | Rangga | done (placeholder sprites; actors placed beside the player until T-306)

### Writing
- [x] T-311 | Dialogue: opening (Gaston, Margot), Babette, Jules & Amélie, Vermillon scene (data/dialogue JSON) | Rangga | done (opening.json ready for T-305)

### Art (placeholders OK until drawn)
- [ ] T-312 | Biscuit (world sprite, walk + sitting), Margot (portrait), Vermillon (world sprite) | Rangga | todo
- [ ] T-313 | Babette, Jules & Amélie (world sprites + portraits), the calming item | Rangga | todo

### Close
- [x] T-314 | Web check: opening → Chapter 1 complete in the web build (self-check like T-215) | Rangga | done (game/chapter1_check.gd, `?check=chapter1`: PASS on desktop and web)
- [x] T-315 | Playtest: a new player plays the opening + Chapter 1 without help; testers watch silently and log where they get stuck | Rangga | done (2026-12-01: not passed yet; findings → T-317 to T-319, re-test T-320; see LOG)

### From the T-315 playtest
- [ ] T-317 | No plate limit: unlimited photos; the newest photo is the one in the box (no Keep/Discard, shutter never blocked); remove plate icons, out-of-plates and job-restart flow; jobs and the opening tutorial follow | Rangga | done (see LOG 2026-12-01)
- [ ] T-318 | Tutorial cards: after the box is picked up, a pop-up with 2-3 pages (in-engine screenshots + one line each: raise, hold to expose, E to peek); on the first peek, a card explaining the meter; meter made to read as information, not a button | Rangga | done (see LOG 2026-12-02)
- [ ] T-319 | Quest list (top left): opening goals ("Find out what the box does", "Head to town"); Chapter 1 "Find three clients to test out the magic box (0/3)" + one line per met client, ticked when happy; replaces the top-centre hints | Rangga | done (see LOG 2026-12-02)
- [ ] T-320 | Re-test: a NEW player plays the opening + Chapter 1 without help (the phase's Done-when check) | Rangga | todo

## Blocked / questions

- Owners default to Rangga; reassign as needed (art T-312, T-313).
- **Assets:** town done from Quaternius + Kenney packs. The cabin is the CreativeTrio cottage (outside) + Quaternius Normal Wall / Wood Floor (inside) + Quaternius furniture and the colored 120725Z nature pack. The windowsill pot is a Quaternius cactus (dialogue says cactus). Later: farm gate/fence, bell (Ch2); stage, lanterns, bunting (Ch3).
- Title screen intro (PRD section 5) is Phase 4; the opening here starts in the cabin directly.
- Biscuit is Auntie Minou's cat (Ch2): in the opening she has wandered over from town to the cabin, which sits at the edge of the woods just outside town.
- Carried: web index.pck 40.7 MB (trim in Phase 5); Bernard's thin lines fade at ~6 m.
