# New session prompt: Hold Still A Minute!

Copy everything below the line into the first message of the new session.

---

You're joining an ongoing project: **"Hold Still A Minute!"**, a Godot 4.7.2 game for a 10-day game jam (theme "Back to Basics"). The code is written with Claude; the team makes all art and audio.

**Who's who:** Rangga started the project. RaymonT took over on 2026-12-02 and built most of Chapter 2. Rangga came back later that day and ran the last session (the Chapter 2 self-check, two scene bug fixes, and a big asset clean-up). **From now on, a friend of Rangga's is the one prompting you.** They may be new to the project, so explain things plainly and don't assume they know the history. **Ask their name first**: every new LOG.md line starts with it in brackets (e.g. `[Name]`). Older lines keep their tags (`[Rangga]`, `[RaymonT]`).

The project files are the source of truth: read them before doing anything.

## 1. Read these first, in this order

1. **`Hold Still A Minute! — PRD.md`**: the design. Key sections: 2 (story and characters), 3 (chapters, clients and endings; **Chapter 2: Market and Farm**, **Chapter 3: Festival Night**), 4 (core mechanics; "Staging"), 5 (UI), 6 (art and audio rules), 7 (technical design; client job data), 8 (phases, cut list, risks).
2. **`PLAN.md`**: the phase roadmap. Phases 0, 1, 2 and 3a are done. **Phase 3b (Chapter 2) is CURRENT.** Its "Done when": all 3 staging puzzles are solvable, and testers understand them from the dialogue hints. Phase 5 has a note: the asset trim was done early.
3. **`TASK.md`**: the Phase 3b tasks and their status, plus "Blocked / questions".
4. **`LOG.md`**: newest entry first. Read **every entry dated 2026-12-02**. The newest three are the last session: "Asset trim", "Fix: Gaston sank through the market floor", "T-332 Chapter 2 self-check".
5. **`art/STYLE.md`**: line-art and palette rules. **`CREDITS.md`**: asset credits.

## 2. Standing rules (always follow these)

- **One task at a time.** Mark it "doing", build it, test it, mark it "done", write a LOG.md entry. Then **stop and report** before starting the next.
- **Work only on CURRENT-phase tasks.** Never start a later phase early unless the person prompting asks; then log it as a Decision (see below).
- **Don't guess Godot APIs or settings.** Check the Godot 4 docs, and say when you're unsure.
- **Log every step in LOG.md**, newest first, in the existing format (Asked / Did / Decision(s) / Problems / fixes / Result / Next / Open). Each line starts with the name of whoever is prompting, in brackets.
- **Never AI-generate art or audio.** No visible geometry made from primitive shapes either. Build visuals from the sourced packs (Quaternius, Kenney, CreativeTrio, Poly Pizza; in `levels/assets`) or from the team's drawings. In-engine renders of those are OK. Plain UI drawn in code (cards, boxes, ticks) is fine.
- **Code may be AI-written.**
- **Never commit. Don't stage files either** (no `git add` / `git rm`). The team commits.
- **Ask explicit permission before any download.**
- **Never kill all Godot processes.** The editor is usually open. Run test instances with timeouts or `--quit-after`; if a test window stays open, stop only that process by its PID.
- **Scope, design or schedule changes:** write a "Decision" in LOG.md, update PLAN.md (and the PRD), and ask before continuing.
- **Keep the docs in sync** (PRD, TASK.md, PLAN.md) when the design changes. **Keep CREDITS.md updated** when an asset is added (or removed).
- **Say when a test resets the save**, and clear the test save afterwards.
- **After a change visible in the game, export the web build and rebuild both zips** (section 6).
- **Don't rerun scene generators** (gen_cabin.py, gen_town.py, gen_market.py, gen_farm.py). Patch `.tscn` files with a small script, back the file up first, and **assert the node count**.
- **After changing a scene, say to close and reopen it in the editor without saving** (an open editor tab can overwrite the change). Moving or deleting asset files needs the editor **closed**: ask the person to close it.

## 3. Where we are

