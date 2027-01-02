# Changes

## 2026-11-12

- Added project-scoped `godot` MCP server (`@coding-solo/godot-mcp`) in `.mcp.json`, using `GODOT_PATH=/home/fabio/.local/bin/godot`.
- Added game design document `docs/superpowers/specs/2026-11-12-zax-design.md` derived from `specs.md`.
- Godot 4.6 project scaffold (`project.godot`, icon), `Controls` autoload (keyboard + gamepad actions).
- Core rules: `Fuel`, `ScoreKeeper`, `Difficulty`; headless test runner (`tests/run.sh`).
- Rules: `AltitudeMath`, `WallLayout`, `HighScores`, `ShipMotion` with tests.
- Procedural meshes: `MeshKit`, `Palette`, mid-poly `ShipMesh` (~2000 tris), low-poly enemy/fortress/boss builders, `MeshCatalog`; baker `tools/build_assets.gd` and preview `tools/preview_meshes.gd`.
- Procedural audio: `SfxSynth` (all effects synthesized) and `Sfx` autoload (pool, engine hum, altitude alarm).
- Game world sandbox: `GameState` autoload, isometric `CameraRig`, straight-down sun shadows, `FloorStrip` deck with grid shader, `Starfield`, `PlayerShip` (blob shadow decal, dashed altitude line, low-altitude tint), `PlayerShot`, `DebugCapture` (F12 / automated screenshots).
- Entities: walls with gaps, laser barriers, fuel tanks, turrets, missile silos, radars, fighters, tracer launchers, asteroids, enemy shots, explosion effects.
- Level: `LevelData` (Fortress A, Deep Space, Fortress B, WARDEN arena), `LevelRunner` (streaming, checkpoints, next wall gap), full `GameWorld` rules (fuel, deaths/respawn, score, altitude alarm, loops).
- Boss "WARDEN" walker with missile pod weak point (6 hits) and homing missile.
- HUD: score, high score, lives, FUEL bar, altimeter with next-gap band and alarm flash, phase banners, boss pod pips. Passed walls fade so they never hide the ship.
- Screens: title (3D backdrop, logo, menu, high scores), options (invert altitude, altitude line, volume, fullscreen), pause, game over with initials entry; `main.gd` flow.
- Polish: denser tinted starfield; Linux export preset (`build/zax.x86_64`); README.
- Review fixes: radars counted once per loop (`LoopProgress`), defeated boss never respawns and its missiles are destroyed, single life loss per death (`CrashGate`), boss approaches smoothly, boss idles after game over, initials entry ignores input for 0.8s.
- Laser barriers now always have a visible gap (outlined like walls, shown on the altimeter) on top of their on/off timing; fixed barriers starting 'off' being invisible but solid; dimmer beams.
- Cheat: Q grants an extra life while flying.
- Cheat: I grants 5 seconds of invulnerability (ship blinks) while flying.
- Capsules (life/fuel/invulnerability/power) placed in every phase; weapon ladder TWIN, RAPID, TRIPLE, QUAD, FAN (reset on death, shown in HUD); new Raider attack planes flying straight at the ship in waves in every phase, firing only straight ahead.

## 2026-12-26

- Graphics overhaul: 36 new models made in Blender (`art/zax_models.blend`, exported to `assets/models/*.glb`) replace the procedural meshes in game. Vertex data carries color, baked AO, metallic/roughness and emission, read by one shared shader.
- Deck and walls use tiles baked from high-poly Blender geometry (`assets/textures`), with a different deck mood per phase (Fortress A, Fortress B, WARDEN).
- New shaders in `shaders/`: nebula/planet backdrop, energy bolts, engine plumes, fireballs, shockwaves, laser field, vignette.
- Effects rewritten: layered explosions (flash, sparks, debris, shockwave, fire to smoke, scorch mark), muzzle flashes, missile smoke trails, launch blasts, capsule pickup.
- Lighting: ACES tonemapping, ambient occlusion, glow; the sun stays vertical so shadows still show altitude.
- HUD restyled (panels, segmented fuel gauge, ship icons for lives); title screen with 3D logo.
- WARDEN missile now flies nose first.
- After an external critique: fuel gauge moved to the bottom right (it covered the ship), ground ring under the ship colored by height, calmer deck, violet barriers and yellow `P` capsules (hot pink now only means hostile shots), larger enemy bolts, passed walls vanish completely, framed WARDEN gauge, landmark models for Fortress B (refinery) and WARDEN (reactor).
- Performance: no screen-space AO and 4096 shadow map (occlusion is baked in the models), flank scenery casts no shadows.
- New GRAPHICS option (FULL / FAST): FAST drops glow and vignette and uses FXAA instead of MSAA, for integrated GPUs.
- Removed the unused baked meshes (`assets/meshes`) and the old floor/wall shaders; `tools/build_assets.gd` can still rebake the meshes.
- Tests for the Blender models (`tests/test_models.gd`); effect preview tool `tools/preview_effects.gd`.

## 2027-01-02

- Release builds for Linux, Windows and Web: new export presets, version 1.0.0, `tools/build_release.sh` (tests, export, zip).
- Fixed the Compatibility renderer (used by Web): instance uniforms overflowed their buffer, leaving black models and wrong deck tints. Shaders now use `PER_INSTANCE` and `Fx.set_param`, which gives each instance its own material there.
- Deep Space nebula lifted on the Compatibility renderer.
- Web build: no QUIT menu entry, saved fullscreen is ignored at startup.
- HUD font (DejaVu Sans Mono Bold) bundled in `assets/fonts`: without system fonts the Web high score table overflowed its panel.
