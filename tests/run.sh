#!/usr/bin/env bash
# Runs the headless test suite. Imports the project first so class_name globals are registered.
set -u
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
timeout 120 "$GODOT" --headless --path . --import >/dev/null 2>&1 < /dev/null
timeout 120 "$GODOT" --headless --path . -s tests/run_tests.gd < /dev/null 2>&1
