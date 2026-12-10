#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

for cmd in flex bison cc; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: Required command '$cmd' is not installed." >&2
    exit 1
  fi
done

for src in task.l task.y; do
  if [[ ! -f "$src" ]]; then
    echo "Error: Source file '$src' not found in $SCRIPT_DIR." >&2
    exit 1
  fi
done

echo -e "Start building...\n"

flex task.l
bison -d task.y
cc -Wall -Wextra -o task task.tab.c -lfl

echo -e "\n"
echo "Successfully built: $SCRIPT_DIR/task"
echo "Run \`./task\`"
