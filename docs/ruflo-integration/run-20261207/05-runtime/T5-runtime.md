# T5: Runtime boot test of the 27 vendored plugins

- Task: T5. Prerequisites: placement and T2.L (`01-extraction/T2.L-loading.md`). Validator: V5.
- CLI: `claude --version` → `2.1.339 (Claude Code)`
- Scratch root: `R=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/t5`
  - `$R/proj` is `cp -a` of the repo on branch `claude-code/quirky-cori-gozmik`, 16 MB with no node_modules. It is trusted in `$R/home`.
  - `$R/proj-untrusted` is a second `cp -a`, used for the fallback route.
  - `$R/home` is the isolated HOME for sessions A0, A1, A, F and B. `$R/homeC` is the untrusted HOME for session C. `$R/homeD` is the trusted control HOME (see C).
- Raw artefacts in `$R`: `validate.txt`; `session{A0-firststart,A2-warm,A,F,B,C,C2,C3,D}.jsonl`; `.err` files; `sessionA0-init.json`, `sessionA-init.json`, `sessionB-init.json`, `sessionC-init.json`; debug logs under `$R/home/.claude/debug/`. The paths are in `sessionA.debugpath` and `sessionC.debugpath`. The summariser is `$R/bin/summ.py`.
- Nothing in the repo was edited except this file. The real `~/.claude` and `~/.claude.json` were not changed.

## Isolation and trust method

- Auth: `~/.claude/.credentials.json` was copied to `$R/home/.claude/.credentials.json` and set to mode 600. Its contents were not printed. The same was done for `homeC`. Headless auth worked in every run, with exit 0.
- Trust: `$R/home/.claude.json` was written by hand as follows:
  ```json
  {"hasCompletedOnboarding": true,
   "projects": {"/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/t5/proj": {"hasTrustDialogAccepted": true, "allowedTools": []}}}
  ```
  The key is `projects["<absolute realpath of project root>"].hasTrustDialogAccepted = true`. The CLI names the same key in its own warning in the untrusted run: *"…or set projects[".../proj-untrusted"].hasTrustDialogAccepted: true in .../homeC/.claude.json"*. The flag was still `True` after the CLI rewrote the file.
- Every session ran with `cd $R/proj` (the project root) and `HOME=$R/home`, with stdin set to `< /dev/null`.

---

## 1. Manifest validation: **PASS**

The command was `cd $R/proj; for d in .plugins/*/ .plugins; do claude plugin validate "$d"; done`. The full output is in `$R/validate.txt`.

| Result | Plugins |
|---|---|
| `√ Validation passed` (16 plugins plus the marketplace) | agentic-qe-fleet, ruflo-agent, ruflo-aidefence, ruflo-autopilot, ruflo-browser, ruflo-core, ruflo-docs, ruflo-federation, ruflo-goals, ruflo-intelligence, ruflo-iot-cognitum, ruflo-migrations, ruflo-observability, ruflo-security-audit, ruflo-testgen, ruflo-workflows, `.plugins` (marketplace.json) |
| `√ Validation passed with warnings` (11) | ruflo-adr, ruflo-agentdb, ruflo-ddd, ruflo-knowledge-graph, ruflo-loop-workers, ruflo-plugin-creator, ruflo-protector, ruflo-ruvector, ruflo-ruvllm, ruflo-sparc, ruflo-swarm |

Every validation passed. None of the warnings blocks loading. They fall into three types:
- `ICON_MISSING`: no `.claude-plugin/icon.png`. This is a catalog warning only.
- `README.md has no line that installs "<name>" from a marketplace`. This applies to ruflo-adr, ruflo-ddd, ruflo-knowledge-graph, ruflo-migrations, ruflo-observability, ruflo-iot-cognitum, ruflo-protector, ruflo-ruvector and ruflo-sparc.
- TypeScript check warnings in the hooks-module and test files. Examples: ruflo-swarm `TS2307: Cannot find module 'vitest'`, `TS7006`; ruflo-agentdb `TS2345`, `TS2304: Cannot find name 'setTimeout'`.

