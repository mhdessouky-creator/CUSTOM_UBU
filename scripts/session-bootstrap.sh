#!/usr/bin/env bash
# =============================================================================
#  SOKKARY Engine — Claude Code session bootstrap (draft v0.1)
# =============================================================================
#
#  Prepares a fresh machine (cloud container or desktop) for Claude Code with
#  ruflo, before Claude starts. Safe to run on every session: each step checks
#  first and only acts when something is missing.
#
#  Phases
#    0. Preflight   tools, versions, project folder
#    1. Runtime     ruflo CLI installed once, globally, with Bun (no cache)
#    2. MCP         ruflo MCP server registered with Claude Code
#    3. Plugins     ruflo marketplace added, ruflo plugins installed
#    4. Context     project CLAUDE.md and skills present, daemon started
#    5. Verify      summary of what is ready
#
#  Usage
#    bash scripts/session-bootstrap.sh [--dry-run] [--only <phases>]
#                                      [--skip <phases>] [--project <dir>]
#    phases are names or numbers, comma-separated: runtime,mcp or 1,2
#
#  Settings (environment variables, all optional)
#    RUFLO_VERSION         ruflo version to install            (latest)
#    RUFLO_MARKETPLACE     GitHub repo of the plugin catalog   (ruvnet/ruflo)
#    RUFLO_PLUGINS         plugins to install, space-separated (see defaults)
#    RUFLO_MCP_NAME        name of the MCP server              (claude-flow)
#    RUFLO_MCP_TOOLS       limit MCP tool categories, e.g. "memory,swarm,hooks"
#    RUFLO_START_DAEMON    start the ruflo daemon: 1 or 0      (1)
#    BOOTSTRAP_LOG         log file   (${TMPDIR:-/tmp}/sokkary-bootstrap.log)
#
#  Exit codes: 0 ready · 1 a required step failed · 2 bad usage
# =============================================================================

set -Eeuo pipefail
shopt -s nullglob

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
readonly SCRIPT_VERSION="0.1.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

RUFLO_VERSION="${RUFLO_VERSION:-latest}"
RUFLO_MARKETPLACE="${RUFLO_MARKETPLACE:-ruvnet/ruflo}"
RUFLO_MARKETPLACE_NAME="ruflo"
RUFLO_PLUGINS="${RUFLO_PLUGINS:-ruflo-console ruflo-mods ruflo-swarm ruflo-protector}"
RUFLO_MCP_NAME="${RUFLO_MCP_NAME:-claude-flow}"
RUFLO_MCP_TOOLS="${RUFLO_MCP_TOOLS:-}"
RUFLO_START_DAEMON="${RUFLO_START_DAEMON:-1}"
BOOTSTRAP_LOG="${BOOTSTRAP_LOG:-${TMPDIR:-/tmp}/sokkary-bootstrap.log}"

readonly MIN_NODE_MAJOR=20
readonly PHASES=(preflight runtime mcp plugins context verify)

DRY_RUN=0
ONLY_PHASES=""
SKIP_PHASES=""
PROJECT_DIR=""

# Results collected for the final summary: "phase|status|message"
declare -a RESULTS=()
FAILED=0

