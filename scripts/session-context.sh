#!/usr/bin/env sh
# SessionStart: print the session's Ruflo context. Claude Code adds this output to Claude's context.
# Read-only, fast (no network, no MCP), always exits 0.
D="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/.." && pwd)}"
S="$D/.claude/settings.json"
P="$HOME/.claude/plugins/installed_plugins.json"
command -v jq >/dev/null 2>&1 || { echo "[ruflo-context] jq missing: read CLAUDE.md"; exit 0; }

echo "=== RUFLO SESSION CONTEXT (auto, every session start) ==="
echo "Follow $D/CLAUDE.md. Run work the Ruflo way (CLAUDE.md: 'How to run work the Ruflo way'); use the 'ruflo' skill (.claude/skills/ruflo/SKILL.md)."
echo
echo "## Environment"
echo "- Claude Code cloud session: a fresh machine each time; only git-pushed work survives."
echo "- Project: $D  branch: $(git -C "$D" branch --show-current 2>/dev/null)  remote: $(git -C "$D" remote get-url origin 2>/dev/null | sed 's#.*github.com[:/]##; s#\.git$##; s#^https\?://[^/]*/##')"
echo "- ruflo: $(ruflo --version 2>/dev/null || echo 'NOT on PATH (setup script failed?)')  node: $(node --version 2>/dev/null)"
echo "- User: replies in Egyptian Arabic, English technical terms, short and simple; a beginner."
echo
echo "## Paths"
echo "- Rules: CLAUDE.md | settings: .claude/settings.json | MCP policy: .harness/mcp-policy.json | ruflo config: .claude-flow/config.yaml"
echo "- Memory: .swarm/memory.db (import/export via scripts/memory-sync.sh -> .claude-flow/memory/ruflo-memory.json)"
echo "- Learned state (tracked): .swarm/model-router-state.json .swarm/ewc-fisher.json .claude-flow/neural/"
echo "- Config gate: sh tests/config-check.sh (must exit 0 before commit)"
echo
echo "## Plugins (enabled in settings vs installed on this machine)"
jq -r '.enabledPlugins // {} | to_entries[] | select(.value) | .key' "$S" 2>/dev/null | while read -r p; do
  if [ -f "$P" ] && jq -e --arg p "$p" --arg d "$D" '.plugins[$p] // [] | map(select(.scope=="user" or ((.projectPath // "") as $x | $x != "" and ($d|startswith($x))))) | length > 0' "$P" >/dev/null 2>&1; then
    v=$(jq -r --arg p "$p" '.plugins[$p][0].version // ""' "$P"); n=${p%@*}
    c=$(ls "$HOME/.claude/plugins/cache/ruflo/$n/$v/commands" 2>/dev/null | sed 's/\.md$//' | sed "s#^#/$n:#" | tr '\n' ' ')
    a=$(ls "$HOME/.claude/plugins/cache/ruflo/$n/$v/agents" 2>/dev/null | sed 's/\.md$//' | sed "s#^#$n:#" | tr '\n' ' ')
    echo "- OK  $p $v  commands: ${c:-none}  agents: ${a:-none}"
  else
    echo "- MISSING $p (enabled but not installed: claude plugin install $p --scope project)"
  fi
done
echo
echo "## Tools"
echo "- Ruflo MCP: mcp__plugin_ruflo-core_ruflo__<tool>; advertised categories: ${CLAUDE_FLOW_MCP_TOOLS:-$(jq -r '.env.CLAUDE_FLOW_MCP_TOOLS // "all"' "$S")}"
echo "- Policy: shell + network MCP tools denied, file-write allowed."
echo "- Project skills: $(ls "$D/.claude/skills" 2>/dev/null | tr '\n' ' ')"
echo "- Project agents: $(grep -rhE '^name:' "$D/.claude/agents" 2>/dev/null | sed 's/name: *//; s/"//g' | sort -u | tr '\n' ' ')"
echo
echo "## Console"
echo "- /ruflo opens the Ruflo console (pane auto-opens on wide screens: pluginConfigs ruflo-console panel=auto, cli=ruflo)."
echo "- Claude reads it with console_state and acts with console_run, within the user's control level."
echo "=== END RUFLO SESSION CONTEXT ==="
exit 0
