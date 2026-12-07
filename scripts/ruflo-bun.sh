#!/usr/bin/env bash
# Run ruflo@latest through bunx with no cache: every call starts from an
# empty Bun install cache, so each session gets a fresh download of ruflo.
#
# Usage: scripts/ruflo-bun.sh <ruflo args...>
#   scripts/ruflo-bun.sh mcp start      # MCP server (.mcp.json)
#   scripts/ruflo-bun.sh daemon start   # background workers (SessionStart hook)
#
# Notes:
# - `bunx --no-cache` is silently ignored by bunx, so the cache is reset by
#   pointing BUN_INSTALL_CACHE_DIR at an emptied directory instead.
# - Each first argument (mcp, daemon, ...) gets its own cache dir so the MCP
#   server and the hook can download in parallel without clashing.
# - The dir is emptied BEFORE the run, never after: long-lived processes
#   (MCP server, daemon) keep running from it.
# - ruflo runs on the Node runtime; `bunx --bun` (Bun runtime) hangs.
set -euo pipefail

export PATH="$HOME/.bun/bin:$PATH"
if ! command -v bunx >/dev/null 2>&1; then
  echo "ruflo-bun: bun is not installed (expected ~/.bun/bin/bunx)" >&2
  exit 127
fi

mode="${1:-default}"
mode="${mode//[^a-zA-Z0-9_-]/_}"
cache_dir="${TMPDIR:-/tmp}/ruflo-bun-cache/${mode}"
rm -rf "$cache_dir"
mkdir -p "$cache_dir"
export BUN_INSTALL_CACHE_DIR="$cache_dir"

exec bunx ruflo@latest "$@"
