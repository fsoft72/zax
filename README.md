# ZAX

Isometric, diagonally auto-scrolling 3D shoot 'em up built with Godot 4.6.
Fly through an asteroid fortress, read your altitude from shadows and the altimeter,
keep your fuel up by shooting tanks, survive deep space and bring down the WARDEN.

## Controls

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move left/right | A/D, Left/Right | Left stick, D-pad |
| Altitude (pull back = climb) | W/S, Up/Down | Left stick, D-pad |
| Fire | Space, J | A, X, RT |
| Pause | Esc, P | Start |
| Extra life (cheat) | Q | - |
| 5 s invulnerability (cheat) | I | - |

Altitude control can be inverted in Options. On integrated GPUs set GRAPHICS to FAST there.

## Run

```bash
godot --path .                      # play from source
tools/build_release.sh              # tests + Linux, Windows and Web release builds
./build/linux/zax.x86_64            # play the Linux build
```

## Release

`tools/build_release.sh` needs the Godot 4.6 export templates and writes, under `build/`:

| Target | Folder | Archive |
| --- | --- | --- |
| Linux x86_64 | `build/linux/` | `zax-<version>-linux.zip` |
| Windows x86_64 | `build/windows/` | `zax-<version>-windows.zip` |
| Web | `build/web/` | `zax-<version>-web.zip` |

The version comes from `config/version` in `project.godot`. For the web build upload the
content of the zip to any static host (itch.io works as is); no special headers are needed.
Test it locally with `python3 -m http.server -d build/web`. The Web build runs on the
Compatibility renderer, so it looks slightly different from the desktop ones.

## Development

- Tests: `tests/run.sh` (headless, exit code 0 on success).
- Models: edit `art/zax_models.blend` and export each object to `assets/models/<name>.glb` (glTF binary, no materials).
  Vertex data convention: color = albedo, color alpha = AO, UV = metallic/roughness, UV2 = emission/blink (see `shaders/model.gdshader`).
- Effect preview: `godot --path . -s tools/preview_effects.gd -- /tmp/effect [small|big|pickup|launch]`.
- Mesh preview: `godot --path . -s tools/preview_meshes.gd -- /tmp/preview.png [mesh_name]`.
- Developer args (after `--`): `play`, `fast` (fast graphics), `autopilot`, `distance=<n>`, `lives=<n>`, `fuel=<n>`, `gun=<0-4>`,
  `capture=<prefix> times=<t1,t2>` (automated screenshots). F12 saves a screenshot.

Design: `docs/superpowers/specs/2026-11-12-zax-design.md`. Plan: `docs/superpowers/plans/2026-11-12-zax.md`.

## Capsules and power-ups

Rotating capsules float at fixed spots in every phase; fly into them to collect (shots pass through):
`1UP` extra life (rare), `F` +25 fuel (common), `I` 5 s invulnerability, `P` weapon upgrade.
Weapon ladder: TWIN -> RAPID (double fire rate) -> TRIPLE -> QUAD -> FAN; lost on death, extra `P` at FAN = 500 points.