# -----------------------------------------------------------------------------
# Output helpers
# -----------------------------------------------------------------------------
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  readonly C_RESET=$'\033[0m' C_BOLD=$'\033[1m' C_DIM=$'\033[2m'
  readonly C_RED=$'\033[31m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_CYAN=$'\033[36m'
else
  readonly C_RESET="" C_BOLD="" C_DIM="" C_RED="" C_GREEN="" C_YELLOW="" C_CYAN=""
fi

log_raw()  { printf '%s\n' "$*" >>"$BOOTSTRAP_LOG" 2>/dev/null || true; }
say()      { printf '%s\n' "$*"; log_raw "$*"; }
info()     { say "  ${C_DIM}·${C_RESET} $*"; }
ok()       { say "  ${C_GREEN}✓${C_RESET} $*"; }
warn()     { say "  ${C_YELLOW}!${C_RESET} $*"; }
fail()     { say "  ${C_RED}✗${C_RESET} $*"; }

phase_header() {
  local number="$1" title="$2"
  say ""
  say "${C_BOLD}${C_CYAN}[$number] ${title}${C_RESET}"
}

record() {
  local phase="$1" status="$2" message="$3"
  RESULTS+=("${phase}|${status}|${message}")
  [[ "$status" == "fail" ]] && FAILED=1
  return 0
}

# Run a command, or only print it with --dry-run. Output goes to the log.
run() {
  if (( DRY_RUN )); then
    info "${C_DIM}dry-run:${C_RESET} $*"
    return 0
  fi
  log_raw "+ $*"
  "$@" >>"$BOOTSTRAP_LOG" 2>&1
}

# Retry a command with backoff (network steps).
run_retry() {
  local attempts=3 delay=2 i
  for (( i = 1; i <= attempts; i++ )); do
    if run "$@"; then return 0; fi
    (( i < attempts )) && { warn "attempt $i failed, retrying in ${delay}s"; sleep "$delay"; delay=$(( delay * 2 )); }
  done
  return 1
}

has() { command -v "$1" >/dev/null 2>&1; }

on_error() {
  local line="$1"
  fail "unexpected error at line $line (see $BOOTSTRAP_LOG)"
}
trap 'on_error $LINENO' ERR

# -----------------------------------------------------------------------------
# Arguments
# -----------------------------------------------------------------------------
usage() { sed -n '3,/^# ====/p' "${BASH_SOURCE[0]}" | sed '$d; s/^# \{0,1\}//'; }

parse_args() {
  while (( $# )); do
    case "$1" in
      --dry-run)  DRY_RUN=1 ;;
      --only)     ONLY_PHASES="${2:?--only needs a list}"; shift ;;
      --skip)     SKIP_PHASES="${2:?--skip needs a list}"; shift ;;
      --project)  PROJECT_DIR="${2:?--project needs a folder}"; shift ;;
      -h|--help)  usage; exit 0 ;;
      *)          printf 'unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
  done
}

# True when a phase (name or number) should run under --only / --skip.
phase_enabled() {
  local name="$1" number="$2"
  if [[ -n "$ONLY_PHASES" ]] && ! in_list "$name" "$number" "$ONLY_PHASES"; then return 1; fi
  if [[ -n "$SKIP_PHASES" ]] && in_list "$name" "$number" "$SKIP_PHASES"; then return 1; fi
  return 0
}

in_list() {
  local name="$1" number="$2" item
  local -a items
  IFS=',' read -r -a items <<<"$3"
  for item in "${items[@]}"; do
    [[ "$item" == "$name" || "$item" == "$number" ]] && return 0
  done
  return 1
}

