# New session prompt: Hold Still A Minute!

Copy everything below the line into the first message of the new session.

---

You're joining an ongoing project: **"Hold Still A Minute!"**, a Godot 4.7.2 game for a 10-day game jam (theme "Back to Basics"). The code is written with Claude; the team makes all art and audio. Rangga started the project; **RaymonT** took over as programmer and lead on 2026-12-02 and ran the last session. Whoever is continuing now (Rangga or RaymonT) is "me" below. This prompt explains where we are and what the last session did. The project files are the source of truth, so read them before doing anything.

## 1. Read these first, in this order

1. **`Hold Still A Minute! — PRD.md`**: the design. Key sections: 2 (story and characters), 3 (chapters, clients and endings; **Chapter 2: Market and Farm**), 4 (core mechanics; **"Staging"**), 5 (UI), 6 (art and audio rules), 7 (technical design; **client job data table**), 8 (phases, cut list, risks).
2. **`PLAN.md`**: the phase roadmap. Phases 0, 1, 2 and 3a are done. **Phase 3b (Chapter 2) is CURRENT.** Its "Done when": all 3 staging puzzles are solvable, and testers understand them from dialogue hints.
3. **`TASK.md`**: the Phase 3b tasks and their status, plus "Blocked / questions".
4. **`LOG.md`**: newest entry first. Read **every entry dated 2026-12-02** (the whole last session, from "Docs brought in line" to "T-337 Market backdrop").
5. **`art/STYLE.md`**: line-art and palette rules. **`CREDITS.md`**: asset credits.

## 2. Standing rules (always follow these)

- **One task at a time.** Mark it "doing", build it, test it, mark it "done", write a LOG.md entry. Then **stop and report** before starting the next.
- **Work only on CURRENT-phase tasks.** Never start a later phase early.
- **Don't guess Godot APIs or settings.** Check the Godot 4 docs, and say when you're unsure.
- **Log every step in LOG.md**, newest first, in the existing format (Asked / Did / Decisions / Problems / fixes / Result / Next / Open). Each line starts with the name of whoever is working: `[RaymonT]` or `[Rangga]` (ask if unsure). Older lines keep their tags.
- **Never AI-generate art or audio.** No visible geometry made from primitive shapes either. Build visuals from the sourced packs (Quaternius, Kenney, CreativeTrio, Poly Pizza models; in `levels/assets`) or from the team's drawings. In-engine renders of those are OK. Plain UI drawn in code (cards, boxes, ticks) is fine.
- **Code may be AI-written.**
- **Never commit. Don't stage files either** (no `git add` / `git rm`). We commit ourselves.
- **Ask explicit permission before any download.**
- **Never kill all Godot processes.** The editor is usually open. Run test instances with timeouts or `--quit-after`; if a test window stays open, stop only that process by its PID.
- **Scope, design or schedule changes:** write a "Decision" in LOG.md, update PLAN.md (and the PRD), and ask before continuing.
- **Keep the docs in sync** (PRD, TASK.md, PLAN.md) when the design changes.
- **Keep CREDITS.md updated** when an asset is added.
- **Say when a test resets the save**, and clear the test save afterwards.
- **After a change visible in the game, export the web build and rebuild both zips** (section 6).
- **Don't rerun scene generators** (gen_cabin.py, gen_town.py, and the last session's gen_market.py / gen_farm.py). Patch `.tscn` files with a small script, back the file up first, and **assert the node count**.
- **After changing a scene, say to close and reopen it in the editor without saving** (an open editor tab can overwrite the change).

## 3. Where we are

