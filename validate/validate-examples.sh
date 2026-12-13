#!/bin/sh
#
# Validate every example file. Used by CI, and can be run locally.
#
# The type of each file comes from its directory (example/race/laan.json)
# or from its name (example/culture-coastal.json, example/cat-creature.json).
#
# Set LUA to choose the interpreter (default: lua).
# Exits 1 if any file has warnings, or its type can't be worked out.

cd "$(dirname "$0")/.." || exit 1
LUA=${LUA:-lua}
TYPES="creature culture profession race spelllist"

failed=0
count=0
for file in $(find example -name '*.json' | sort); do
  kind=""
  dir=$(basename "$(dirname "$file")")
  stem=$(basename "$file" .json)
  for t in $TYPES; do
    case "$dir" in "$t") kind=$t ;; esac
    case "$stem" in "$t"-*|*-"$t") kind=${kind:-$t} ;; esac
  done
  count=$((count + 1))
  if [ -z "$kind" ]; then
    echo "$file: can't tell what type it is (put it in example/<type>/)"
    failed=1
    continue
  fi
  "$LUA" validate/rmu-validate.lua "$kind" "$file" || failed=1
done

if [ "$count" -eq 0 ]; then
  echo "No example files found"
  exit 1
fi
exit $failed
