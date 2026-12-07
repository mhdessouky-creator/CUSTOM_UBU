#!/usr/bin/env sh
# SessionStart guide: checks the Ruflo install and tells Claude what to run.
# Its stdout is added to Claude's context at the start of every session.
D="${CLAUDE_PROJECT_DIR:-.}"
PIN="3.84.1"

echo "## Workshop session guide (ruflo@$PIN)"

missing=""
for f in .claude/settings.json .claude/helpers/hook-handler.cjs .mcp.json CLAUDE.md; do
  [ -f "$D/$f" ] || missing="$missing $f"
done
if [ -n "$missing" ]; then
  echo "- BROKEN INSTALL, missing:$missing"
  echo "  Fix: npx -y ruflo@$PIN init upgrade   (then commit the restored files)"
else
  echo "- Ruflo files: OK"
fi

if command -v node >/dev/null 2>&1; then
  echo "- node $(node -v)"
else
  echo "- node: NOT FOUND (hooks and MCP need Node 20+)"
fi

cat <<EOF
- If no mcp__claude-flow__* tools are available, run: npx -y ruflo@$PIN doctor
- Before a multi-file task: npx -y ruflo@$PIN hooks route --task "<task>"
- Code goes in src/, tests in tests/, docs in docs/, config in config/, scripts in scripts/
- Daemon is off by default (it spends tokens). Start only on request: npx -y ruflo@$PIN daemon start
EOF