### Phase 3b status (see TASK.md)
- **Done:** T-321 (Day Two start), T-322 (market), T-334 (farm), T-323 (placing items), T-324 (lure), T-325 (pen gate + Duchess), T-326 (Auntie Minou), T-327 (Farmer Bastien), T-328 (Mimi & Momo), T-329 (Vermillon's sabotage), T-330 (Chapter 2 dialogue + end beat), T-336 (path streaks: nothing to fix), T-337 (market backdrop). T-335 (lighting) was **dropped** on RaymonT's word: keep the normal lighting.
- **Next:**
  1. **T-332: Chapter 2 self-check**, desktop and web, like `game/chapter1_check.gd` (arrival → Minou → farm, Bastien with the sabotage → twins → end beat). Run each job several times: Minou's job passed once by luck before its crowd limit was fixed. Also **measure browser FPS** on the farm and the market (both draw far more than the town; see section 7).
  2. **T-333: playtest** (the phase's "Done when"): new players play Chapter 2, testers watch silently; pass = they solve all 3 puzzles from the dialogue hints. A person runs it; prepare a checklist and turn the notes into fixes.
  3. **Art (team):** T-331 (Minou, Bastien, Duchess, Mimi & Momo, Biscuit/Duchess eating poses), T-312 / T-313 (carried from 3a). Placeholders are fine until drawn, but players can't tell clients from the crowd yet.

### Chapter 2 as it plays now
1. **Chapter 1's end** (Vermillon scene) → 1.5 s → black fade with a **"Day Two"** card → the **market** (`levels/market.tscn`, SceneFlow area `&"market"`, chapter 2).
2. **Arrival line** (`chapter2.json` "arrive"): Margot's note names the three clients and where they are. Quest: **"Find three more clients for the exhibition (n/3)"**.
3. **Auntie Minou** (by the fish stall): a clear Biscuit, no market crowd. Take the **fish** from the stall crate, place it on the street near her (**FishSpot**), Biscuit walks over and eats 12 s, shoot 4-7 s. Rules: biscuit ≥ 0.8, market_crowd ≤ 0.3.
4. **Mimi & Momo** (on the green past the market): they run circles. Take a **cupcake** from the pastry crate at the top of the market (it restocks), give it to them, both sit and eat 20 s, shoot 3-6 s. Rules: mimi ≥ 0.8, momo ≥ 0.8. If missed, they get up and take another cupcake.
5. **Farm** (`levels/farm.tscn`, `&"farm"`, through the path from the green; exits both ways keep the quest list): **Farmer Bastien** wants a prize photo of **Duchess**. The pen gate **starts open** and Duchess wanders out and back. Take a **carrot** from the end of the carrot rows (field's south fence), close the gate (F) when she's inside. **The first close during his job triggers Vermillon's sabotage** (he opens it, she runs out; once per session). Close it again when she's back, place the carrot over the gate (**CarrotSpot**, stand close to the gate), she eats 12 s, shoot 3.5-6 s. Rule: duchess ≥ 0.8. With the gate open she ignores the carrot.
6. When the third client is happy, wherever the player is: **end beat** (`chapter2.json` "end", Margot's news: the Mayor wants his portrait at tomorrow night's festival), Chapter 3 unlocks, save, quest "Day Two done! The exhibition is tomorrow." No Chapter 3 yet, so nothing follows.

## 4. Architecture quick map

- **Autoloads** (project.godot, in order): `GameState`, `DialogueManager`, `SaveSystem`, `SceneFlow`, `PauseMenu`, `QuestLog`, `TutorialCard`, `Chapter1Check` (test-only).
- **SceneFlow** (`game/scene_flow.gd`): `AREAS` maps area id → {path, chapter} (cabin, square, market, farm). `go_to(area, card := "")` fades out, shows an optional card (e.g. "Day Two") on the black, changes scene, then places the player at `Spawns/From_<previous area>` if that marker exists. `GameState.current_area` still names the previous area during the new scene's `_ready`.
- **ChapterDirector** (`game/chapter_director.gd`, one per area): `clients`, `quest_title`, `done_title`, `intro_key` (arrival dialogue, only when coming from another chapter's area), `end_key`, `next_area` / `next_card` (where to go after the end beat). Market and farm each have one with the same three clients, so progress counts across both.
- **Clients:** `characters/client.gd` + `jobs/*.tres` (`ClientJob`: rules, `ExposureBand`, `dialogue_file`, `quest_text`, `client_subjects` (who counts as "the client" for the see-through FUNNY reaction), `wants_item`). Pairs/groups extend client.gd: `characters/newlyweds.gd`, `characters/twins.gd`.
- **Staging pieces (Phase 3b):**
  - `player/hands.gd`: one carried item; `hold(id, name, icon, node)`, `take(keep_node := false)` (gives the item away and frees its node, or hands the node over for placing).
  - `game/pickup_item.tscn/.gd`: an item in the world, F picks it up (kept, not freed). `restock = true` leaves a copy behind (cupcake).
  - `game/place_spot.tscn/.gd` (`PlaceSpot`, group "place_spots"): F with an accepted item (`accepts`) puts it there; signals `placed` / `removed`. Only clickable while it can take the item.
  - `characters/walker.gd`: passersby; **lure**: set `lure_items` and the walker goes to a matching placed item, eats `eat_time` s (still), goes back to its path; `lure_cooldown` before it comes again; signals `eating_started` / `eating_finished`.
  - `characters/duchess.gd` (extends walker): pen logic with `gate`, `gate_in`, `gate_out`, `roam` markers.
  - `levels/pen_gate.gd` (extends box_colliders.gd): F opens/closes, signal `toggled`.
  - `levels/gate_sabotage.gd`: the Vermillon beat.
- **Dialogue data:** `data/dialogue/*.json` (`minou`, `bastien`, `twins`, `chapter2` added), speakers and portrait moods in `speakers.json`.
- **QuestLog, TutorialCard, PauseMenu, DialogueManager, camera:** unchanged from Phase 3a (see the Phase 3a LOG entries); `DialogueManager.play()` pauses the tree.

## 5. Lessons learned (these will save you time)

- **Check that an editor save really reached the file.** Once the farm "was saved" but the file on disk was unchanged (still the script-written version, no `unique_id` lines). Compare node counts / timestamps before building on it.
- **`Transform3D(...)` in .tscn** stores basis rows then origin. Quaternius buildings face +z; both Market Stand models open toward their local −x.
- **Overrides on an instanced model's child were dropped by the web export.** Give our own node its own mesh/material (`material_override` on our own MeshInstance3D is fine; the scarecrow's .mtl has a black diffuse, so it has its own material).
- **MultiMesh built headless saves no instance data.** Generate it with a window.
- **The look ray (F) hits collision bodies and areas.** A fence/gate is 1.0 m tall; to place something over it, the ray from Gaston's eye (1.6 m) must clear the top, and reach is 3 m. Measure with a ray in a test script instead of guessing.
- **Random walkers make photo tests flaky.** Run a job test several times before trusting a pass; walkers along the street stay in view, so long exposures don't erase them as much as you'd expect (crowd limits of 0.25-0.3 work, 0.2 doesn't).
- **White streaks seen from above in the editor are the placeholder figures** (Y-billboard sprites squash flat from high angles). At eye level they're fine.
- **Shadows roughly double draw calls** (tried and dropped in T-335). The web build is sensitive to draw calls.
- **The nature pack `levels/assets/TreesnNature/FBX-20261128T120447Z-1-001` renders pure white** (textures missing): don't use it. All the packs' flowers are the same teal; tall grass reads as sticks.
- **Pausing:** DialogueManager pauses the tree, so tweens on paused nodes freeze; use `process_mode = ALWAYS` for scripted beats (see `gate_sabotage.gd`).
- **Test scripts:** `extends SceneTree` scripts reach autoloads with `root.get_node("Name")`. Godot buffers `print` and loses it when `timeout` kills the process: write output to a file or use `--quit-after`, and give every loop a limit. Typed exports need typed values (`Array([...], TYPE_STRING_NAME, &"", null)`).
- **`game/chapter1_check.gd` doesn't quit by itself** after `CH1 DONE`: run it under `timeout`, then make sure only the editor's Godot process is left.
- **The app's browser pane throttles when hidden or covered**, so web FPS checks need it visible.

## 6. How we test and export (no committing, no killing Godot)

- **Godot binary:** `C:\Users\RanggaArsandy\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- **Throwaway SceneTree scripts:** `--path . -s <script.gd>`, windowed for photos/screenshots, `--headless` otherwise, under `timeout`. The last session's test scripts (t323-t330, in its scratchpad) are gone with it; recreate from the LOG descriptions. The windowed job tests drive the real camera: raise, `_open_shutter()`, wait `accumulator.open_time`, `_close_shutter()`, peek, hand over.
- **Chapter 1 self-check:** `--path . --quit-after 300000 -- --check=chapter1` → `CH1 DONE: PASS` (~59 s). It now continues into the market and checks the Day Two card, arrival line and quest.
- **Phase 2 self-check:** `--path . levels/bernard_square.tscn --quit-after 4000 -- --check=phase2` (clicks through the arrival line first). It leaves a save: delete it.
- **Flood-fill walk check:** player capsule r 0.3, h 1.7 on a 0.5 m grid; free the Player first (it blocks the fill). Town ≈ 1,440 m², market ≈ 1,021 m², farm ≈ 1,695 m².
- **Save:** desktop save in `%APPDATA%\Godot\app_userdata\holdstillaminute\save\`. No save was left at the end of the last session.
- **Web export:** `--headless --path . --export-release "Web" build/web/index.html`. Then rebuild **both** zips with Python `zipfile`: `build/web.zip` (layout `web/...`) and `build.zip` (layout `build/...`, **excluding `build/web.zip`**). Last export: 2026-12-02 12:42, `index.pck` ≈ 104 MB. Local web server: `.claude/launch.json` "web-build" (port 8060); hard refresh (Ctrl+F5).

## 7. Known open items and loose ends

- **Browser FPS unmeasured** for the farm (~935-1,800 draw calls depending on view) and the market (~1,340 on the street with the backdrop; the town is ~755 and ran at 60 FPS). If slow: cut the market's back-row houses (node "Backdrop"), merge the farm's grass tufts / flowers / crop plants into MultiMeshes.
- **Placeholders:** Minou, Bastien, Mimi & Momo, Vermillon and Margot use the white crowd figure; Duchess is a paler, larger Biscuit sprite. Clients are hard to tell from the crowd (the arrival line says where they are).
- **Vermillon's sabotage "done" flag isn't saved:** after Continue during Bastien's job it can play once more.
- **Lured animals walk straight lines** and don't collide; the gate leaf can swing into the player.
- **Chapter 2's end beat is dialogue only** (Margot isn't shown); there's no Chapter 3 yet.
- **Not played by hand yet:** the whole of Chapter 2 has only been run by test scripts.
- **CREDITS.md** is up to date for the Phase 3b assets (Barn, Silo House, Market Stands, Crops, Pumpkin, Bush with Flowers, Flower Bushes, Pebble Round, Rock Path Round Wide, Scarecrow (CC BY 3.0)). The downloaded zips sit next to their unzipped folders in `levels/assets/`.
- **From Phase 3a, still open:** music not wired in (Phase 4), Musopen licences to check, title/menu/settings are Phase 4, `index.pck` trim is Phase 5.

## 8. What to do first

Read the files in section 1. Then give a short summary covering:
- what you understand the current state to be
- which Phase 3b tasks are still open, and what T-332 needs
- anything in the docs that contradicts this prompt (the files win)

Then **wait to be told which task to start.** Don't start any work until then.
