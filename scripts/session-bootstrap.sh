#!/usr/bin/env bash
# =============================================================================
#  SOKKARY Engine — Claude Code session bootstrap (v0.2)
# =============================================================================
#
#  Prepares a machine for Claude Code with ruflo, before Claude starts. It
#  reads the project first (.claude/settings.json, .mcp.json, the plugin
#  marketplaces they point at) and sets up only what the project declares.
#  Safe to run on every session: each step checks first and acts only when
#  something is missing.
#
#  Phases
#    0. preflight  tools, versions, project folder, read the project
#    1. runtime    ruflo CLI installed once, globally, with Bun (no cache)
#    2. mcp        user-scope ruflo MCP only if no project or plugin source
#    3. plugins    validate directory marketplaces and enabled plugins
#    4. trust      report (or, opt-in, grant) trust for the exact project root
#    5. context    ruflo init when not initialised, daemon start
#    6. verify     summary and the --plugin-dir fallback command
#
#  Usage
#    bash scripts/session-bootstrap.sh [--dry-run] [--only <phases>]
#                                      [--skip <phases>] [--project <dir>]
#    phases are names or numbers, comma-separated: runtime,mcp or 1,2
#
#  Settings (environment variables, all optional)
#    RUFLO_VERSION             ruflo version to install            (3.85.0)
#    RUFLO_PLUGINS             extra plugins to check, "name" or
#                              "name@marketplace", space-separated (none)
#    RUFLO_MCP_NAME            name for a user-scope MCP server    (claude-flow)
#    RUFLO_MCP_TOOLS           limit MCP tool categories, e.g. "memory,swarm"
#    RUFLO_START_DAEMON        start the ruflo daemon: 1 or 0      (1)
#    BOOTSTRAP_SKIP_REINSTALL  keep any installed ruflo version    (unset)
#    BOOTSTRAP_INSTALL_REMOTE  1 = add remote (github) marketplaces and
#                              install their enabled plugins       (0)
#    BOOTSTRAP_TRUST_PROJECT   1 = mark the exact project root as trusted
#                              in $HOME/.claude.json (projects.<root>.
#                              hasTrustDialogAccepted=true). Project plugins
#                              load only in a trusted project      (0)
#    BOOTSTRAP_LOG             log file   (${TMPDIR:-/tmp}/sokkary-bootstrap.log)
#
#  Directory marketplaces are never "marketplace add"-ed or "plugin install"-ed:
#  project settings load them in place once the project is trusted.
#
#  Exit codes: 0 ready · 1 a required step failed · 2 bad usage
# =============================================================================

set -Eeuo pipefail
shopt -s nullglob

# ---- Configuration ---------------------------------------------------------
readonly SCRIPT_VERSION="0.2.0"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR

RUFLO_VERSION="${RUFLO_VERSION:-3.85.0}"
RUFLO_PLUGINS="${RUFLO_PLUGINS:-}"
RUFLO_MCP_NAME="${RUFLO_MCP_NAME:-claude-flow}"
RUFLO_MCP_TOOLS="${RUFLO_MCP_TOOLS:-}"
RUFLO_START_DAEMON="${RUFLO_START_DAEMON:-1}"
BOOTSTRAP_INSTALL_REMOTE="${BOOTSTRAP_INSTALL_REMOTE:-0}"
BOOTSTRAP_TRUST_PROJECT="${BOOTSTRAP_TRUST_PROJECT:-0}"
BOOTSTRAP_LOG="${BOOTSTRAP_LOG:-${TMPDIR:-/tmp}/sokkary-bootstrap.log}"
readonly USER_CONFIG="$HOME/.claude.json"

readonly MIN_NODE_MAJOR=20
readonly PHASES=(preflight runtime mcp plugins trust context verify)

DRY_RUN=0 ONLY_PHASES="" SKIP_PHASES="" PROJECT_DIR="" PROJECT_ROOT=""

# Results collected for the final summary: "phase|status|message"
declare -a RESULTS=()
FAILED=0