The validator also lists what each hooks module registers. 26 of the 27 plugins use a `hooks/hooks.json` → `modules: ["./register.ts"]` function-hooks module. ruflo-core alone uses classic command hooks.

## 2. Runtime discovery (auto-load route): **PASS, with a first-start caveat**. 27/27 loaded.

### 2a. First-ever start in a fresh HOME (session A0): 0/27 loaded

```
cd $R/proj && HOME=$R/home claude -p --output-format stream-json --verbose --model haiku --max-turns 1 "reply OK"
→ exit 0, result "OK", 42 s
init.plugins: only @synced/@builtin entries; no ruflo-local or ruflo plugins
init.mcp_servers: claude-flow (project) failed; no plugin:ruflo-* servers; agents 72
```

The debug rerun (`--debug`) shows the cause:
```
Skipping orphaned enabledPlugins entry ruflo-core@ruflo-local: marketplace not registered   (×29, incl. ruflo-mods@ruflo, ruflo-console@ruflo)
22:46:45.877 SessionStart:startup [command hook 3] finished with status 0 (30010ms)          ← project hook delays the session ~30 s
22:46:45.891 installPluginsForHeadless: starting
22:46:45.900 [reconcile] 2 marketplace(s): ruflo(install), ruflo-local(install)
22:46:46.204 git clone: url=https://github.com/ruvnet/ruflo.git ...                          ← github marketplace cloned FIRST
(process exits after the 1-turn reply, before reconcile finishes → no known_marketplaces.json)
```

The plugin settings are read correctly. Headless marketplace registration runs in the background, though, after the project's SessionStart hooks. It reconciles the GitHub `ruflo` marketplace (a full clone of `ruvnet/ruflo`) before the directory marketplace `ruflo-local`. A one-turn `-p` session exits before that finishes, so on the very first start nothing from `.plugins` is loaded. T2.L did not see this because its fixture had only the directory marketplace and no slow SessionStart hook.

### 2b. Warm-up session (A1): registration completes and the plugins load in the same process

```
HOME=$R/home claude -p --debug ... --max-turns 3 --allowedTools "Bash(sleep:*)" -- "Run the bash command: sleep 170 . Then reply OK."
22:47:55.488 git clone succeeded: https://github.com/ruvnet/ruflo.git          (~6 s)
22:47:55.503 installPluginsForHeadless: installed marketplace ruflo
22:47:55.505 installPluginsForHeadless: installed marketplace ruflo-local
22:47:55.505 clearPluginCache: invalidating loadAllPlugins cache (headlessPluginInstall: marketplaces reconciled)
known_marketplaces.json → ruflo-local: {"source":{"source":"directory","path":"$R/proj/.plugins"}, "installLocation":"$R/proj/.plugins"}
```

The turn-1 init listed 0 ruflo-local plugins. The turn-2 init in the same process listed all 27.

### 2c. Session A: fresh process after registration. **27/27 loaded**

```
cd $R/proj && HOME=$R/home claude -p --debug --output-format stream-json --verbose --model haiku --max-turns 1 "reply OK"
→ exit 0, "OK", 29 s. Raw init: $R/sessionA-init.json
plugins: 27 × <name>@ruflo-local (path $R/proj/.plugins/<name>, read in place) + ruflo-mods@ruflo 0.17.8 + ruflo-console@ruflo 0.52.1 (cache copy)
         + 7 @synced + 4 @builtin; no plugin load errors
mcp_servers: plugin:ruflo-core:ruflo connected · plugin:agentic-qe-fleet:agentic-qe connected · claude-flow (project) connected
             · ruflo-console pending · (env-synced design/Notion servers needs-auth/failed — not ruflo)
counts: agents 129, slash_commands 439, skills 216, tools 947 (ruflo 400 + claude-flow 400 + agentic-qe 91 + other)
hooks: "Registered 13 hooks from 38 plugins"; 26 hooks modules "<name>@ruflo-local loaded (worker, ... tier user)"
```

