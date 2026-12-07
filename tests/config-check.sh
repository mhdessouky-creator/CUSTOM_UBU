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
check "env CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1" "$(jq -r ".env.CLAUDE_CODE_ENABLE_FUNCTION_HOOKS" "$S")" 1
check "console uses global ruflo" "$(jq -r ".pluginConfigs[\"ruflo-console@ruflo\"].options.cli" "$S")" ruflo
check "session-context hook wired" "$(jq "[.hooks.SessionStart[].hooks[].command|select(test(\"session-context.sh\"))]|length" "$S")" 1
check "session-context runs" "$(sh scripts/session-context.sh 2>/dev/null | grep -c "END RUFLO SESSION CONTEXT")" 1
check "no wildcard MCP allow" "$(jq '[.permissions.allow[]|select(test("^mcp__.*\\*$"))]|length' "$S")" 0
check "no stale claude-flow refs" "$(grep -rlE 'npx (-y )?claude-flow|mcp__claude-flow__' .claude/agents .claude/commands .claude/skills "$S" CLAUDE.md 2>/dev/null | wc -l | tr -d ' ')" 0
# Every ruflo-core MCP tool name and every `ruflo <cmd>` must exist in the installed ruflo.
D=".claude/agents .claude/commands .claude/skills CLAUDE.md $S"
T=$(mktemp) C=$(mktemp); trap 'rm -f "$T" "$C"' EXIT
ruflo mcp tools --format json 2>/dev/null | jq -r '.[].name' | sort -u > "$T"
ruflo --help 2>/dev/null | awk '/^  [a-z][a-z-]+  /{print $1}' | sort -u > "$C"
check "ruflo mcp tools list readable" "$([ -s "$T" ] && echo yes)" yes
check "ruflo --help command list readable" "$([ -s "$C" ] && echo yes)" yes
check "mcp__plugin_ruflo-core_ruflo__ tools exist" "$(grep -rhoE 'mcp__plugin_ruflo-core_ruflo__[A-Za-z0-9_-]+[*]?' $D \
  | grep -v '[*]$' | sed 's/^mcp__plugin_ruflo-core_ruflo__//' | sort -u | comm -23 - "$T" | tr '\n' ' ')" ""
check "ruflo CLI commands exist" "$(grep -rhoE '(^[[:space:]]*([$] )?|[`"]|npx (-y )?)ruflo(@[0-9a-z.]+)? [a-z][a-z-]*' $D \
  | sed -E 's/.*ruflo(@[0-9a-z.]+)? //' | sort -u | comm -23 - "$C" | tr '\n' ' ')" ""
exit $fail