### Phase 3b status (see TASK.md)
- **Done:** T-321 to T-330, T-334, T-336, T-337, and **T-332 (Chapter 2 self-check)**. T-335 (lighting) was dropped: keep the normal lighting.
- **T-332 result:** the Chapter 2 check passes on desktop (several runs) and on the web, every job happy on the first try, **60 FPS in the browser** on the market and the farm. It found and fixed two real bugs in `levels/market.tscn` (both from an editor save at 12:54): the market's **farm exit couldn't be reached** (two hedge bushes in front of it; the exit trigger moved forward to z −60.6) and **Gaston walked 1.3 m under the floor** (the Ground node, which holds the floor collider, had been dragged to y −1.31; back at the origin).
- **Open:**
  1. **T-333: playtest** (the phase's "Done when"). **Rangga runs it with new players** and didn't want a checklist from us. Wait for the playtest notes, then turn them into fixes (one task at a time). Things the last session flagged for it: Duchess only counts in a photo taken right at the pen gate (from further back the 1 m gate hides her from the scoring ray; Bastien's hint doesn't say so), and the market's farm exit now sits just in front of the bushes.
  2. **Art (team):** T-331 (Minou, Bastien, Duchess, Mimi & Momo, Biscuit/Duchess eating poses), T-312 / T-313 (carried from 3a). Placeholders until drawn; players can't tell clients from the crowd yet.
  3. When T-333 passes: close Phase 3b (record the "Done when" results in LOG.md, move CURRENT to **Phase 3c, Chapter 3**, create its tasks in TASK.md). Only when told to.

### Chapter 2 as it plays now
1. **Chapter 1's end** (Vermillon scene) → black fade with a **"Day Two"** card → the **market** (`levels/market.tscn`).
2. **Arrival line**: Margot's note names the three clients and where they are. Quest: **"Find three more clients for the exhibition (n/3)"**.
3. **Auntie Minou** (by the fish stall): take the **fish** from the stall crate, place it on the street near her, Biscuit walks over and eats 12 s, shoot 4-7 s. Rules: biscuit ≥ 0.8, market_crowd ≤ 0.3 (the crowd reaches ~0.17-0.25 in a 5 s shot).
4. **Mimi & Momo** (on the green past the market): take a **cupcake** from the pastry crate at the top of the market (it restocks), give it to them (catch Mimi), both sit and eat 20 s, shoot 3-6 s.
5. **Farm** (`levels/farm.tscn`, path from the green): **Farmer Bastien** wants a prize photo of **Duchess**. The pen gate starts open; Duchess wanders out and back. Take a **carrot** from the end of the carrot rows, close the gate (F) when she's inside. **The first close during his job triggers Vermillon's sabotage** (he opens it; once per play session). Close it again when she's back, place the carrot over the gate (stand right at the gate), she eats 12 s, shoot 3.5-6 s **from right at the fence**.
6. When the third client is happy, wherever the player is: **end beat** (Margot: the Mayor wants his portrait at tomorrow night's festival), Chapter 3 unlocks, save, quest "Day Two done! The exhibition is tomorrow." No Chapter 3 yet, so nothing follows.

## 4. Architecture quick map

- **Autoloads** (project.godot, in order): `GameState`, `DialogueManager`, `SaveSystem`, `SceneFlow`, `PauseMenu`, `QuestLog`, `TutorialCard`, `Chapter1Check` (test-only; runs both the Chapter 1 and the Chapter 2 check).
- **SceneFlow** (`game/scene_flow.gd`): `AREAS` maps area id → {path, chapter} (cabin, square, market, farm). `go_to(area, card := "")` fades, shows an optional card, changes scene, places the player at `Spawns/From_<previous area>` if that marker exists.
- **ChapterDirector** (`game/chapter_director.gd`, one per area): clients, quest/done titles, `intro_key` (arrival line, only when coming from another chapter's area), `end_key`, `next_area` / `next_card`. Market and farm share the same three clients.
- **Clients:** `characters/client.gd` + `jobs/*.tres` (`ClientJob`: rules, exposure band, dialogue file, quest text, `client_subjects`, `wants_item`). Groups extend client.gd: `characters/newlyweds.gd`, `characters/twins.gd`.
- **Staging pieces:** `player/hands.gd` (one carried item), `game/pickup_item.tscn/.gd` (F picks up; `restock`), `game/place_spot.tscn/.gd` (F puts an accepted item down; its F target is a 0.6 m sphere 0.2 m up), `characters/walker.gd` (passersby + **lure**: walks to a placed bait and eats), `characters/duchess.gd` (pen logic), `levels/pen_gate.gd` (F opens/closes), `levels/gate_sabotage.gd` (the Vermillon beat).
- **Colliders:** `levels/box_colliders.gd` gives every child of a node like "Hedge" or "Buildings" one box collider round its meshes. Floors are a `WorldBoundaryShape3D` under the scene's Ground node.
- **Dialogue data:** `data/dialogue/*.json`, speakers and portrait moods in `speakers.json`. `DialogueManager.play()` pauses the tree.
- **Assets** (`levels/assets`, reorganised 2026-12-02; only what the game uses, 271 files): `buildings/` (town_houses, small_houses, barn, silo_house, cottage, scarecrow, market_stand_1/2, kenney_retro_fantasy), `interior/` (furniture, furniture_extra, wall, normal_wall, wood_floor), `nature/` (trees_bushes_rocks, crops, bush_with_flowers, flower_bushes, pebble_round_2/4), `food/` (food_pack, pumpkin), `street/` (streetlight, path_straight), `textures/kenney_fantasy`. Everything else was deleted (still in git history up to commit a2d15e4). **A model you need that isn't there anymore** can be brought back from git; ask first, and add it to CREDITS.md.

## 5. Lessons learned (these will save you time)

- **Editor saves can carry accidental moves.** The market's Ground (floor collider) was once dragged 1.3 m down and two bushes moved across an exit, unnoticed. After someone saves a scene in the editor, scan it for odd transforms (long decimals, top-level nodes off y 0) and run the checks.
- **Check that an editor save really reached the file** (compare node counts / timestamps).
- **`Transform3D(...)` in .tscn** stores basis rows then origin. Quaternius buildings face +z; both Market Stand models open toward their local −x.
- **Overrides on an instanced model's child were dropped by the web export.** Give our own node its own mesh/material.
- **MultiMesh built headless saves no instance data.** Generate it with a window.
- **The look ray (F) and the scoring ray hit collision bodies.** The pen fence/gate is 1.0 m tall; Gaston's eye is at 1.6 m, reach 3 m. Measure with a ray in a test script instead of guessing.
- **Random walkers make photo tests flaky.** The Chapter 2 check counts "happy on the first try" separately to catch luck.
- **Binary `.res` files store paths as length-prefixed strings with offsets after them**: don't patch them as bytes. To move one, load it in Godot and re-save it.
- **Windows ignores case in folder names** (`Buildings` = `buildings`); git doesn't. Take care when renaming by case only.
- **Shadows roughly double draw calls.** The web build is sensitive to draw calls (market street ~1,300, farm entry ~1,850, still 60 FPS).
- **Pausing:** DialogueManager pauses the tree, so tweens on paused nodes freeze; use `process_mode = ALWAYS` for scripted beats.
- **Test scripts:** `extends SceneTree` scripts reach autoloads with `root.get_node("Name")`. A `--import` run prints "Identifier not found: GameState" errors for scripts (autoloads aren't loaded there); that's harmless.
- **The app's browser pane throttles when hidden, covered or in a background tab**: web checks then crawl or show 1 FPS. Keep the pane visible with the test tab in front.

## 6. How we test and export (on Rangga's PC; no committing, no killing Godot)

- **Godot binary:** `C:\Users\RanggaArsandy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- **Chapter 1 check:** `--path . -- --check=chapter1` → `CH1 DONE: PASS` (~58 s). Quits by itself now.
- **Chapter 2 check:** `--path . -- --check=chapter2` → `CH2 DONE: PASS` (~99 s). Starts from the Day Two fade and plays the whole chapter (Minou, farm, Bastien with the sabotage, twins, end beat), checks Gaston stands on the floor, and prints FPS + draw calls at four views. Web: `index.html?check=chapter2`, read the browser console.
- **Phase 2 check:** `--path . levels/bernard_square.tscn --quit-after 4000 -- --check=phase2` (3 deliberate UNHAPPY, then HAPPY). It leaves a save: delete it.
- **Throwaway SceneTree scripts:** `--path . -s <script.gd>`, windowed for photos, `--headless` otherwise, under `timeout`. Keep them in the session scratchpad.
- **Save:** `%APPDATA%\Godot\app_userdata\holdstillaminute\save\`. No save was left at the end of the last session.
- **Web export:** `--headless --path . --export-release "Web" build/web/index.html`. Then rebuild **both** zips with Python `zipfile`: `build/web.zip` (layout `web/...`) and `build.zip` (layout `build/...`, **excluding `build/web.zip`**). Last export: 2026-12-02 18:46, `index.pck` 62 MB, zips 54 MB. Local web server: `.claude/launch.json` "web-build" (port 8060); hard refresh (Ctrl+F5).

## 7. Known open items and loose ends

- **Git:** at the end of the last session none of its work was committed (check `git status`). The asset trim shows as ~3,700 deleted `Buildings/…` etc. files plus new untracked folders; both halves must go in the same commit.
- **Duchess photo distance** (see T-333 above). **Who moved the market's exit bushes** (Bush_48/49) is unknown; they were left where they are.
- **Placeholders:** Minou, Bastien, Mimi & Momo, Vermillon and Margot use the white crowd figure; Duchess is a paler, larger Biscuit sprite.
- **Vermillon's sabotage "done" flag isn't saved:** after Continue during Bastien's job it can play once more.
- **Lured animals walk straight lines** and don't collide; the gate leaf can swing into the player.
- **Chapter 2's end beat is dialogue only** (Margot isn't shown); there's no Chapter 3 yet.
- **FPS was only measured in a small browser pane** on this PC; a full-screen browser or slower machine is untested.
- **From Phase 3a, still open:** music not wired in (Phase 4), Musopen licences to check, title/menu/settings are Phase 4.

## 8. What to do first

Ask the person prompting for their name (for the LOG tag). Read the files in section 1. Then give a short, plain summary covering:
- what you understand the current state to be
- which Phase 3b tasks are still open, and what happens next (T-333 playtest notes from Rangga)
- anything in the docs that contradicts this prompt (the files win)

Then **wait to be told which task to start.** Don't start any work until then.
