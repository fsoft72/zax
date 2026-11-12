class_name Layers
extends RefCounted
## Physics layer bits and render layers shared by all entities.

const SHIP := 1
const PLAYER_SHOT := 2
const SOLID := 4
const ENEMY := 8
const ENEMY_SHOT := 16
const PICKUP := 32

## Render layer used by the ship so its blob shadow decal skips it.
const RENDER_SHIP := 2
const RENDER_WORLD := 1