# -----------------------------------------------------------------------------
# Phase 0 — Preflight
# -----------------------------------------------------------------------------
# The project folder: --project, then CLAUDE_PROJECT_DIR, then the git repo
# this script lives in, then the first git checkout under the current folder
# (cloud setup scripts start in the folder that holds the checkouts).
resolve_project_dir() {
  local candidate
  for candidate in "$PROJECT_DIR" "${CLAUDE_PROJECT_DIR:-}"; do
    [[ -n "$candidate" && -d "$candidate" ]] && { PROJECT_DIR="$(cd "$candidate" && pwd)"; return 0; }
  done
  if candidate="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)"; then
    PROJECT_DIR="$candidate"; return 0
  fi
  for candidate in ./*/.git; do
    PROJECT_DIR="$(cd "${candidate%/.git}" && pwd)"; return 0
  done
  return 1
}

phase_preflight() {
  phase_header 0 "Preflight"

  local missing=0 tool
  for tool in git node claude; do
    if has "$tool"; then ok "$tool $("$tool" --version 2>/dev/null | head -n1)"
    else fail "$tool not found"; missing=1
    fi
  done

  if has node; then
    local major
    major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
    if (( major < MIN_NODE_MAJOR )); then
      fail "Node.js $MIN_NODE_MAJOR+ required (found $major)"; missing=1
    fi
  fi

  export PATH="$HOME/.bun/bin:$PATH"
  if has bun; then
    ok "bun $(bun --version)"
  else
    warn "bun not found, installing"
    if run_retry bash -c 'curl -fsSL https://bun.sh/install | bash'; then
      export PATH="$HOME/.bun/bin:$PATH"; ok "bun installed"
    else
      fail "bun install failed"; missing=1
    fi
  fi

  if resolve_project_dir; then ok "project: $PROJECT_DIR"
  else warn "no project folder found; project steps will be skipped"
  fi

  if (( missing )); then record preflight fail "required tools missing"; return 1; fi
  record preflight ok "tools ready"
}

# -----------------------------------------------------------------------------
# Phase 1 — Runtime (ruflo CLI)
# -----------------------------------------------------------------------------
# One global install per session, fetched fresh (--no-cache), so the MCP
# server, hooks, plugins and daemon all run the same copy and none of them
# downloads ruflo at start-up (that made the MCP server time out).
phase_runtime() {
  phase_header 1 "Runtime — ruflo@$RUFLO_VERSION"

  local installed=""
  has ruflo && installed="$(ruflo --version 2>/dev/null | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -n1 || true)"

  if [[ -n "$installed" && "$RUFLO_VERSION" != "latest" && "$installed" == "$RUFLO_VERSION" ]]; then
    ok "ruflo $installed already installed"
  elif [[ -n "$installed" && -n "${BOOTSTRAP_SKIP_REINSTALL:-}" ]]; then
    ok "ruflo $installed already installed (reinstall skipped)"
  else
    info "installing ruflo@$RUFLO_VERSION with bun (fresh download)"
    if ! run_retry bun add --global --no-cache "ruflo@$RUFLO_VERSION"; then
      fail "bun add ruflo failed"; record runtime fail "ruflo not installed"; return 1
    fi
    hash -r
  fi

  if (( DRY_RUN )); then record runtime ok "dry-run"; return 0; fi
  if has ruflo; then
    ok "ruflo $(ruflo --version 2>/dev/null | tail -n1)"
    record runtime ok "ruflo on PATH"
  else
    fail "ruflo is not on PATH after install"; record runtime fail "ruflo missing"; return 1
  fi
}

# -----------------------------------------------------------------------------
# Phase 2 — MCP server
# -----------------------------------------------------------------------------
phase_mcp() {
  phase_header 2 "MCP — $RUFLO_MCP_NAME"

  if claude mcp get "$RUFLO_MCP_NAME" >/dev/null 2>&1; then
    ok "$RUFLO_MCP_NAME already registered"
    record mcp ok "already registered"; return 0
  fi

  local -a env_args=(-e "CLAUDE_FLOW_MCP_TRANSPORT=stdio")
  [[ -n "$PROJECT_DIR" ]]     && env_args+=(-e "CLAUDE_FLOW_CWD=$PROJECT_DIR")
  [[ -n "$RUFLO_MCP_TOOLS" ]] && env_args+=(-e "CLAUDE_FLOW_MCP_TOOLS=$RUFLO_MCP_TOOLS")

  # User scope: works in every project on this machine. The name goes first:
  # -e takes several values and would otherwise swallow it.
  if run claude mcp add "$RUFLO_MCP_NAME" --scope user "${env_args[@]}" -- "$(command -v ruflo || echo ruflo)" mcp start; then
    ok "$RUFLO_MCP_NAME registered (user scope)"
    record mcp ok "registered"
  else
    fail "claude mcp add failed"; record mcp fail "not registered"; return 1
  fi
}

# -----------------------------------------------------------------------------
# Phase 3 — Plugins
# -----------------------------------------------------------------------------
marketplace_present() {
  claude plugin marketplace list --json 2>/dev/null | grep -q "\"$RUFLO_MARKETPLACE_NAME\""
}

plugin_installed() {
  claude plugin list --json 2>/dev/null | grep -q "\"$1@$RUFLO_MARKETPLACE_NAME\""
}

phase_plugins() {
  phase_header 3 "Plugins — $RUFLO_MARKETPLACE"

  if marketplace_present; then
    ok "marketplace '$RUFLO_MARKETPLACE_NAME' present"
  elif run_retry claude plugin marketplace add "$RUFLO_MARKETPLACE"; then
    ok "marketplace '$RUFLO_MARKETPLACE_NAME' added"
  else
    fail "could not add marketplace $RUFLO_MARKETPLACE"
    record plugins fail "marketplace missing"; return 1
  fi

  local plugin failed=0
  for plugin in $RUFLO_PLUGINS; do
    if plugin_installed "$plugin"; then
      ok "$plugin already installed"
    elif run_retry claude plugin install --scope user "$plugin@$RUFLO_MARKETPLACE_NAME"; then
      ok "$plugin installed"
    else
      fail "$plugin install failed"; failed=1
    fi
  done

  if (( failed )); then record plugins fail "some plugins failed"; return 1; fi
  record plugins ok "$(wc -w <<<"$RUFLO_PLUGINS" | tr -d ' ') plugins"
}

# -----------------------------------------------------------------------------
# Phase 4 — Context (CLAUDE.md, skills, daemon)
# -----------------------------------------------------------------------------
# Never overwrites project files: init runs only when ruflo is not set up yet,
# and skills only when the skills folder is missing.
phase_context() {
  phase_header 4 "Context — CLAUDE.md, skills, daemon"

  if [[ -z "$PROJECT_DIR" ]]; then
    warn "no project folder; skipped"; record context skip "no project"; return 0
  fi

  local -a quiet=(--yes --no-signup --no-telemetry-prompt --no-global --no-skills-sh)
  if [[ -f "$PROJECT_DIR/.claude-flow/config.yaml" ]]; then
    ok "ruflo already initialised in project"
  else
    info "ruflo not initialised, running init"
    (cd "$PROJECT_DIR" && run ruflo init "${quiet[@]}") || { fail "ruflo init failed"; record context fail "init failed"; return 1; }
  fi

  if [[ -f "$PROJECT_DIR/CLAUDE.md" ]]; then ok "CLAUDE.md present"
  else warn "CLAUDE.md missing"
  fi

  if [[ -d "$PROJECT_DIR/.claude/skills" ]]; then
    ok "skills: $(find "$PROJECT_DIR/.claude/skills" -name SKILL.md | wc -l | tr -d ' ') loaded"
  else
    info "skills missing, installing"
    (cd "$PROJECT_DIR" && run ruflo init skills) || warn "ruflo init skills failed"
  fi

  if [[ "$RUFLO_START_DAEMON" == "1" ]]; then
    if (cd "$PROJECT_DIR" && run ruflo daemon start); then ok "daemon running"
    else warn "daemon did not start (see log)"
    fi
  fi

  record context ok "project ready"
}

# -----------------------------------------------------------------------------
# Phase 5 — Verify & summary
# -----------------------------------------------------------------------------
phase_verify() {
  phase_header 5 "Summary"

  local entry phase status message mark
  for entry in "${RESULTS[@]}"; do
    IFS='|' read -r phase status message <<<"$entry"
    case "$status" in
      ok)   mark="${C_GREEN}✓${C_RESET}" ;;
      skip) mark="${C_DIM}–${C_RESET}" ;;
      *)    mark="${C_RED}✗${C_RESET}" ;;
    esac
    say "  $mark $(printf '%-10s' "$phase") $message"
  done
  say ""
  if (( FAILED )); then
    say "${C_RED}${C_BOLD}Bootstrap finished with errors.${C_RESET} Log: $BOOTSTRAP_LOG"
  else
    say "${C_GREEN}${C_BOLD}Bootstrap complete.${C_RESET} Log: $BOOTSTRAP_LOG"
  fi
}

# -----------------------------------------------------------------------------
# Main
# -----------------------------------------------------------------------------
main() {
  parse_args "$@"
  : >"$BOOTSTRAP_LOG" 2>/dev/null || BOOTSTRAP_LOG=/dev/null

  say "${C_BOLD}SOKKARY Engine bootstrap v$SCRIPT_VERSION${C_RESET}$( (( DRY_RUN )) && printf ' (dry-run)')"

  local i name
  for i in "${!PHASES[@]}"; do
    name="${PHASES[$i]}"
    [[ "$name" == "verify" ]] && continue
    if ! phase_enabled "$name" "$i"; then
      record "$name" skip "skipped"; continue
    fi
    # Preflight and runtime gate everything after them.
    if ! "phase_$name"; then
      [[ "$name" == "preflight" || "$name" == "runtime" ]] && break
    fi
  done

  phase_verify
  return "$FAILED"
}

# `|| exit` keeps a failed run from also firing the ERR trap.
main "$@" || exit $?
