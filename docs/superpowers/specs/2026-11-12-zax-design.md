# ZAX - Game Design & Technical Design

Date: 2026-11-12
Source: `specs.md` (gameplay spec, Italian) + design conversation with the owner.

## 1. Intent

An isometric, diagonally auto-scrolling 3D shoot 'em up built in Godot 4.6.
Three feelings must land in the first 30 seconds:

1. **"I need to understand what altitude I'm at"** - altitude reading is the core skill; the game must make it learnable and fair.
2. **"Look how beautiful this game is"** - strong low-poly look, mid-poly hero ship, punchy effects.
3. **"Weird, this diagonal scrolling"** - the diagonal scroll is part of the charm and is intentional, not something to "fix".

### Anti-goals (failure even if it technically works)

- The player cannot tell the ship's altitude.
- Missing shadows of the ship on the environment (floor, walls, turrets, tanks) while inside a fortress.
- A clone of an existing commercial game: mechanics follow `specs.md`, but look, level layouts and boss design are original (decision by Claude, stated to the owner).

The game title is **ZAX** (owner's decision): window title, title screen logo, Linux export name.

### Non-goals

- Web / mobile / Windows builds (Linux PC only for now).
- Continuous music soundtrack (spec: diegetic, functional audio only).
- Online leaderboards, multiplayer, narrative.

## 2. Constraints

- Engine: Godot **4.6** (`/home/fabio/.local/bin/godot`), GDScript, Forward+ renderer.
- Use the project's `godot` MCP server for creating/running/debugging the project where useful.
- All assets created by us: 3D meshes generated procedurally (low-poly; ship mid-poly), sounds synthesized procedurally. No third-party asset packs.
- Input: keyboard **and** gamepad.
- Code, comments, identifiers in English. Constants in UPPER_CASE. No long dash character anywhere.
- `CHANGES.md` updated as work progresses; incremental commits (no push).

## 3. Coordinate System & Camera

Godot world axes:

| Spec axis | Godot axis | Meaning |
| --- | --- | --- |
| X (lateral) | X | left/right across the corridor |
| Z (altitude) | Y | altitude, player-controlled |
| Y (depth / scroll) | -Z | forward flight direction, not controllable |

- The ship flies forward along -Z at constant speed; the camera follows only along the scroll axis (rigidly, no lag), so the world appears to scroll toward the **bottom-left** of the screen and the ship heads to the upper-right.
- `Camera3D` with **orthographic projection**, fixed isometric-like angle (roughly pitch -35 deg, yaw ~ -40 deg so the scroll direction reads as a diagonal). Exact angle and ortho size tuned during implementation for readability.
- Playfield bounds: X in [-CORRIDOR_HALF_WIDTH, +CORRIDOR_HALF_WIDTH], altitude Y in [ALT_MIN, ALT_MAX]. ALT_MIN is just above the floor (low enough to hit ground targets), ALT_MAX is above the tallest wall. Values are constants tuned in play.

## 4. Altitude Readability (top priority)

Redundant cues, all required:

1. **Real ship shadow on the environment** - a `DirectionalLight3D` aimed straight down (shadow caster) so the ship's shadow falls exactly under it on floor, walls, turrets, tanks. Flying over a wall, the shadow climbs onto the wall. A second, angled, non-shadow light provides form shading.
2. **Blob shadow** - a `Decal` projected straight down from the ship (or raycast-placed quad), always crisp, reinforcing the realtime shadow.
3. **Altitude line** - thin dashed vertical line from ship to the surface below it. Toggleable in Options (default ON).
4. **Shadows of everything else** - walls, turrets, enemy fighters, missiles also cast shadows, so the player reads *their* altitude too.
5. **HUD altimeter** (left side) - vertical gauge with `H`/`L` labels and a cursor at the ship's altitude. Coloured tick marks show the altitude band(s) of the gap in the **next** wall ahead.
6. **Low-altitude tint** - ship materials shift toward red/orange when at or near ALT_MIN.
7. **Occlusion** - true 3D depth buffer: the ship correctly passes behind/in front of walls and towers.
8. **Altitude-match alarm** - an audible rising beep/trill when an enemy fighter (or the boss missile) is at the ship's altitude within a tolerance and ahead of the ship.

In open space (phase 2) there is no floor, so no shadow (cues 1-3 off by design); cues 5, 6, 8 remain. Player shots act as tracers.

## 5. Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move left/right | A/D or Left/Right | Left stick X / D-pad |
| Altitude | W/S or Up/Down | Left stick Y / D-pad |
| Fire (twin laser) | Space or J | A (south button) / RT |
| Pause | Esc / P | Start |

- Altitude axis is **flight-stick style by default** (pull down = climb, push up = descend), with an **"Invert altitude"** option (the "dip-switch").
- Ship movement: fast but not instant (short acceleration), small visual bank/pitch tilt when moving.
- Fire: hold to auto-fire at a fixed rate. Shots travel straight along -Z at the **exact altitude and X** of the ship at fire time (no aiming).

## 6. Game Structure

One **loop** = 4 phases, in order, approx. 60-90s each:

| Phase | Setting | Content |
| --- | --- | --- |
| 1. Fortress A | Asteroid base, grid floor, side walls | Walls with gaps (high/low/side), intermittent laser barriers, gun emplacements, missile silos, fuel tanks, radar dishes. Opening section is gentle and teaches: an easy gap, low fuel tanks to shoot. |
| 2. Open space | Starfield, no floor | Fighter squadrons at various altitudes, firing forward. Count reduced by radars destroyed in phase 1. |
| 3. Fortress B | Narrower, denser base | Like phase 1 with closer walls, vertical tracer launchers (shots from below going up), less room. |
| 4. Boss arena | Fortress final yard | Boss fight (section 8). |

After the boss: short bonus tally, then loop restarts at phase 1 with higher difficulty (section 10).

Transitions: fortress exit/entry are physical (a big gate wall / the floor ends into space / a new fortress edge appears), no loading screens.

### Level authoring

- Levels are **data-driven**: each phase is a list of *segments* (GDScript resources or dictionaries) placed at a distance along the scroll axis, e.g. `{type: "wall", z: 120, gap: {x_min, x_max, alt_min, alt_max}}`, `{type: "fuel_tank", z: 140, x: -3}`.
- Layouts are hand-authored by us (original), not procedurally random, so every run of the same loop is learnable.
- Entities are spawned shortly before entering camera view and freed after leaving it behind.

## 7. Entities

| Entity | Behaviour | Score | Notes |
| --- | --- | --- | --- |
| Fuel tank | Static ground cylinder; destroyed by a shot at low altitude | 300 | +FUEL_PER_TANK fuel |
| Wall with gap | Indestructible; spans the corridor; gap at specific X/altitude ranges | - | Hit = instant death |
| Laser barrier | Energy wall between two pylons, on/off on a fixed cycle; telegraphs before switching on | - | Hit while on = death |
| Gun emplacement | Ground turret, fires shots along the corridor (+Z, toward the player) at its own low height | 200 | Destructible |
| Missile silo | When player is near, launches a missile straight up | 150 | Missile destructible (50) |
| Radar dish | Static, spinning dish | 1000 | Each destroyed radar removes fighters from next space phase |
| Enemy fighter | Flies at set altitudes in patterns, fires forward bursts | 100 | Triggers altitude-match alarm |
| Vertical tracer launcher (phase 3) | Fires fast tracers upward from floor in a column | 150 | |
| Boss | See section 8 | 1000+ | |

Collisions: ship touching floor, wall, barrier (on), turret body, enemy, any enemy projectile = lose a life.

## 8. Boss (original design)

A large original walking war machine standing in the arena (our own silhouette, not modelled after any existing game's robot). It has a **shoulder/arm missile launcher pod** = weak point.

- Moves laterally along X to align with the ship, telegraphs, then launches a **large homing missile** (slow-turning, at the altitude the ship had at launch, tracks X/altitude mildly).
- Win: hit the launcher pod **6 times** before the missile launches, **or** shoot down the missile in flight (it takes several hits) and then keep hitting the pod. Destroying the pod blows up the whole machine.
- Reward: 1000 + loop bonus points, fuel refill.
- If the player passes the arena without killing it, the boss leaves; no kill bonus, loop continues (keeps the arcade feel and avoids soft-locks).

**Fight timeline (builder's call, Claude):**

- Entering the arena, scroll speed eases down to a slow crawl; the boss walks backwards to stay at a fixed distance ahead of the ship, so the fight happens in a stable framing.
- Boss cycle: `ALIGN` (slides on X toward the ship) -> `TELEGRAPH` (pod glows, ~1.5s) -> `LAUNCH` (missile) -> `RELOAD` (~2s) -> repeat.
- A missile not shot down chases the ship until it hits it or expires after a few seconds (then explodes harmlessly).
- Pod hits **carry over** between cycles (no reset).
- Arena time limit (~45s scaled by loop): when it expires the boss retreats out of view, scroll speeds up again, and the loop continues without the kill bonus.

## 9. Resources, Lives, Scoring

- **FUEL**: 0-100, drains continuously in fortresses and space. Tank gives a chunk. Low-fuel warning sound below threshold. Fuel 0 = lose a life.
- **Lives**: start with 3, extra life at fixed score thresholds. Lives shown as mini-ships in HUD.
- On death: explosion, short pause, respawn at a recent checkpoint (start of current segment group) with full fuel.
- **High score** saved locally (`user://`), top 10 with 3-letter initials.

## 10. Difficulty Loop

Each completed loop multiplies:

- scroll speed (e.g. x1.12 per loop, capped),
- enemy fire rate (e.g. x1.2, capped),
- reduces wall-gap tolerance on altitude (gap bands shrink, with a floor value that remains passable).

All scaling factors are constants in one place (`difficulty.gd`).

## 11. UI / Screens

- **Title screen**: game title, animated ship flying over a fortress, "Press Start", high scores.
- **Options**: invert altitude, altitude line on/off, master/SFX volume, fullscreen.
- **HUD**: score + high score top; lives (mini-ships); FUEL bar bottom; altimeter left; phase label briefly on phase change.
- **Pause**, **Game Over** (enter initials if high score).

## 12. Audio

All synthesized procedurally at runtime (`AudioStreamWAV` buffers built in code, or `AudioStreamGenerator` for continuous tones):

- Engine hum, continuous, pitch varies slightly with altitude/speed.
- Twin laser shot, explosions (small/large), hit ping.
- Low-fuel warning beep.
- Altitude-match trill (rising when alignment improves).
- Boss missile launch, boss destroyed fanfare-like sting, extra life jingle.

## 13. Visual Style

- Low-poly, flat-shaded (faceted normals), strong limited palette: cool metal greys/blues for fortress, warm accents (orange/yellow) for hazards and fuel, cyan/magenta energy for lasers and shots.
- Hero ship: **mid-poly** (roughly 1,500-4,000 triangles), distinct silhouette, glowing engine, readable from the isometric angle.
- Post: `WorldEnvironment` with glow (bloom on emissive lasers/engines), filmic tonemap, light fog-free; starfield backdrop.
- Juice: particle explosions, debris, screen shake on big hits, hit flash.

## 14. Technical Architecture

- **Project layout**
  - `scenes/` - `main.tscn` (title), `game.tscn`, `hud.tscn`, entity scenes.
  - `scripts/` - gameplay scripts (one responsibility each).
  - `scripts/levels/` - phase layout data.
  - `scripts/meshes/` - procedural mesh builders (one per asset).
  - `tests/` - headless tests.
- **Mesh generation**: GDScript builders using `SurfaceTool`/`ArrayMesh`; a headless tool script (`godot --headless -s tools/build_assets.gd`) bakes them to `assets/meshes/*.res` so scenes reference static resources and load fast. Re-runnable.
- **Autoloads**: `GameState` (score, lives, loop, options), `Sfx` (procedural sound bank). Kept small; gameplay nodes receive dependencies explicitly where practical.
- **Collisions**: `Area3D` + simple shapes (boxes/capsules) for all hazards/shots; the ship is an `Area3D`. No physics simulation needed.
- **Input**: actions defined in `project.godot` InputMap (keyboard + joypad events).
- **Tests**: lightweight headless test runner script (`godot --headless -s tests/run_tests.gd`) for pure logic: fuel drain/refill, difficulty scaling, wall-gap pass/fail check, altitude-alignment detection, score/extra life, high-score table. Visual/feel verified by running the game (MCP `run_project` + debug output, screenshots).

## 15. Left to the builder

- Exact numeric tuning (speeds, sizes, timings, fuel rates, camera angle, ortho size).
- Exact level layouts within the rules above.
- Exact mesh shapes and palette values within the style rules.
- Order of implementation (to be defined in the implementation plan).
