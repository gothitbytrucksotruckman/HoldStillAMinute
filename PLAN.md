# PLAN — Hold Still A Minute!

Phase roadmap from PRD section 8. Build phase by phase: a phase closes only when every "Done when" check passes and the build is playable. No work on a later phase early. Feature freeze at the end of day 7.

Pinned engine: **Godot 4.7.2.stable** (whole team, whole project).

| Phase | Status |
| --- | --- |
| 0. Setup | done (2026-11-28) |
| 1. Core camera | done (2026-11-28) |
| 2. Client loop | done (2026-11-29) |
| 3a. Opening + Chapter 1 | done (2026-12-02; art T-312/T-313 carried into 3b) |
| 3b. Chapter 2 | done (2026-12-02, RaymonT's call; art T-331 carried into 3c) |
| 3c. Chapter 3 | done (2026-12-05, Rangga's call; new-player playtest T-363 carried into 5) |
| 4. Finale and wrap-up | done (2026-12-05, Rangga's call; built alongside 3c) |
| 5. Release | **CURRENT** |

---

## Phase 0 — Setup (done)

- **Target days:** 1
- **Goal:** a working, shared project that already exports to the web, plus proof that the art pipeline works.
- **Deliverables:** repo; pinned Godot version; empty web export on itch.io (private); PLAN/TASK/LOG files; one test import per asset pack; art style test.
- **Done when:**
  - [x] Empty web build runs in a browser.
  - [x] One Quaternius prop and one test sprite display correctly.

## Phase 1 — Core camera (done)

> Design change (2026-11-28): no viewfinder frame and no hands while aiming. Raising the camera puts the view "inside the box": pure black with a round, soft-edged hole in the center, plus plate icons (see LOG.md). Replaces "viewfinder frame" and "Gaston's hands holding the box" in PRD sections 4 and 5.
>
> Design change (2026-11-28): no on-screen reveal after a photo (PRD 4, step 3). The plate stays "in the box": the shutter is blocked, with an "E Peek at the plate" prompt and Gaston's warning, until the player peeks and chooses Keep or Discard.

- **Target days:** 1–3
- **Goal:** the exposure renderer, the core risk, works and runs in the browser.
- **Deliverables:** first-person movement; raise camera; hold-to-expose; real-time accumulation; old-photo shader; exposure band; peek (E); scoring numbers; one test scene.
- **Done when:**
  - [x] Still prop comes out sharp.
  - [x] Moving sprite comes out as a ghost.
  - [x] Exposure meter reacts correctly.
  - [x] It runs smoothly in the web build.

## Phase 2 — Client loop (done)

- **Target days:** 3–4
- **Goal:** one complete client job, start to finish.
- **Deliverables:** dialogue system with portraits; client job data; 3 plates; hand-over (F); reactions; album entry; auto-save.
- **Done when:**
  - [x] Bernard the Bronze is playable start to finish, including failing and retrying.

## Phase 3a — Opening + Chapter 1 (done)

> Design change (2026-12-01, from the T-315 playtest): no plate limit (unlimited photos; the newest is the one in the box, no Keep/Discard); tutorial pop-up cards after the box is picked up, plus a card explaining the peek meter; a quest list in the top-left corner. New tasks T-317 to T-320 (TASK.md); the "Done when" check is re-run with a new player (T-320). T-317 to T-319 done 2026-12-02.

> Design change (2026-11-30): the cabin's Kenney shell is replaced by the CreativeTrio cottage (outside) with a Quaternius interior. The room is now 5.8 x 8.7 m with no windows inside, so Biscuit's "windowsill" is a dresser by the front door (see LOG.md).

- **Target days:** 4–5
- **Goal:** the opening teaches the rule by play; Day One is complete.
- **Deliverables:** cabin opening with Biscuit (cabin interior, forest clearing, path to town; its own area, fade to the town); town (street, Statue Plaza, Market Square, garden); Babette; Jules & Amélie; Vermillon scene.
- **Done when:**
  - [x] A new player finishes Chapter 1 without help. (T-320 passed, 2026-12-02)

## Phase 3b — Chapter 2 (done)

> Closed 2026-12-02 on RaymonT's call (see LOG): all three puzzles solvable (self-check, any client order); RaymonT's playtest found three bugs (T-339–T-341), fixed; no re-test by new players after the fixes. Chapter 2 now ends with Margot and a "Day Three" card into the town (T-342).

- **Target days:** 5–6
- **Goal:** staging puzzles work.
- **Deliverables:** market and farm; staging items (fish, gate, carrot, cupcake; decided 2026-12-02); Minou; Bastien; Mimi & Momo; sabotage beat.
- **Done when:**
  - [x] All 3 staging puzzles are solvable.
  - [x] Testers understand them from dialogue hints. (RaymonT's playtest; bugs fixed; not re-tested by new players)

## Phase 3c — Chapter 3 (done)

> Design change (2026-12-02, RaymonT): Day Three starts in the town. The festival is held there (SceneFlow area "festival" = levels/bernard_square.tscn as chapter 3), not in a new area.

> Started early (2026-12-02, Asher's call): the band's wooden stage is built now as a stand-alone scene (levels/props/wooden_stage.tscn, T-338 in Phase 3b's TASK.md), not placed in any area yet (T-351 places it).

> Design change (2026-12-04, Asher): The Tambourines are cut (too much art: Lucien, Tito, Noël). Chapter 3's third job is the finale crowd photo, taken in the festival square; the quest shows it as "???" until the Mayor and Ondine are done. The exhibition night becomes the ending sequence (no playable area).

- **Target days:** 6–7
- **Goal:** crowds, blocking and double exposure; the review puzzle (the finale crowd photo).
- **Deliverables:** festival; Mayor; Ondine (double exposure); the finale crowd photo in the festival square (every earlier client needs their old trick).
- **Done when:**
  - [x] All 3 jobs are solvable. (Chapter 3 self-check PASS on desktop and web, 2026-12-05)
  - [x] **Feature freeze at end of day 7.** (from 2026-12-05 only polish, fixes and release work)

## Phase 4 — Finale and wrap-up (done)

- **Target days:** 8–9
- **Goal:** the full game, start to every ending.
- **Deliverables:** (the final photo and credits were built in 3c, T-367/T-368: one ending, not judged); title screen intro (T-372); main menu, chapter select, settings, album (done 2026-12-04, T-369–T-371); audio pass; tuning; bug fixing; settings menu grows out of the Esc pause card added in Phase 3a (ui/pause_menu.gd); cozy look pass (glow/bloom, brightness and warm colour adjustments, screen-space sun rays; live view only, photos unchanged; see LOG 2026-11-30).
- **Done when:**
  - [x] Full playthrough to the credits. (self-checks: the opening through Chapter 3's final photo and the credits, 2026-12-05; a new-player run is T-363)
  - [x] No blocking bugs. (none known)

## Phase 5 — Release (CURRENT)

> Done early (2026-12-02, Rangga's call): unused 3D assets deleted from levels/assets and the rest sorted into readable folders; web index.pck 104 → 62 MB (see LOG). Any further size trim stays here.

- **Target days:** 10
- **Goal:** submitted.
- **Deliverables:** final web + Windows builds; itch.io page; screenshots/GIFs; credits.
- **Done when:**
  - [ ] Submitted before the deadline, with time to spare.

---

## Cut list (if behind schedule, cut in this order)

1. Album screen
2. Chapter select (keep Continue)
3. "Okay" ending (keep Great and Bad)
4. Ondine's double exposure (replace with a simpler timing job)
5. ~~The Tambourines' backstage phase~~ (whole band cut 2026-12-04)

Never cut: the exposure renderer, the opening's first photo, the finale.

## Working rules

- Before any work, read PLAN.md, TASK.md and LOG.md.
- Work only on tasks from the CURRENT phase.
- One task at a time: mark it "doing", implement, test, mark "done", add a LOG.md entry, then stop and report.
- Uncertain Godot class, method or setting: check the Godot 4 docs; never guess APIs.
- Closing a phase: record the "Done when" results in LOG.md, move CURRENT to the next phase, create its tasks in TASK.md.
- Any scope, design or schedule change: write a "Decision" in LOG.md, update PLAN.md, ask the team before continuing.
- Never add AI-generated art or audio. Code may be AI-written.
- Keep CREDITS.md updated whenever an asset is added.
