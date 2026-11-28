# Line-art style sheet

One line weight and one palette for everything 2D: world sprites, first-person hands, portraits, UI (PRD section 5 and 6).

## Line

- **Ink color:** `#2F2F2F`, not pure black (matches the darkest Quaternius material).
- **One stroke:** solid, round caps, no tapering, no sketchy double lines.
- Outline every shape. Inner lines (folds, faces) may use the same weight or 1/2 of it, never thinner.

### World sprites (characters, pets, crowd)

| Rule | Value |
| --- | --- |
| Export scale | **512 px = 1.7 m** (an average adult, head to feet) |
| Line weight | **6 px** at export size |
| Godot `pixel_size` | **0.00332** for every character sprite (1.7 / 512) |
| Canvas | Transparent background, figure feet on the bottom edge plus ~8 px margin |
| Taller/shorter characters | Same scale and line: a 1.2 m twin is ~360 px, a 1.9 m mayor ~572 px. Never resize a finished sprite. |

Why: in T-012 the crowd test (2138 px tall, ~10 px line = 0.5% of height) lost its outline beyond ~2 m. 6 px on 512 px (1.2%) keeps the line ≥ 1.5 px on a 1080p screen up to ~10 m with Godot's default 75° camera field of view. Same `pixel_size` everywhere = same on-screen line weight for every character.

### Screen-space art (hands, portraits, UI)

| Rule | Value |
| --- | --- |
| Reference screen | 1920 × 1080 |
| Draw size | 2× the final display size |
| Line weight | **8 px at 2×** (4 px on screen) |
| Portraits | Display 256 × 256 → draw 512 × 512 |
| First-person hands | Draw at 2× their on-screen size; same 8 px line |
| UI icons, buttons, note card | Same 8 px line at 2× |

## Palette

Taken from the Quaternius materials in `levels/assets` (most used colors). Use only these for fills; add a color only by updating this table.

| Role | Hex | From 3D material |
| --- | --- | --- |
| Ink (lines) | `#2F2F2F` | Black |
| Paper (base fill, skin of "blank" crowd) | `#E7E7E7` | Bark / Light |
| Light grey | `#A3A3A3` | White |
| Stone grey | `#7E7D7B` | Grey |
| Wood brown | `#62433E` | Wood |
| Dark brown | `#5C3F2A` | DarkWood |
| Leaf green | `#4B623E` | Green |
| Fresh green | `#77A15A` | Green |
| Teal | `#56736A` | Main |
| Slate blue | `#687D8C` | Glass |
| Cream | `#A38B67` | LightYellow |
| Ochre | `#B18C52` | LightOrange |
| Orange | `#A96F45` | Orange |
| Brick red | `#A34A3B` | Red |

Notes:
- **No pure white (`#FFFFFF`).** Sprites are unshaded, so white fills look brighter than the lit 3D world (seen in T-012). Use Paper `#E7E7E7`.
- Skin tones: mix from Paper, Cream and Orange; add to this table once the main cast is drawn.
- Photos are black and white (shader), so every character must also read clearly in grayscale: keep a clear value contrast between a character and the ground/walls behind them.

## File checklist

- PNG, transparent background, sRGB.
- World sprites: `characters/<name>/<state>_<frame>.png`, e.g. `characters/crowd/walk_01.png`.
- Portraits: `art/portraits/<name>/<expression>.png` (as already used for Gaston).
- Import in Godot with **mipmaps on** (`mipmaps/generate = true`).
