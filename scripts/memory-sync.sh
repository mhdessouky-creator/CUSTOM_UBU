#!/usr/bin/env sh
# Keeps Ruflo memory across cloud sessions through a committed JSON file.
#   import: SessionStart hook, loads the file into .swarm/ (merge, skips duplicates)
#   export: Stop hook, writes the file; it only changes when memory content changes
# Exits 0 on any failure so a hook never blocks the session.
D="${CLAUDE_PROJECT_DIR:-.}"
FILE="$D/.claude-flow/memory/ruflo-memory.json"
command -v ruflo >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0
cd "$D" || exit 0

case "$1" in
  import)
    [ -s "$FILE" ] || exit 0
    ruflo memory import -i "$FILE" >/dev/null 2>&1 || true
    ;;
  export)
    tmp="$FILE.tmp.$$"
    mkdir -p "$(dirname "$FILE")"
    if ruflo memory export -o "$tmp" >/dev/null 2>&1 && [ -s "$tmp" ]; then
      # Drop fields that change without a content change.
      jq -S 'del(.exportedAt) | .entries |= (map(del(.accessCount)) | sort_by(.namespace, .key))' "$tmp" > "$tmp.n" 2>/dev/null \
        && [ "$(jq '.count' "$tmp.n")" -gt 0 ] \
        && { cmp -s "$tmp.n" "$FILE" || mv "$tmp.n" "$FILE"; }
    fi
    rm -f "$tmp" "$tmp.n"
    ;;
esac
exit 0
