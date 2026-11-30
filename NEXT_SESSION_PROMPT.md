# New session prompt: Hold Still A Minute!

Copy everything below the line into the first message of the new session.

---

You're joining an ongoing project: **"Hold Still A Minute!"**, a Godot 4.7.2 game for a 10-day game jam (theme "Back to Basics"). I'm Rangga, the team lead. You write the code; the team makes all art and audio. This prompt explains where we are. The project files are the source of truth, so read them before doing anything.

## 1. Read these first, in this order

1. **`Hold Still A Minute! — PRD.md`**: the design. Key sections:
   - 1: overview, constraints, judging
   - 2: story and characters
   - 3: chapters, clients and endings. The "Opening: Gaston's cabin" part was rewritten this week.
   - 4: core mechanics
   - 5: UI
   - 6: art and audio rules
   - 7: technical design
   - 8: phases, cut list and risks
2. **`PLAN.md`**: the phase roadmap and its working rules. Phases 0, 1 and 2 are done. **Phase 3a (Opening + Chapter 1) is CURRENT.** Its "Done when" check: a new player finishes Chapter 1 without help.
3. **`TASK.md`**: the Phase 3a tasks and their status, plus the "Blocked / questions" notes.
4. **`LOG.md`**: newest entry first. Read at least the 2026-11-29 and 2026-11-30 entries. They record every decision and fix, and what each test showed.
5. **`art/STYLE.md`**: the line-art and palette rules. **`CREDITS.md`**: asset credits.

## 2. Standing rules (always follow these)

- **One task at a time.** Mark it "doing", build it, test it, mark it "done", and write a LOG.md entry. Then **stop and report** before starting the next.
- **Work only on CURRENT-phase tasks.** Never start a later phase early.
- **Don't guess Godot APIs or settings.** Check the Godot 4 docs, and say when you're unsure.
- **Log every step in LOG.md**, newest first. Each line starts with `[Rangga]`, using the existing entry format (Did / Decisions / Problems / fixes / Result / Next).
- **Never AI-generate art or audio.** No visible geometry made from primitive shapes either. Build visuals from the sourced packs (Quaternius, Kenney: CC0, in `levels/assets`) or from the team's drawings. In-engine renders of those assets are OK; `art/plates/first_plate_fireplace.png` is one.
- **Code may be AI-written.**
- **Never commit.** I commit myself.
- **Ask explicit permission before any download.**
- **Never kill all Godot processes.** My editor is usually open. Run test instances with timeouts or `--quit-after`.
- **Scope, design or schedule changes:** write a "Decision" in LOG.md, update PLAN.md, and ask me before continuing.
- **Keep the docs in sync.** When the story or design changes, update the PRD, TASK.md and PLAN.md too.
- **Keep CREDITS.md updated** when an asset is added.

## 3. Where we are

### Phases 0–2 (done)
- **The exposure camera:**
  - Right-click raises the box (a view "inside the box": black with a round hole).
  - Holding left-click exposes the plate in real time: still things stay sharp, moving things become ghosts.
  - There is an old-photo shader, an exposure band, and 3 plates per job.
  - E opens the peek screen to Keep or Discard the photo, and the shutter is blocked until you decide.
  - Scoring uses PhotoSubject raycasts.
- **The client loop:** talk with F, a job starts, you hand over a kept photo, and the client judges it as HAPPY, UNHAPPY or FUNNY (FUNNY = they came out as a ghost). Running out of plates restarts the job. There is also an album, a save system and a Tab note card.
- **Bernard the Bronze** is fully playable, including failing and retrying.

### Phase 3a progress (see TASK.md for details)
- **Done:**
  - T-301 SceneFlow (moving between areas with a fade, chapter, save)
  - T-302 Chapter 1 progression
  - T-307 Babette
  - T-308 Held item
  - T-309 Jules & Amélie
  - T-310 the Vermillon/Margot scene
  - T-311 dialogue
  - T-303 cabin + clearing
  - T-304 Biscuit
  - T-305 opening sequence
  - T-316 forest path to town
- **Open:**
  - **T-306** Town: built and tested; tune after the playtest.
  - **T-312 / T-313** Art by the team; placeholders are in use.
  - **T-314** Web-build check of the opening through Chapter 1.
  - **T-315** Playtest with a new player.

