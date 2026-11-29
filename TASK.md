# TASK — Phase 3a: Opening + Chapter 1 (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): a new player finishes Chapter 1 without help.

Builds on Phase 2: client NPC + job data + judging + hand-over + retry + album + save all work (Bernard). Chapter 1 adds the opening, two more clients, the first staging puzzle, and the chapter's story beats.

### Flow between scenes
- [x] T-301 | Scene flow: load a chapter/area by id, fade out/in, set GameState.current_chapter, auto-save on chapter change | Rangga | done
- [x] T-302 | Chapter 1 progression: track the 3 clients; when all are satisfied → Vermillon/Margot beat → unlock Chapter 2 | Rangga | done

### Opening: Gaston's workshop
- [ ] T-303 | Workshop room: interior (Quaternius furniture, scaled), workbench with the box, windowsill, vase | Rangga | todo
- [ ] T-304 | Biscuit walks along the windowsill past the vase (walker on a path) | Rangga | todo
- [ ] T-305 | Opening sequence: wake-up (alarm + short camera move), "Try it" prompt, first photo (vase sharp, Biscuit a ghost), Gaston's line, Margot bursts in and books the exhibition, then go to the square | Rangga | todo

### Chapter 1: Town Square
- [ ] T-306 | Square level: grow bernard_square into the Chapter 1 square (Babette's shop front, a spot for Jules & Amélie, props that block/cover) | Rangga | doing (town with route built and tested; tune after playtest)
- [x] T-307 | Babette job: shop sign as the subject, customers going in and out (busy walkers), "no customers, not overexposed"; band + rules tuned like Bernard | Rangga | done (placeholder sprite; shop placement provisional until T-306)
- [x] T-308 | Held item: pick up (F) one item, show it in the corner, give it (F) to a client | Rangga | done
- [x] T-309 | Jules & Amélie job: two subjects; Amélie fidgets (manual PhotoSubject) until given the calming item found in the square; then both hold still | Rangga | done (placeholder sprites; positions provisional until T-306)
- [x] T-310 | Sir Vermillon mocks Gaston in public; Margot vows the exhibition will happen (camera move + dialogue) | Rangga | done (placeholder sprites; actors placed beside the player until T-306)

### Writing
- [ ] T-311 | Dialogue: opening (Gaston, Margot), Babette, Jules & Amélie, Vermillon scene (data/dialogue JSON) | Rangga | done (opening.json ready for T-305)

### Art (placeholders OK until drawn)
- [ ] T-312 | Biscuit (world sprite, walk + sitting), Margot (portrait), Vermillon (world sprite) | Rangga | todo
- [ ] T-313 | Babette, Jules & Amélie (world sprites + portraits), the calming item | Rangga | todo

### Close
- [ ] T-314 | Web check: opening → Chapter 1 complete in the web build (self-check like T-215) | Rangga | todo
- [ ] T-315 | Playtest: a new player plays the opening + Chapter 1 without help; testers watch silently and log where they get stuck | Rangga | todo

## Blocked / questions

- Owners default to Rangga; reassign as needed (art T-312, T-313).
- **Blocked on assets (team is sourcing, non-AI packs only):** walls/floor/ceiling pieces (workshop), town ground (cobblestone/paths), street props (benches, lamps, fences, crates, barrels, cart, market stalls, shop sign), a vase. Later: farm gate/fence, bell (Ch2); stage, lanterns, bunting (Ch3). T-303 and T-306 wait for these.
- Title screen intro (PRD section 5) is Phase 4; the opening here starts in the workshop directly.
- Carried: web index.pck 40.7 MB (trim in Phase 5); Bernard's thin lines fade at ~6 m.
