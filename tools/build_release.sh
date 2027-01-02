#!/usr/bin/env bash
# Runs the tests, then exports and zips the Linux, Windows and Web release builds into build/.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
VERSION="$(sed -n 's/^config\/version="\(.*\)"$/\1/p' project.godot)"
[ -n "$VERSION" ] || { echo "config/version missing in project.godot" >&2; exit 1; }

# Exports one preset and zips its folder.
# Usage: _build <preset> <folder> <main file>
_build() {
	local preset="$1" dir="build/$2" main="$3" log="build/export-$2.log"
	local archive="build/zax-$VERSION-$2.zip"
	rm -rf "$dir" "$archive"
	mkdir -p "$dir"
	"$GODOT" --headless --path . --export-release "$preset" "$dir/$main" > "$log" 2>&1 < /dev/null \
		|| { cat "$log" >&2; echo "Export failed: $preset" >&2; exit 1; }
	# Godot can report errors and still exit with 0.
	if grep -q "^ERROR" "$log" || [ ! -s "$dir/$main" ]; then
		cat "$log" >&2
		echo "Export failed: $preset" >&2
		exit 1
	fi
	(cd "$dir" && zip -qr "../../$archive" .)
	echo "Built $archive"
}

tests/run.sh > /dev/null || { echo "Tests failed: run tests/run.sh" >&2; exit 1; }
mkdir -p build
# Keeps Godot from importing the exported files back into the project.
touch build/.gdignore
_build Linux linux zax.x86_64
_build Windows windows zax.exe
_build Web web index.html