### The full game flow as it runs now
The project's main scene is `levels/opening_wake.tscn`.

1. **`levels/opening_wake.tscn` + `.gd`:** a 2D hand-drawn wake-up animation over a live 3D bed seen from above.
   - The 158 frames in `art/cutscenes/opening/gaston_wake/scene_1/` are only 8 distinct drawings held for different lengths. Only those 8 are loaded, each with its hold length, at 24 fps (about 6.6 s).
   - The animation fills the screen height. Frames are drawn on a 1920×1080 canvas.
   - At the end it fades to the cabin (SceneFlow area `&"cabin"`).
2. **`levels/cabin.tscn`:** Gaston's one-room cabin in a forest clearing.
   - **The cabin:** Kenney Retro Fantasy pieces at scale 4 (1 unit = 4 m), 12×8 m inside.
   - **Furniture:** bed, workbench with the box, a "windowsill" dresser under the front-left window with a potted cactus on it, fireplace, bookcase, table and chair.
   - **The front door stands open:** a Kenney `wall-flat-gate` arch plus a Quaternius `Door_2` leaf swung into the room. The team is polishing the door in the editor.
   - **Biscuit:** `characters/biscuit.png`, a static sprite slid back and forth along the dresser behind the cactus, using `characters/walker.gd`.
   - **Outside:** a clearing closed by a ring of bushes with trees behind. A dirt forest path leads south to a `TownExit` (`levels/area_exit.gd`), which takes the player to `&"square"`.
