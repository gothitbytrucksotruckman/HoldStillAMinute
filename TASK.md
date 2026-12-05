# TASK — Phase 5: Release (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): submitted before the deadline, with time to spare.

Builds on Phases 3c and 4 (closed 2026-12-05, Rangga's call; their task list is in LOG.md): the whole game plays from the title screen through Chapter 3's final photo to the credits. Feature freeze is on: only polish, fixes and release work from here.

## Polish
- [x] T-373 | Game name "Hold Still A Minute!" in the window and browser tab (was "holdstillaminute"); pin the save folder so existing saves and settings stay where they are; check an old save still loads | Rangga | done (project.godot: custom user dir "godot/app_userdata/holdstillaminute", the old path on both Windows and web)
- [x] T-374 | Loading screen: replace Godot's logo splash with a plain background (an image from the team later, if they make one) | Rangga | done (project.godot boot_splash: no image, paper #E7E7E7 like the menu cards)
- [x] T-375 | Game icon (browser tab, Windows .exe) from the team's own art, no AI art; hook it up | team (art), Rangga (hook-up) | done (the team's art/game-logo.png, resized only: icon.png 256 px is the project icon, checked on the web favicon and the exe; art/game-logo-title.png 720 px sits above the title-screen menu card on the main page; the full-size original stays out of the builds)

## Builds
- [x] T-376 | Windows export preset; build it; check it starts and plays through | Rangga | done (export_presets.cfg "Windows": one exe with the game inside, build/windows/HoldStillAMinute.exe; all three chapter checks PASS on it; zipped as build/windows.zip)
- [x] T-377 | Final checks on the web and Windows builds (all three chapter checks), release zips | Rangga | done (20:05 builds: exe and web PASS on all three chapters; web 60 FPS at 1920x1080 with shadows and MSAA on; zips match the builds: build/web.zip for itch.io, build/windows.zip)

## Page and playtest (team)
- [ ] T-363 | (carried from 3c) Playtest: new players finish the game; also look at the Mayor/Ondine sprite sizes, the farm ambience volume, the credits music, and the new box sounds (oven timer and shutter levels) | team | todo
- [x] T-378 | Screenshots for the itch.io page | team | handed to the team (Rangga, 2026-12-05): the team takes them, not Claude
- [ ] T-379 | itch.io page | Asher, ReymonT, Salman | todo
- [ ] T-380 | Video clip / trailer | Salman | todo
- [ ] T-381 | CREDITS.md: credit the new box sounds (audio/Oven Timer.mp3, audio/Shutter Camera.mp3) if they come from outside the team | team | todo
- [ ] T-382 | Submit | team | todo

## Blocked / questions

- Still placeholders (not blocking): the festival and street crowd are the plain crowd.png figures.
- Owners: code by whoever is prompting Claude (RaymonT, Rangga, Asher); art and audio go to the team.
- Carried: web index.pck 53.4 MB (2026-12-05, with the logo); 60 FPS on the web at 1920x1080 with sun shadows and MSAA 4x on (T-377, this PC); a slower PC is untested (Settings can turn anti-aliasing off). Thin character lines fade at ~6 m.
- Carried from 3b: Duchess only counts in a photo taken from right at the pen fence (RaymonT: no hint, on purpose).