# What the project declares (filled by discover_project, tab-separated rows)
DISCOVERED=0
declare -a MKTS=()      # name  type  location  state
declare -a PLUGS=()     # name@marketplace  origin  status
declare -a MCPS=()      # source  server  config-json
declare -a REJECTS=()   # names that failed validation
MCP_DECISION="not evaluated"
TRUST_STATE="not evaluated"

# ---- Output helpers --------------------------------------------------------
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

phase_header() { say ""; say "${C_BOLD}${C_CYAN}[$1] $2${C_RESET}"; }

record() { RESULTS+=("$1|$2|$3"); if [[ "$2" == "fail" ]]; then FAILED=1; fi; }

# Run a command, or only print it with --dry-run. Output goes to the log.
run() {
  if (( DRY_RUN )); then info "${C_DIM}dry-run:${C_RESET} $*"; return 0; fi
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

on_error() { fail "unexpected error at line $1 (see $BOOTSTRAP_LOG)"; }
trap 'on_error $LINENO' ERR

# ---- Arguments -------------------------------------------------------------
# Help = the header comment: the title (line 3) and everything between the
# second and third "# ====" rules.
usage() { awk '/^# ====/ { n++; next } n == 1 || n == 2 { sub(/^# ?/, ""); print } n > 2 { exit }' "${BASH_SOURCE[0]}"; }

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

# ---- Project discovery (read-only) -----------------------------------------
# The project folder: --project, then CLAUDE_PROJECT_DIR, then the git repo
# this script lives in, then the first git checkout under the current folder
# (cloud setup scripts start in the folder that holds the checkouts).
resolve_project_dir() {
  [[ -n "$PROJECT_ROOT" ]] && return 0
  local candidate
  for candidate in "$PROJECT_DIR" "${CLAUDE_PROJECT_DIR:-}"; do
    [[ -n "$candidate" && -d "$candidate" ]] && { PROJECT_DIR="$(cd "$candidate" && pwd -P)"; break; }
  done
  if [[ ! -d "$PROJECT_DIR" ]]; then
    PROJECT_DIR=""
    if candidate="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null)"; then
      PROJECT_DIR="$candidate"
    else
      for candidate in ./*/.git; do PROJECT_DIR="$(cd "${candidate%/.git}" && pwd -P)"; break; done
    fi
  fi
  [[ -n "$PROJECT_DIR" ]] || return 1
  # Trust is keyed on the exact absolute root (V2L b3): git top level, realpath.
  PROJECT_ROOT="$(git -C "$PROJECT_DIR" rev-parse --show-toplevel 2>/dev/null || printf '%s' "$PROJECT_DIR")"
  PROJECT_ROOT="$(cd "$PROJECT_ROOT" && pwd -P)"
}

# Node program: reads settings.json, marketplaces, plugin manifests, .mcp.json
# and prints tab-separated rows: MKT / PLUG / MCP / NOTE.
# shellcheck disable=SC2016  # JavaScript, not shell
readonly DISCOVER_JS='
const fs=require("fs"),path=require("path");
const [root,extra]=process.argv.slice(1);
const rd=f=>{try{return JSON.parse(fs.readFileSync(f,"utf8"))}catch(e){return e.code==="ENOENT"?null:{__err:e.message}}};
// Names from project JSON must match NAME; anything else is rejected (no forged rows).
const NAME=/^[A-Za-z0-9][A-Za-z0-9._-]*$/, ok=n=>typeof n==="string"&&NAME.test(n);
const okKey=k=>{const p=k.split("@");return p.length===2&&ok(p[0])&&ok(p[1]);};
const rows=[],row=(...a)=>rows.push(a.map(x=>String(x).replace(/[\x00-\x1f\x7f]/g,"?")).join("\t"));
const reject=(what,v)=>row("REJECT",what+" "+JSON.stringify(String(v)).slice(0,100));
const mcp=(src,sn,c)=>ok(sn)?row("MCP",src,sn,JSON.stringify(c)):reject("MCP server name ("+src+")",sn);
const s=rd(path.join(root,".claude/settings.json"));
if(!s) row("NOTE","no .claude/settings.json"); else if(s.__err) row("NOTE","settings.json unreadable: "+s.__err);
const S=s&&!s.__err?s:{}, mk={};
for(const [n,v] of Object.entries(S.extraKnownMarketplaces||{})){
  if(!ok(n)){reject("marketplace name",n);continue;}
  const src=(v&&v.source)||{}, t=src.source||"unknown", loc=src.repo||src.url||src.path||"";
  if(/[\x00-\x1f\x7f]/.test(loc)||!/^[A-Za-z0-9.\/~]/.test(loc)){reject("marketplace "+n+" location",loc);continue;}
  if(t==="directory"){
    const abs=path.resolve(root,src.path||""), m=rd(path.join(abs,".claude-plugin/marketplace.json"));
    mk[n]={t,abs,m:m&&!m.__err?m:null};
    row("MKT",n,t,abs,m?(m.__err?"bad-manifest":"ok"):"no-manifest");
  } else { mk[n]={t}; row("MKT",n,ok(t)?t:"unknown",loc,"remote"); }
}
const want=new Map();
for(const [k,v] of Object.entries(S.enabledPlugins||{})) if(v===true){ if(okKey(k)) want.set(k,"enabled"); else reject("enabledPlugins key",k); }
for(const k of (extra||"").split(/[\s,]+/).filter(Boolean)){
  if(!(ok(k)||okKey(k))){reject("RUFLO_PLUGINS entry",k);continue;}
  const d=Object.keys(mk).find(n=>mk[n].m&&(mk[n].m.plugins||[]).some(e=>e.name===k));
  const key=k.includes("@")?k:k+"@"+(d||"?"); if(!want.has(key)) want.set(key,"extra");
}
const res=[], local=new Set();
for(const [k,origin] of want){
  const i=k.lastIndexOf("@"), name=k.slice(0,i), M=mk[k.slice(i+1)]; let st;
  if(!M) st="missing (marketplace not declared)";
  else if(M.t!=="directory") st="remote";
  else if(!M.m) st="missing (no readable marketplace.json)";
  else {
    const e=(M.m.plugins||[]).find(x=>x.name===name);
    const src=e&&(typeof e.source==="string"?e.source:(e.source&&e.source.path)||"");
    const pd=e?path.resolve(M.abs,src):"";
    if(!e) st="missing (not in marketplace.json)";
    else if(!fs.existsSync(path.join(pd,".claude-plugin/plugin.json"))) st="missing (no plugin.json)";
    else { st="found"; local.add(name); const mc=rd(path.join(pd,".mcp.json")), sv=mc&&!mc.__err?(mc.mcpServers||mc):{};
      for(const sn of Object.keys(sv)) mcp("plugin "+name,sn,sv[sn]); } }
  res.push([k,origin,st,name]);
}
for(const [k,origin,st,name] of res)
  row("PLUG",k,origin,st==="remote"&&local.has(name)?"remote (same name enabled locally: not installed)":st);
const pm=rd(path.join(root,".mcp.json"));
if(pm&&!pm.__err) for(const [sn,c] of Object.entries(pm.mcpServers||{})) mcp("project .mcp.json",sn,c);
const u=rd(path.join(process.env.HOME||"",".claude.json"));
if(u&&!u.__err) for(const [sn,c] of Object.entries(u.mcpServers||{})) mcp("user scope",sn,c);
console.log(rows.join("\n"));
'

discover_project() {
  if (( DISCOVERED )); then [[ -n "$PROJECT_ROOT" ]]; return; fi
  DISCOVERED=1
  resolve_project_dir || return 1
  local out kind a b c d
  out="$(node -e "$DISCOVER_JS" "$PROJECT_DIR" "$RUFLO_PLUGINS")" || { fail "could not read the project"; return 1; }
  while IFS=$'\t' read -r kind a b c d; do
    case "$kind" in
      MKT)  MKTS+=("$a"$'\t'"$b"$'\t'"$c"$'\t'"$d") ;;
      PLUG) PLUGS+=("$a"$'\t'"$b"$'\t'"$c") ;;
      MCP)  MCPS+=("$a"$'\t'"$b"$'\t'"$c") ;;
      NOTE) warn "$a" ;;
      REJECT) REJECTS+=("$a"); warn "rejected invalid name: $a" ;;
    esac
  done <<<"$out"
}

is_ruflo_server() { [[ "$1" =~ ^(ruflo|claude-flow)$ || "$2" =~ ruflo|claude-flow ]]; }

# ---- Phase 0 — Preflight ---------------------------------------------------
phase_preflight() {
  phase_header 0 "Preflight"
  local missing=0 tool
  for tool in git node claude; do
    if has "$tool"; then ok "$tool $("$tool" --version 2>/dev/null | head -n1)"
    else fail "$tool not found"; missing=1
    fi
  done
  for tool in jq python3; do has "$tool" && info "$tool available (optional)"; done
  local major=0
  has node && major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo 0)"
  if (( major < MIN_NODE_MAJOR )); then fail "Node.js $MIN_NODE_MAJOR+ required (found $major)"; missing=1; fi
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
  if (( missing )); then record preflight fail "required tools missing"; return 1; fi
  if discover_project; then
    ok "project: $PROJECT_DIR (root $PROJECT_ROOT)"
    ok "read: ${#MKTS[@]} marketplaces, ${#PLUGS[@]} plugins, ${#MCPS[@]} MCP servers"
  else
    warn "no project folder found; project steps will be skipped"
  fi
  record preflight ok "tools ready"
}

# ---- Phase 1 — Runtime (ruflo CLI) -----------------------------------------
# One global install, fetched fresh (--no-cache), pinned to RUFLO_VERSION, so
# the MCP server, hooks and daemon all run the same copy.
phase_runtime() {
  phase_header 1 "Runtime — ruflo@$RUFLO_VERSION"
  export PATH="$HOME/.bun/bin:$PATH"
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
  if has ruflo; then ok "ruflo $(ruflo --version 2>/dev/null | tail -n1)"; record runtime ok "ruflo on PATH"
  else fail "ruflo is not on PATH after install"; record runtime fail "ruflo missing"; return 1; fi
}

# ---- Phase 2 — MCP server (only when the project provides none) ------------
phase_mcp() {
  phase_header 2 "MCP — ruflo server source"
  discover_project || true
  local entry src name cfg project_src="" user_dup=""
  for entry in "${MCPS[@]}"; do
    IFS=$'\t' read -r src name cfg <<<"$entry"
    is_ruflo_server "$name" "$cfg" || continue
    if [[ "$src" == "user scope" ]]; then user_dup="$name"
    else project_src+="${project_src:+, }$src:$name"; info "ruflo server from $src: $name"
    fi
  done
  if [[ -n "$project_src" ]]; then
    MCP_DECISION="not registered: provided by $project_src"
    ok "no user-scope server added (project already provides one; avoids a duplicate tool set)"
    [[ -n "$user_dup" ]] && warn "user-scope '$user_dup' also exists: duplicate; remove with: claude mcp remove $user_dup --scope user"
    record mcp ok "provided by project/plugin"; return 0
  fi
  if [[ -n "$user_dup" ]]; then
    MCP_DECISION="already registered at user scope: $user_dup"
    ok "$user_dup already registered (user scope)"; record mcp ok "already registered"; return 0
  fi
  local -a env_args=(-e "CLAUDE_FLOW_MCP_TRANSPORT=stdio")
  [[ -n "$PROJECT_DIR" ]]     && env_args+=(-e "CLAUDE_FLOW_CWD=$PROJECT_DIR")
  [[ -n "$RUFLO_MCP_TOOLS" ]] && env_args+=(-e "CLAUDE_FLOW_MCP_TOOLS=$RUFLO_MCP_TOOLS")
  info "no project or plugin ruflo server found"
  # The name goes first: -e takes several values and would otherwise swallow it.
  if run claude mcp add "$RUFLO_MCP_NAME" --scope user "${env_args[@]}" -- "$(command -v ruflo || echo ruflo)" mcp start; then
    local verb="registered"; (( DRY_RUN )) && verb="would register (dry-run)"
    MCP_DECISION="$verb $RUFLO_MCP_NAME at user scope (no project source)"
    ok "$RUFLO_MCP_NAME $verb (user scope)"; record mcp ok "$verb"
  else
    MCP_DECISION="registration failed"
    fail "claude mcp add failed"; record mcp fail "not registered"; return 1
  fi
}

# ---- Phase 3 — Plugins (as declared in .claude/settings.json) --------------
install_remote() {
  local mkt="$1" loc="$2" entry key st
  if claude plugin marketplace list --json 2>/dev/null | grep -qF -- "\"$mkt\""; then
    ok "remote marketplace '$mkt' present"
  elif ! run_retry claude plugin marketplace add "$loc"; then
    fail "could not add marketplace $loc"; return 1
  fi
  for entry in "${PLUGS[@]}"; do
    IFS=$'\t' read -r key _ st <<<"$entry"
    [[ "$key" == *"@$mkt" && "$st" == "remote" ]] || continue
    if claude plugin list --json 2>/dev/null | grep -qF -- "\"$key\""; then ok "$key already installed"
    elif run_retry claude plugin install --scope user "$key"; then ok "$key installed"
    else fail "$key install failed"; return 1
    fi
  done
}

phase_plugins() {
  phase_header 3 "Plugins — from .claude/settings.json"
  if ! discover_project; then warn "no project; skipped"; record plugins skip "no project"; return 0; fi
  if (( ${#REJECTS[@]} )); then fail "${#REJECTS[@]} invalid names in project JSON were ignored"; fi
  if (( ${#MKTS[@]} == 0 && ${#PLUGS[@]} == 0 )); then
    info "project declares no marketplaces or plugins"; record plugins ok "none declared"; return 0
  fi
  local entry name type loc state failed=0
  for entry in "${MKTS[@]}"; do
    IFS=$'\t' read -r name type loc state <<<"$entry"
    if [[ "$type" == "directory" ]]; then
      if [[ "$state" != "ok" ]]; then fail "marketplace '$name' ($loc): $state"; failed=1; continue; fi
      # Read-only check; runs in --dry-run too. Never "marketplace add" here.
      if claude plugin validate "$loc" >>"$BOOTSTRAP_LOG" 2>&1; then ok "marketplace '$name' (directory $loc) validates; loaded in place"
      else fail "marketplace '$name' failed 'claude plugin validate $loc'"; failed=1; fi
    elif [[ "$BOOTSTRAP_INSTALL_REMOTE" == "1" ]]; then
      install_remote "$name" "$loc" || failed=1
    else
      warn "marketplace '$name' is remote ($type $loc): not installed (set BOOTSTRAP_INSTALL_REMOTE=1)"
    fi
  done
  local key origin st found=0 missing=0 remote=0
  for entry in "${PLUGS[@]}"; do
    IFS=$'\t' read -r key origin st <<<"$entry"
    case "$st" in
      found)    found=$((found + 1)); log_raw "plugin $key: found ($origin)"
                [[ "$origin" == "extra" ]] && warn "$key found but not in enabledPlugins (settings are not edited)" ;;
      remote*)  remote=$((remote + 1)); info "$key: $st" ;;
      *)        missing=$((missing + 1)); fail "$key: $st" ;;
    esac
  done
  ok "$found plugins found in directory marketplaces"
  if (( missing || ${#REJECTS[@]} )); then failed=1; fi
  if (( failed )); then record plugins fail "$found found, $missing missing, $remote remote, ${#REJECTS[@]} rejected"; return 1; fi
  record plugins ok "$found found, $remote remote"
}

# ---- Phase 4 — Trust (exact project root in $HOME/.claude.json) ------------
# shellcheck disable=SC2016  # JavaScript, not shell
readonly TRUST_JS='
const fs=require("fs"),[file,root,mode,out]=process.argv.slice(1);
const d=fs.existsSync(file)?JSON.parse(fs.readFileSync(file,"utf8")):{};
if(typeof d!=="object"||d===null||Array.isArray(d)) throw new Error("not a JSON object");
const cur=!!(d.projects&&d.projects[root]&&d.projects[root].hasTrustDialogAccepted===true);
if(mode==="read"||cur){ console.log(mode==="read"?(cur?"trusted":"untrusted"):"unchanged"); process.exit(0); }
d.projects=d.projects||{}; d.projects[root]=Object.assign({},d.projects[root],{hasTrustDialogAccepted:true});
fs.writeFileSync(out,JSON.stringify(d,null,2)+"\n"); console.log("written");
'

phase_trust() {
  phase_header 4 "Trust — exact project root"
  if ! discover_project; then warn "no project; skipped"; record trust skip "no project"; return 0; fi
  [[ -n "${CLAUDE_CONFIG_DIR:-}" ]] && warn "CLAUDE_CONFIG_DIR is set; using $USER_CONFIG anyway (behaviour UNVERIFIED)"
  local state
  if ! state="$(node -e "$TRUST_JS" "$USER_CONFIG" "$PROJECT_ROOT" read 2>>"$BOOTSTRAP_LOG")"; then
    TRUST_STATE="unknown ($USER_CONFIG unreadable)"
    fail "$USER_CONFIG is not valid JSON; not touched"; record trust fail "config unreadable"; return 1
  fi
  if [[ "$state" == "trusted" ]]; then
    TRUST_STATE="trusted"; ok "$PROJECT_ROOT already trusted"; record trust ok "trusted"; return 0
  fi
  if [[ "$BOOTSTRAP_TRUST_PROJECT" != "1" ]]; then
    TRUST_STATE="untrusted (project plugins will not load; set BOOTSTRAP_TRUST_PROJECT=1)"
    warn "$PROJECT_ROOT is not trusted: project plugins and settings are ignored"
    record trust skip "untrusted (opt-in not set)"; return 0
  fi
  if (( DRY_RUN )); then
    info "dry-run: would set projects[\"$PROJECT_ROOT\"].hasTrustDialogAccepted=true in $USER_CONFIG"
    TRUST_STATE="untrusted (dry-run)"; record trust ok "dry-run"; return 0
  fi
  # Atomic merge: temp file in the same folder, then rename. Keeps other keys.
  local tmp result
  tmp="$(mktemp "$USER_CONFIG.XXXXXX")" || { fail "cannot create temp file"; record trust fail "temp file"; return 1; }
  if result="$(node -e "$TRUST_JS" "$USER_CONFIG" "$PROJECT_ROOT" write "$tmp" 2>>"$BOOTSTRAP_LOG")" \
     && [[ "$result" == "written" ]]; then
    [[ -f "$USER_CONFIG" ]] && cp -p "$USER_CONFIG" "$USER_CONFIG.bootstrap-backup"
    chmod 600 "$tmp" && mv -f "$tmp" "$USER_CONFIG"
    TRUST_STATE="trusted (granted by bootstrap)"
    ok "trusted $PROJECT_ROOT in $USER_CONFIG"; record trust ok "trust granted"
  else
    rm -f "$tmp"; fail "could not update $USER_CONFIG"; record trust fail "write failed"; return 1
  fi
}

# ---- Phase 5 — Context (CLAUDE.md, skills, daemon) -------------------------
# Never overwrites project files: init runs only when ruflo is not set up yet,
# and skills only when the skills folder is missing.
phase_context() {
  phase_header 5 "Context — CLAUDE.md, skills, daemon"
  if ! discover_project; then warn "no project folder; skipped"; record context skip "no project"; return 0; fi
  if ! has ruflo && (( ! DRY_RUN )); then warn "ruflo not on PATH; skipped"; record context skip "no ruflo"; return 0; fi
  local -a quiet=(--yes --no-signup --no-telemetry-prompt --no-global --no-skills-sh)
  if [[ -f "$PROJECT_DIR/.claude-flow/config.yaml" ]]; then ok "ruflo already initialised (.claude-flow/config.yaml)"
  else info "no .claude-flow/config.yaml, running init"
    (cd "$PROJECT_DIR" && run ruflo init "${quiet[@]}") || { fail "ruflo init failed"; record context fail "init failed"; return 1; }
  fi
  if [[ -f "$PROJECT_DIR/CLAUDE.md" ]]; then ok "CLAUDE.md present"; else warn "CLAUDE.md missing"; fi
  if [[ -d "$PROJECT_DIR/.claude/skills" ]]; then ok "skills: $(find "$PROJECT_DIR/.claude/skills" -name SKILL.md | wc -l | tr -d ' ') found"
  else info "skills missing, installing"
    (cd "$PROJECT_DIR" && run ruflo init skills) || warn "ruflo init skills failed"
  fi
  if [[ "$RUFLO_START_DAEMON" == "1" ]]; then
    if (cd "$PROJECT_DIR" && run ruflo daemon start); then ok "daemon running"
    else warn "daemon did not start (see log)"
    fi
  fi
  record context ok "project ready"
}

# ---- Phase 6 — Verify & summary --------------------------------------------
phase_verify() {
  phase_header 6 "Summary"
  local entry name type loc state key origin st dirs=""
  if (( DISCOVERED )) && [[ -n "$PROJECT_ROOT" ]]; then
    say "  Marketplaces:"
    for entry in "${MKTS[@]}"; do
      IFS=$'\t' read -r name type loc state <<<"$entry"
      say "    $name  $type  $loc  ($state)"
      [[ "$type" == "directory" ]] && dirs+=" --plugin-dir $(printf '%q' "./${loc#"$PROJECT_ROOT"/}")"
    done
    for entry in "${REJECTS[@]}"; do say "  Rejected: $entry"; done
    say "  Plugins (${#PLUGS[@]}):"
    for entry in "${PLUGS[@]}"; do
      IFS=$'\t' read -r key origin st <<<"$entry"
      say "    $(printf '%-40s' "$key") $st$([[ "$origin" == extra ]] && printf ' [extra, not enabled]')"
    done
    say "  MCP:   $MCP_DECISION"
    say "  Trust: $PROJECT_ROOT -> $TRUST_STATE"
    [[ -n "$dirs" ]] && say "  Fallback without trust:  cd $(printf '%q' "$PROJECT_ROOT") && claude$dirs"
    say ""
  fi
  local phase status message mark
  for entry in "${RESULTS[@]}"; do
    IFS='|' read -r phase status message <<<"$entry"
    case "$status" in ok) mark="${C_GREEN}✓${C_RESET}" ;; skip) mark="${C_DIM}–${C_RESET}" ;; *) mark="${C_RED}✗${C_RESET}" ;; esac
    say "  $mark $(printf '%-10s' "$phase") $message"
  done
  say ""
  if (( FAILED )); then say "${C_RED}${C_BOLD}Bootstrap finished with errors.${C_RESET} Log: $BOOTSTRAP_LOG"
  else say "${C_GREEN}${C_BOLD}Bootstrap complete.${C_RESET} Log: $BOOTSTRAP_LOG"; fi
}

# ---- Main ------------------------------------------------------------------
main() {
  parse_args "$@"
  : >"$BOOTSTRAP_LOG" 2>/dev/null || BOOTSTRAP_LOG=/dev/null
  say "${C_BOLD}SOKKARY Engine bootstrap v$SCRIPT_VERSION${C_RESET}$( (( DRY_RUN )) && printf ' (dry-run)')"
  local i name
  for i in "${!PHASES[@]}"; do
    name="${PHASES[$i]}"
    [[ "$name" == "verify" ]] && continue
    if ! phase_enabled "$name" "$i"; then record "$name" skip "skipped"; continue; fi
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