Hooks-module timing: at startup the log says *"installed plugins' hooks modules not loaded: rollout flag (tengu_plugin_hooks_modules) is not answered yet in this wake"*. All 26 modules then loaded about 0.35 s later, before the first turn: `hooks module ruflo-swarm@ruflo-local loaded (worker, environment 5, tier user)`. None failed.

### Per-plugin table (session A; B was identical row for row)

Columns: agents (A), commands (C) and skills (S) carry the `<plugin>:` prefix. "Module cmd" is the unprefixed command that the plugin's hooks module registers.

| # | Plugin | Loaded | A/C/S | MCP | Module cmd | Identifiable contribution |
|---|---|---|---|---|---|---|
| 1 | ruflo-core | yes | 4/5/5 | `plugin:ruflo-core:ruflo` connected (400 tools) | – (classic hooks) | agent `ruflo-core:coder` |
| 2 | ruflo-swarm | yes | 2/4/2 | – | – (module: session.start, turn.*, ui.*, agent.spawn) | agent `ruflo-swarm:architect` |
| 3 | ruflo-autopilot | yes | 1/4/2 | – | `autopilot-mod` | agent `ruflo-autopilot:autopilot-coordinator` |
| 4 | ruflo-loop-workers | yes | 1/4/2 | – | `loop-mod` | agent `ruflo-loop-workers:loop-worker-coordinator` |
| 5 | ruflo-workflows | yes | 3/13/5 | – | `wf-mod` | agent `ruflo-workflows:gaia-benchmark-runner` |
| 6 | ruflo-agentdb | yes | 1/4/2 | – | `agentdb-mod` | agent `ruflo-agentdb:agentdb-specialist` |
| 7 | ruflo-ruvector | yes | 1/5/4 | – | `ruvector-mod` | agent `ruflo-ruvector:vector-engineer` |
| 8 | ruflo-knowledge-graph | yes | 1/3/2 | – | `kg-mod` | agent `ruflo-knowledge-graph:graph-navigator` |
| 9 | ruflo-intelligence | yes | 1/5/3 | – | `intelligence-mod` | agent `ruflo-intelligence:intelligence-specialist` |
| 10 | ruflo-adr | yes | 1/6/5 | – | `adr-mod` | agent `ruflo-adr:adr-architect` |
| 11 | ruflo-ddd | yes | 1/4/3 | – | `ddd-mod` | agent `ruflo-ddd:domain-modeler` |
| 12 | ruflo-sparc | yes | 1/4/3 | – | `sparc-mod` | agent `ruflo-sparc:sparc-orchestrator` |
| 13 | ruflo-security-audit | yes | 1/3/2 | – | `secaudit-mod` | agent `ruflo-security-audit:security-auditor` |
| 14 | ruflo-aidefence | yes | 1/3/2 | – | `aidefence-mod` | agent `ruflo-aidefence:safety-specialist` |
| 15 | ruflo-protector | yes | 0/0/0 | – | `protector` | **only** the hooks module plus the unprefixed `/protector` command; no prefixed agent, command or skill |
| 16 | ruflo-testgen | yes | 1/4/3 | – | `testgen-mod` | agent `ruflo-testgen:tester` |
| 17 | ruflo-browser | yes | 1/11/10 | – | `browser-mod` | agent `ruflo-browser:browser-agent` |
| 18 | agentic-qe-fleet | yes | 11/18/9 | `plugin:agentic-qe-fleet:agentic-qe` connected (91 tools) | `aqe-mod` | agent `agentic-qe-fleet:qe-chaos-engineer` |
| 19 | ruflo-docs | yes | 1/3/2 | – | `docs-mod` | agent `ruflo-docs:docs-writer` |
| 20 | ruflo-ruvllm | yes | 1/4/3 | – | `ruvllm-mod` | agent `ruflo-ruvllm:llm-specialist` |
| 21 | ruflo-agent | yes | 9/6/5 | – | `agent-mod` | agent `ruflo-agent:nested-coordinator` |
| 22 | ruflo-plugin-creator | yes | 1/3/3 | – | `creator-mod` | agent `ruflo-plugin-creator:plugin-developer` |
| 23 | ruflo-migrations | yes | 1/3/2 | – | `migrations-mod` | agent `ruflo-migrations:migration-engineer` |
| 24 | ruflo-observability | yes | 1/3/2 | – | `observe-mod` | agent `ruflo-observability:observability-engineer` |
| 25 | ruflo-goals | yes | 4/6/5 | – | `goals-mod` | agent `ruflo-goals:deep-researcher` |
| 26 | ruflo-federation | yes | 1/4/3 | – | `federation-mod` | agent `ruflo-federation:federation-coordinator` |
| 27 | ruflo-iot-cognitum | yes | 4/6/5 | – | `iot-mod` | agent `ruflo-iot-cognitum:device-coordinator` |