3. **`levels/opening_director.gd`** (the OpeningDirector node in the cabin) runs the opening:
   1. "wake" lines, then a hint.
   2. The player has **no box** (PhotoCamera disabled and its HUD hidden) until they press F ("Look") on the box on the workbench.
   3. "box_found" lines, then the fireplace plate is shown on a paper card during "plate_found".
   4. The player gets the box, and the "Try it" tutorial job starts (`jobs/first_photo.tres`: the cactus must be visible, band 2–8 s, plates refill so it can't be failed), with step-by-step hints.
   5. A miss plays "first_photo_miss". A hit lowers the box and plays "first_photo".
   6. Margot (a crowd placeholder sprite by the door) appears, the view turns to her, and she says her "margot" lines about the exhibition in 3 days.
   7. The game saves, and the hint says "Head out the door and follow the path to town."
   - **Before the box:** walking out the door triggers "door_not_yet" and turns Gaston back into the room.
   - **Opening done** = GameState `first_photo` satisfied. Reloading the cabin then skips the opening.
   - **Dialogue:** `data/dialogue/opening.json`.
4. **`levels/bernard_square.tscn`:** the Chapter 1 town, starting at South Street (spawn (4, 0, 54.5)).
   - The route: South Street → Statue Plaza (Bernard) → lane → Market Square (Babette's shop) → east lane → walled garden (Jules & Amélie, with the calming flower in the garden).
   - When all three clients are happy, the Vermillon scene plays (`levels/vermillon_scene.gd`) and Chapter 2 unlocks.
   - To test the town alone: open the scene and press F6.

### Architecture quick map
- **Autoloads:**
  - `GameState`: chapter, area, satisfied clients, album, settings.
  - `DialogueManager`: `await DialogueManager.play(lines)`. It **pauses the tree** and has `line_started` / `finished` signals.
  - `SaveSystem`.
  - `SceneFlow`: `await SceneFlow.go_to(&"area")`. The `AREAS` dictionary maps an area id to a scene and a chapter.
- **Player** (`player/player.tscn`): `PhotoCamera` (`camera/photo_camera.gd`), `Interactor` (F, ray, `game/interactable.gd`), `Hands` (held item), note card, interact hint.
- **Jobs:**
  - `jobs/*.tres` are `ClientJob` resources: rules, `ExposureBand`, plates, dialogue file.
  - Judging: `ClientJob.judge(scores, open_time)`.
  - Clients: `characters/client.gd`.
- **Dialogue data:** `data/dialogue/*.json`, loaded with `DialogueData.lines(file, key)`.
- **Box colliders:** imported models have no collision. `levels/box_colliders.gd` gives each child a box at runtime; with `trunk_only` it gives trees a thin post instead.

## 4. Lessons learned (these will save you time)

- **Don't rerun the generators.** `cabin.tscn` and the town were first built by scratchpad scripts (`gen_cabin.py`, `gen_town.py`), but the team now edits them in the editor. **Patch the `.tscn` directly**; never regenerate them.
- **`Transform3D(...)` in .tscn files:** its 12 numbers are easy to get wrong. When writing scenes by hand, use `rotation = Vector3(...)` and `scale = Vector3(...)` instead.
- **Kenney wall panes have zero thickness**, and the door panel has the door baked in. The cabin therefore uses hand-placed box colliders (`CabinWalls`) with a 1.6 m gap for the doorway.
- **Kenney `roof-edge`** has one gable end and one hipped end. The cabin roof is two full-length copies with their gables at opposite ends; the second sits 2 cm higher.
- **Pausing:** DialogueManager pauses the tree, so tweens on paused nodes freeze. Lower or raise the box and finish camera moves *before* starting dialogue, or give the node `process_mode = ALWAYS`.
- **Peek screen signals:** `photo_kept` / `photo_discarded` fire while the peek screen is still closing, so connect to them with `CONNECT_DEFERRED`.
- **Text-editing scenes with regex:** a pattern like `[^\[]` also matches a newline and can swallow many blocks. Assert the node count before writing the file.
- **Sprite scales differ from STYLE.md:**
  - `crowd.png` uses pixel_size 0.000789 (about 1.7 m).
  - Biscuit's drawing is 1251 px tall inside a 1791×2537 canvas, scaled to 0.45 m.
  - Thin lines break up at a distance (a known issue with Bernard).
- **Web memory:** keep 2D animation frames few and cropped. A full 1920×1080 frame costs about 8 MB of video memory.

## 5. How we test (no committing, no killing Godot)

- **Godot binary:** `C:\Users\RanggaArsandy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- **Tests are throwaway SceneTree scripts in your scratchpad**, run like this:
  - `--path . -s <script.gd>`, windowed if it takes screenshots, `--headless` otherwise.
  - Always run them under a `timeout`.
  - Last session's scripts were: `cabin_check.gd`, `opening_play.gd` (the full opening), `path_walk.gd` (path → town), `town_check.gd`, `babette_play.gd`, `newlyweds_play.gd`, `vermillon_play.gd`. They live in the old session's scratchpad, so recreate them as needed.
- **Flood-fill walk check:** fill outward from the spawn with the player's capsule (radius 0.3, height 1.7) on a 0.5 m grid, and report the walkable area and any leaks outside the planned area.
- **Play-through tests:** drive the game by sending `interact` input actions, call `PhotoCamera.set_raised` / `_open_shutter` / `_close_shutter` / `peek` directly, and take screenshots of key moments to check them visually.
- **Phase 2 self-check:** it lives in `bernard_square`. Run it with that scene path plus `--quit-after 5000 -- --check=phase2`.
- **New PNGs:** run `--headless --import` once so Godot imports them.
- **The test scripts delete the save file.** Tell me when a test resets my progress.

## 6. Known open items and loose ends

- **Placeholders:** Margot and Vermillon use the grey crowd sprite (T-312). Babette, Jules & Amélie and the calming item are placeholders too (T-313).
- **Unused music:** `audio/` has `MenuAudioRealOne.mp3` and `GameplayProbsAudio.mp3`, not wired into anything yet. The audio pass is Phase 4 unless I say otherwise. CREDITS.md lists the music and wind sources.
- **Unused files:** `levels/workshop.tscn` (the old placeholder) isn't used anymore and hasn't been deleted. The 150 duplicate wake frames still get exported.
- **Web build:** `index.pck` was 40.7 MB (trim in Phase 5). The opening has never been checked in the web build (that's T-314).
- **Title screen, menu and chapter select** are Phase 4.

## 7. What to do first

Read the files in section 1. Then give me a short summary covering:
- what you understand the current state to be
- which Phase 3a tasks are still open
- anything in the docs that contradicts this prompt (the files win)

Then **wait for me to pick the next task.** Don't start any work until I do.
