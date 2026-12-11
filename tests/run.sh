#!/usr/bin/env bash
# Run the headless flag tests: ./tests/run.sh
# Set GODOT=/path/to/godot to override the binary.
set -u
cd "$(dirname "$0")/.."

GODOT="${GODOT:-}"
if [ -z "$GODOT" ]; then
  if command -v godot >/dev/null 2>&1; then
    GODOT="godot"
  else
    GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
  fi
fi

# Make sure the class cache and imports exist (harmless if already done).
{ "$GODOT" --headless --editor --quit --path . >/dev/null 2>&1; } 2>/dev/null

out="$("$GODOT" --headless --path . -s tests/run_tests.gd 2>&1)"
# Hide engine noise from the known shutdown crash and leak warnings.
printf '%s\n' "$out" | grep -vE '^\[[0-9]+\]|^=+$|handle_crash|Dumping the backtrace|Engine version|Load address|BACKTRACE|^$' || true

if printf '%s' "$out" | grep -q "ALL TESTS PASSED"; then
  exit 0
fi
echo "Tests did not report success."
exit 1