No plugin is NONE. ruflo-protector has no prefixed component. Its only contributions are the `/protector` command and its hooks module, whose log line reads `events: session.start,turn.start,turn.complete,session.end,tool.check,agent.spawn,session.receive`.

Also loaded from the GitHub marketplace: `ruflo-mods@ruflo` (no prefixed components, hooks module only) and `ruflo-console@ruflo` (`ruflo-console:generate-console-theme`, plus the `ruflo-console` MCP server, which was pending in A and connected in B).

## 3. Duplicates: **PASS on names, FAIL on MCP and hook redundancy**

Source: `$R/sessionA-init.json` and the debug log.

- Full names: no duplicates in `agents`, `slash_commands`, `skills` or `tools`.
- The same bare agent name from more than one source: none. The project `.claude/agents` loaded no agent named `coder`, `tester`, `reviewer` and so on, so `ruflo-core:coder` has no unprefixed twin in this session.
- The same bare skill or command name from more than one source. The ruflo-related cases are:
  - `deep-research`: project skill (unprefixed), `anthropic-skills:deep-research`, `ruflo-goals:deep-research`
  - `swarm-init`: `coordination:swarm-init`, `swarm:swarm-init` (project commands), `ruflo-swarm:swarm-init`
  - `workflow-create`: `workflows:workflow-create` (project), `ruflo-workflows:workflow-create`
  - `neural-train`: `training:neural-train` (project), `ruflo-intelligence:neural-train`
  - The other overlaps are inside the project's own `.claude/commands` namespaces (`README` ×13, `config`, `init`, `spawn`, `status`, `list` and others) or between env-synced plugins (`setup`). Every ID stays distinct and the CLI reported no error.
- MCP: **both register**. `plugin:ruflo-core:ruflo` (plugin) and `claude-flow` (project `.mcp.json`) both connected in A and B. Each exposes **400 tools, and the 400 tool names are identical** (overlap 400/400, for example `mcp__plugin_ruflo-core_ruflo__memory_stats` and `mcp__claude-flow__memory_stats`). Both launch the same claude-flow MCP server (`[claude-flow-mcp] Starting in stdio mode` appears twice), so the session runs two server processes and carries 800 duplicate tool definitions.
- Hooks:
  - **Classic hooks overlap.** ruflo-core's `hooks/hooks.json` registers PreToolUse `Bash` and `Write|Edit|MultiEdit`, PostToolUse and PostToolUseFailure `Bash` and `Write|Edit|MultiEdit`, PreCompact `manual` and `auto`, and `Stop`. The project `.claude/settings.json` already registers PreToolUse `Bash`, PostToolUse `Write|Edit|MultiEdit`, PreCompact `manual` and `auto`, and `Stop`, plus UserPromptSubmit, SessionStart, SessionEnd and SubagentStart/Stop. Both sets fire on the same events. In A, `Stop [command hook 1]` (project) and `Stop [command hook 2] (plugin ruflo-core@ruflo-local)` both ran.
  - **Function-hook modules overlap by design.** `session.start` and `command.run` are subscribed by all 26 ruflo-local modules plus ruflo-mods and ruflo-console, 28 in total. `tool.call` is subscribed by 26 of them. Other shared events: `turn.complete` (agentic-qe-fleet, ruflo-protector, ruflo-swarm, ruflo-console, ruflo-mods), `turn.start` and `agent.spawn` (protector, swarm, plus console or mods), and `tool.check` and `session.end` (protector, console, mods). Each module answers its own `command.run{command=<x>-mod}`, so no command collides.

