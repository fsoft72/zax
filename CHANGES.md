# Changes

## 2026-11-12

- Added project-scoped `godot` MCP server (`@coding-solo/godot-mcp`) in `.mcp.json`, using `GODOT_PATH=/home/fabio/.local/bin/godot`.
- Added game design document `docs/superpowers/specs/2026-11-12-zax-design.md` derived from `specs.md`.
- Godot 4.6 project scaffold (`project.godot`, icon), `Controls` autoload (keyboard + gamepad actions).
- Core rules: `Fuel`, `ScoreKeeper`, `Difficulty`; headless test runner (`tests/run.sh`).
- Rules: `AltitudeMath`, `WallLayout`, `HighScores`, `ShipMotion` with tests.
