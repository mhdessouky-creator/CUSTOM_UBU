#!/usr/bin/env sh
# Config gate for the Ruflo + Claude Code setup. Exit 0 only if every check passes.
cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/..}" || exit 1
S=.claude/settings.json
fail=0
check() { if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1 (got: $2, want: $3)"; fail=1; fi; }

jq empty "$S" 2>/dev/null; check "settings.json is valid JSON" "$?" 0
check "no hook timeout over 60 s" "$(jq '[..|.timeout?|numbers|select(.>60)]|length' "$S")" 0
check "no onFailure field" "$(jq '[..|.onFailure?|select(.)]|length' "$S")" 0
check "claudeFlow.version" "$(jq -r '.claudeFlow.version' "$S")" 3.84.1
check "SessionStart matcher" "$(jq -r '[.hooks.SessionStart[].matcher]|unique|join(",")' "$S")" "startup|resume"
check "env CLAUDE_FLOW_MCP_TOOLS set" "$(jq -r '.env.CLAUDE_FLOW_MCP_TOOLS|type' "$S")" string
check "env CLAUDE_FLOW_MAX_UNCERTAINTY set" "$(jq -r '.env.CLAUDE_FLOW_MAX_UNCERTAINTY|type' "$S")" string
check "no wildcard MCP allow" "$(jq '[.permissions.allow[]|select(test("^mcp__.*\\*$"))]|length' "$S")" 0
check "no stale claude-flow refs" "$(grep -rlE 'npx (-y )?claude-flow|mcp__claude-flow__' .claude/agents .claude/commands .claude/skills "$S" CLAUDE.md 2>/dev/null | wc -l | tr -d ' ')" 0
exit $fail