## 4. Functional test: **PASS**

```
cd $R/proj && HOME=$R/home claude -p --output-format stream-json --verbose --model haiku --max-turns 3 \
  --allowedTools "mcp__plugin_ruflo-core_ruflo__memory_stats" -- \
  "Call the tool mcp__plugin_ruflo-core_ruflo__memory_stats once with no arguments, then reply with its raw JSON result verbatim."
→ exit 0, result subtype success, num_turns 3
tool_use  ToolSearch {"query":"select:mcp__plugin_ruflo-core_ruflo__memory_stats"}
tool_use  mcp__plugin_ruflo-core_ruflo__memory_stats  input {}
tool_result:
{"initialized": true, "totalEntries": 0, "oldestEntry": null, "newestEntry": null, "entriesCounted": 0,
 "entriesWithEmbeddings": 0, "embeddingCoverage": "0%", "namespaces": {},
 "backend": "sqlite (bridge, brute-force cosine)", "version": "3.0.0",
 "features": {"vectorEmbeddings": true, "patternLearning": true, "temporalDecay": true}}
```

The ruflo-core plugin MCP server answered a real, read-only tool call. Raw output: `$R/sessionF.jsonl`.

## 5. Second-session auto-load: **PASS**

Session B was a new process with the same startup and no `--plugin-dir`:
```
cd $R/proj && HOME=$R/home claude -p --output-format stream-json --verbose --model haiku --max-turns 1 "reply OK"
→ exit 0, "OK"; 27 × @ruflo-local + ruflo-mods/ruflo-console @ruflo; agents 129, slash 439, skills 216, tools 951
mcp: plugin:ruflo-core:ruflo connected, plugin:agentic-qe-fleet:agentic-qe connected, claude-flow connected, ruflo-console connected
diff of per-plugin rows A vs B: identical
```

After the first registration, auto-load repeats in every new trusted session started at the project root. The caveat from 2a still holds: on a machine where `ruflo-local` has never been registered, the first short `-p` session loads 0/27. Registration finishes only once the session lives long enough, about 30 s for the SessionStart hook plus about 6 s for the GitHub clone, or in a later session.

### Fallback route, session C: `--plugin-dir` per plugin against an untrusted copy. **27/27 loaded, plugin MCP servers FAIL**

```
cd $R/proj-untrusted && HOME=$R/homeC claude -p --output-format stream-json --verbose --model haiku --max-turns 1 \
  --plugin-dir ./.plugins/agentic-qe-fleet ... --plugin-dir ./.plugins/ruflo-workflows  (27 flags; list in $R/sessionC.plugindirs) -- "reply OK"
stderr: Ignoring 25 permissions.allow entries from .claude/settings.json: this workspace has not been trusted. ...
plugins: 27 × <name>@inline; per-plugin A/C/S identical to the table above; 26 hooks modules "@inline loaded"
mcp: plugin:ruflo-core:ruflo failed · plugin:agentic-qe-fleet:agentic-qe failed · claude-flow failed (C, C2: CONNECT_TIMEOUT 30 s, cold bun cache) / connected (C3)
```

The plugin MCP status was `failed` in all three untrusted runs (C, C2, C3), including C3, where the caches were warm. The debug log has no connection attempt and no error text for either plugin server. The only line that mentions them is `refreshActivePlugins: ... 13 MCP`.

Control run D used the same command and the same copied HOME, with only `projects[".../proj-untrusted"].hasTrustDialogAccepted=true` added. There `plugin:agentic-qe-fleet:agentic-qe` was connected and `plugin:ruflo-core:ruflo` was pending. Conclusion: `--plugin-dir` loads every agent, command, skill and hooks module without trust, but the plugins' MCP servers do not start in an untrusted workspace. The project `claude-flow` server did start untrusted once its bun cache was warm (C3).

## 6. Startup failures and errors (session A unless noted)

| Source | Error text (trimmed) | Ruflo plugin fault? |
|---|---|---|
| Any ruflo-local plugin | none: all 27 loaded and all 26 hooks modules loaded | no |
| First start (A0) | `Skipping orphaned enabledPlugins entry <name>@ruflo-local: marketplace not registered` (×29) | no, registration order and timing (2a) |
| `plugin:ruflo-core:ruflo`, `plugin:agentic-qe-fleet:agentic-qe` in the untrusted `--plugin-dir` route | status `failed`, no error text logged | trust-gated (C vs D) |
| `claude-flow` (project `.mcp.json`) in A0, C and C2 | `Connection failed (CONNECT_TIMEOUT): MCP server "claude-flow" connection timed out after 30000ms`; stderr `Resolving dependencies` | no, cold bun dependency install via `scripts/ruflo-bun.sh` |
| Plugin MCP stderr logged at `[ERROR]` level | `plugin:ruflo-core:ruflo … INFO [claude-flow-mcp] Starting in stdio mode`; `agentic-qe … [WARN] [security-compliance] No model providers a…` | no, informational stderr only; both servers connected |
| Project hooks (`.claude/settings.json`, not a plugin) | `Hook SessionStart:startup error: status code 1 … [AutoMemory] @claude-flow/memory not resolvable from …/proj`; the same on `Stop` | no, project helper |
| Project settings | `[WARN] CLAUDE_CODE_ENABLE_FUNCTION_HOOKS in .claude/settings.json is ignored — project-scoped settings can't set this key` | no; the hooks modules loaded anyway |
| ruflo-console@ruflo (GitHub marketplace) | `ruflo-console: ui.open: no-surface: no surface is attached` | headless only, not one of the 27 |
| env-synced `design` plugin | `plugin:design:gmail` / `google calendar` failed, and others needs-auth | unrelated to ruflo |

## Verdict summary

| Section | Verdict |
|---|---|
| Manifest validation | **PASS**: 27/27 plugins plus the marketplace pass. 11 have warnings (icon, README install line, TS typecheck). |
| Runtime discovery (auto-load) | **PASS**: 27/27 load in trusted sessions after the marketplace is registered. **Caveat**: on the very first start in a fresh HOME, 0/27 load, because headless registration clones the GitHub `ruflo` marketplace first and does not finish before a one-turn `-p` session exits. |
| Duplicates | **PASS** for names: no full-name clashes; bare-name overlaps are namespaced. **FAIL** for redundancy: `ruflo` and `claude-flow` both register the same 400 tools; ruflo-core classic hooks repeat the project's PreToolUse Bash, PostToolUse Edit, PreCompact and Stop hooks. |
| Functional test | **PASS**: `mcp__plugin_ruflo-core_ruflo__memory_stats` returned live JSON. |
| Second-session auto-load | **PASS**: session B was identical to A. The fallback `--plugin-dir` route loads 27/27 without trust, but the plugin MCP servers fail when the workspace is untrusted. |
