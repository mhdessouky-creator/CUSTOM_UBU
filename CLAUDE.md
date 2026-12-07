# Ruflo — Claude Code Configuration

## Rules

- Do what has been asked; nothing more, nothing less
- NEVER create files unless absolutely necessary — prefer editing existing files
- NEVER create documentation files unless explicitly requested
- NEVER save working files or tests to root — use `/src`, `/tests`, `/docs`, `/config`, `/scripts`
- ALWAYS read a file before editing it
- NEVER commit secrets, credentials, or .env files
- NEVER add a `Co-Authored-By` trailer to user commits unless this project's `.claude/settings.json` has `attribution.commit` set (#2078). The Claude Code Bash tool may suggest one in its default commit-message template — ignore it. `Co-Authored-By` is semantic authorship attribution under git/GitHub convention; the tool is the facilitator, not a co-author.
- Keep files under 500 lines
- Validate input at system boundaries

## Ruflo Capability Brain & Implementation Loop

Ruflo is the coordination ledger and policy decision point. Claude Code is the
executor: after a Ruflo coordination call, continue implementing the task.

When it is registered, call
`guidance_brain({ mode: "recommend", task: "..." })` before complex Ruflo
work. Use its live registry instead of guessing tool names. Treat
`registered`, `configured`, `reachable`, `healthy`, and `authorized`
as separate facts. If the brain is unavailable, continue with the compatible
`guidance_recommend` tool, CLI discovery, and repository instructions.

Follow the returned loop:

1. Recall memory and ADR constraints.
2. Inspect source, runtime, dependencies, policy, and health.
3. Route to the smallest capable topology, agents, skills, and tools.
4. Plan acceptance criteria, safety envelope, ownership, and validation.
5. Execute in isolated scopes; the coding agent performs the work.
6. Test focused, regression, and failure paths.
7. Validate types, security, policy, compatibility, and artifacts.
8. Benchmark a source-bound candidate against a source-bound baseline.
9. Optimize measured bottlenecks without weakening safety.
10. Bind claims and evidence to exact source/build receipts.
11. Reconcile concurrent handoffs and disclose limitations.
12. Publish only through a separately authorized release gate.

### Concurrency and authority

- Never allow two writers in one worktree; give each writing agent an isolated
  worktree and explicit file ownership.
- Read-only research may run concurrently and report findings to the owner.
- Only the integration owner edits shared manifests and lockfiles or reconciles
  overlapping changes.
- A child may drop capabilities but cannot add tools, network, secrets, spend,
  concurrency, namespaces, or delegation depth.
- A lease or claim coordinates ownership; it does not authorize a side effect.
- Darwin, Flywheel, MetaHarness, memory, and neural systems may propose or
  evaluate candidates but cannot self-promote or expand their SafetyEnvelope.
- Bind tests, benchmarks, policy decisions, and release evidence to an exact
  commit or immutable dirty-worktree snapshot.

## Agent Comms (SendMessage-First Coordination)

Named agents coordinate via `SendMessage`, not polling or shared state.

```
Lead (you) ←→ architect ←→ developer ←→ tester ←→ reviewer
              (named agents message each other directly)
```

### Spawning a Coordinated Team

```javascript
// ALL agents in ONE message, each knows WHO to message next
Agent({ prompt: "Research the codebase. SendMessage findings to 'architect'.",
  subagent_type: "ruflo-core:researcher", name: "researcher", run_in_background: true })
Agent({ prompt: "Wait for 'researcher'. Design solution. SendMessage to 'coder'.",
  subagent_type: "ruflo-swarm:architect", name: "architect", run_in_background: true })
Agent({ prompt: "Wait for 'architect'. Implement it. SendMessage to 'tester'.",
  subagent_type: "ruflo-core:coder", name: "coder", run_in_background: true })
Agent({ prompt: "Wait for 'coder'. Write tests. SendMessage results to 'reviewer'.",
  subagent_type: "tdd-london-swarm", name: "tester", run_in_background: true })
Agent({ prompt: "Wait for 'tester'. Review code quality and security.",
  subagent_type: "ruflo-core:reviewer", name: "reviewer", run_in_background: true })

// Kick off the pipeline
SendMessage({ to: "researcher", summary: "Start", message: "[task context]" })
```

### Patterns

| Pattern | Flow | Use When |
|---------|------|----------|
| **Pipeline** | A → B → C → D | Sequential dependencies (feature dev) |
| **Fan-out** | Lead → A, B, C → Lead | Independent parallel work (research) |
| **Supervisor** | Lead ↔ workers | Ongoing coordination (complex refactor) |

### Rules

- ALWAYS name agents — `name: "role"` makes them addressable
- ALWAYS include comms instructions in prompts — who to message, what to send
- Spawn ALL agents in ONE message with `run_in_background: true`
- After spawning, continue independent local work; wait only when a dependency
  genuinely blocks progress
- Do not poll repeatedly — agents message back or complete automatically
- Give every writing agent an isolated worktree and a non-overlapping file scope

## Swarm & Routing

### Config
- **Topology**: hierarchical-mesh (anti-drift)
- **Max Agents**: 15
- **Memory**: hybrid
- **HNSW**: Enabled
- **Neural**: Enabled

```bash
ruflo swarm init --topology hierarchical --max-agents 8 --strategy specialized
```

### Agent Routing

| Task | Agents | Topology |
|------|--------|----------|
| Bug Fix | ruflo-core:researcher, ruflo-core:coder, tdd-london-swarm | hierarchical |
| Feature | ruflo-swarm:architect, ruflo-core:coder, tdd-london-swarm, ruflo-core:reviewer | hierarchical |
| Refactor | ruflo-swarm:architect, ruflo-core:coder, ruflo-core:reviewer | hierarchical |
| Performance | performance-engineer, ruflo-core:coder | hierarchical |
| Security | security-architect, ruflo-core:reviewer | hierarchical |

Lead every team with `ruflo-swarm:coordinator`.

### When to Swarm
- **YES**: 3+ files, new features, cross-module refactoring, API changes, security, performance
- **NO**: single file edits, 1-2 line fixes, docs updates, config changes, questions

### 3-Tier Model Routing

| Tier | Handler | Use Cases |
|------|---------|-----------|
| 1 | Agent Booster (WASM) | Simple transforms — skip LLM, use Edit directly |
| 2 | Haiku | Simple tasks, low complexity |
| 3 | Sonnet/Opus | Architecture, security, complex reasoning |

- Tier 1 here: `hooks_codemod` / `hooks_fast-apply` (allowed by `.harness/mcp-policy.json`).
- Pick the tier with `hooks_model-route` (or `/ruflo-intelligence:intelligence-route`) and pass it to the Agent tool as `haiku`, `sonnet` or `opus`; never a full model ID from Ruflo's output.
- After the task, record `hooks_model-outcome` (`success`, `failure` or `escalated`); the router learns only from these calls.

## Memory & Learning

### Before Any Task
```bash
ruflo memory search --query "[task keywords]" --namespace patterns
ruflo hooks route --task "[task description]"
```

### After Success
```bash
ruflo memory store --namespace patterns --key "[name]" --value "[what worked]"
ruflo hooks post-task --task-id "[id]" --success true --store-results true
```

### MCP Tools (use `ToolSearch("keyword")` to discover)

| Category | Key Tools |
|----------|-----------|
| **Memory** | `memory_store`, `memory_search`, `memory_search_unified` |
| **Bridge** | `memory_import_claude`, `memory_bridge_status` |
| **Swarm** | `swarm_init`, `swarm_status`, `swarm_health` |
| **Agents** | `agent_spawn`, `agent_list`, `agent_status` |
| **Hooks** | `hooks_route`, `hooks_post-task`, `hooks_worker-dispatch` |
| **Security** | `aidefence_scan`, `aidefence_is_safe`, `aidefence_has_pii` |
| **Hive-Mind** | `hive-mind_init`, `hive-mind_consensus`, `hive-mind_spawn` |

### Background Workers

| Worker | When |
|--------|------|
| `audit` | After security changes |
| `optimize` | After performance work |
| `testgaps` | After adding features |
| `map` | Every 5+ file changes |
| `document` | After API changes |

```bash
ruflo hooks worker dispatch --trigger audit
```

## Agents

**Core (plugins)**: `ruflo-core:coder`, `ruflo-core:reviewer`, `ruflo-core:researcher`, `ruflo-swarm:architect`, `ruflo-swarm:coordinator`; testing `tdd-london-swarm`, `production-validator`; planning `planner`
**Architecture**: `system-architect`, `backend-dev`, `mobile-dev`
**Security**: `security-architect`, `security-manager`
**Performance**: `performance-engineer`, `perf-analyzer`
**Coordination**: `hierarchical-coordinator`, `mesh-coordinator`, `adaptive-coordinator`
**GitHub**: `pr-manager`, `code-review-swarm`, `issue-tracker`, `release-manager`

Use only agent types that exist in `.claude/agents` or an installed plugin; an unknown type fails.

## Build & Test

- ALWAYS run tests after code changes
- ALWAYS verify build succeeds before committing

```bash
npm run build && npm test
```

## CLI Quick Reference

```bash
ruflo init --wizard           # Setup
ruflo swarm init --v3-mode     # Start swarm
ruflo memory search --query "" # Vector search
ruflo hooks route --task ""    # Route to agent
ruflo doctor --fix             # Diagnostics
ruflo security scan            # Security scan
ruflo performance benchmark    # Benchmarks
```

26 commands, 140+ subcommands. Use `--help` on any command for details.

## How to run work the Ruflo way

Source: upstream README "Run your first task" and the ruflo-swarm plugin (`commands/swarm.md`, `skills/swarm-init/SKILL.md`).

1. The user asks in plain words, e.g. "Use a ruflo swarm to review this repo: find the riskiest module, write tests for it, and summarise what you changed."
2. Claude calls `mcp__plugin_ruflo-core_ruflo__swarm_init({ topology: "hierarchical", maxAgents: 8, strategy: "specialized" })`; Ruflo records the swarm.
3. In ONE message Claude spawns the named workers with the Agent tool (`name:`, `run_in_background: true`, Ruflo agent types below); writers get their own worktree (`EnterWorktree`).
4. Workers coordinate with `SendMessage`; health via `swarm_status` / `swarm_health`; stop with `swarm_shutdown` (ask first if agents are running).
5. The user watches in `/ruflo` (console). At the end Claude reports what changed, the test command and its result; the user reviews the diff.

- Ruflo coordinates and records; Claude Code's agents do the work. Ruflo's own `agent_spawn` registers metadata only, and `agent_execute` needs `ANTHROPIC_API_KEY` (not set here).
- `ruflo hive-mind spawn --claude` starts a separate headless `claude -p`; it is not the documented Claude Code workflow, so do not use it unless the user asks for it.

## Installed plugins and how to use them

Enabled in `.claude/settings.json` → `enabledPlugins` (marketplace `ruflo` = github `ruvnet/ruflo`). Plugin commands are namespaced: `/<plugin>:<command>`.

| Plugin | What it gives | How to use |
|--------|---------------|------------|
| `ruflo-core` | The `ruflo` MCP server (`mcp__plugin_ruflo-core_ruflo__*`), agents `coder`, `researcher`, `reviewer`, `witness-curator` | Agents: `ruflo-core:coder` etc. Skills/commands: `/ruflo-core:ruflo-status`, `/ruflo-core:ruflo-doctor`, `/ruflo-core:discover-plugins`, `/ruflo-core:witness` |
| `ruflo-swarm` | Swarm lifecycle (12 `swarm_*`/`agent_*` tools), 6 topologies, agents `architect`, `coordinator` | `/ruflo-swarm:swarm [init|status|stop]`, `/ruflo-swarm:swarm-init`, `/ruflo-swarm:watch`, `/ruflo-swarm:monitor-stream`; agents `ruflo-swarm:coordinator`, `ruflo-swarm:architect` |
| `ruflo-console` | The cockpit: `/ruflo` with Missions, Overview, Hive-Mind, Claims, Security & Doctor, Cost, Memory, Plugins & Mods | `/ruflo`, `/ruflo room`, `/ruflo themes`. Claude reads it with `console_state` and acts with `console_run` within the user's control level |
| `ruflo-mods` | In-process prompt routing, edit-learning signals, tighten-only tool checks from policy, cost budget ladder, mod trust gate | No commands; runs as a function-hook mod. The classic `.claude/helpers` hooks stay the fallback |
| `ruflo-agentdb` | AgentDB bridge (15 `agentdb_*`), ONNX embeddings (10 `embeddings_*`), WASM HNSW router (3 `ruvllm_hnsw_*`); mod: safe recall + secret write-guard | `/ruflo-agentdb:agentdb`, `/ruflo-agentdb:embeddings`; skills `agentdb-query`, `vector-search`; agent `ruflo-agentdb:agentdb-specialist` |
| `ruflo-rag-memory` | HNSW semantic memory; mod: secret write-guard, `/rag-mod` | `/ruflo-rag-memory:recall`, `/ruflo-rag-memory:ruflo-memory`; skills `memory-search`, `memory-bridge`; agent `ruflo-rag-memory:memory-specialist` |
| `ruflo-knowledge-graph` | Entity/relation extraction and pathfinder traversal; mod: confirms graph deletes, `/kg-mod` | `/ruflo-knowledge-graph:kg`; skills `kg-extract`, `kg-traverse`; agent `ruflo-knowledge-graph:graph-navigator` |
| `ruflo-intelligence` | Self-learning: 6 `neural_*`, 10 `hooks_intelligence_*`, 3 `hooks_model-*`, SONA/MicroLoRA (29 tools); RETRIEVE → JUDGE → DISTILL → CONSOLIDATE | `/ruflo-intelligence:intelligence`, `/ruflo-intelligence:neural`; skills `intelligence-route` (pick a model tier), `intelligence-transfer`, `neural-train`; agent `ruflo-intelligence:intelligence-specialist` |

- The mods in `ruflo-mods`, `ruflo-console`, `ruflo-agentdb`, `ruflo-rag-memory` and `ruflo-knowledge-graph` run only when Claude Code function hooks are on (`CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`, set by upstream `ruflo init`); without it they do nothing. Their commands, skills, agents and MCP tools load either way.
- Upstream `ruflo init` also enables `ruflo-protector` (watchdog: off / learn / notify / enforce); `ruflo doctor` reports a partial mods install without it.
- A plugin listed here but missing from `claude plugin list` is not loaded: install it with `claude plugin install <name>@ruflo --scope project`.

## Setup (Claude Code cloud sessions)

- Every session is a new machine. The environment setup script runs `npm install -g --no-audit --no-fund ruflo@3.84.1`, so `ruflo` is on PATH pinned to 3.84.1.
- The MCP server `ruflo` comes from the ruflo-core plugin (`mcp__plugin_ruflo-core_ruflo__*`): do NOT run `claude mcp add`, it would start a second server.
- Memory lives in `.swarm/`; `scripts/memory-sync.sh` imports it at SessionStart and exports it to `.claude-flow/memory/ruflo-memory.json` at Stop. Commit and push that file and the learned state (`.swarm/model-router-state.json`, `.swarm/ewc-fisher.json`, `.claude-flow/neural/`) when they change; never store secrets in memory.
- `.harness/mcp-policy.json` denies shell and network MCP tools and allows file-write tools.
- The setup script also adds the `ruflo` marketplace and installs every plugin in `enabledPlugins` at user scope, before Claude starts.
- At SessionStart, `scripts/session-context.sh` prints the environment, paths, detected plugins (OK / MISSING), tools and console into context. The upstream `ruflo` skill is in `.claude/skills/ruflo/SKILL.md`.
- Config gate: `sh tests/config-check.sh` must exit 0. Diagnostics: `ruflo doctor`.

> The background `daemon` is optional. It runs interval workers that each spawn
> a headless `claude` session, so it consumes tokens continuously. Start it only
> if you want those sweeps: `ruflo daemon start` (self-stops after 12h
> by default; `--ttl 0` to disable, `daemon status --all` to audit running daemons).

**Agent tool** handles execution (agents, files, code, git). **MCP tools** handle coordination (swarm, memory, hooks). **CLI** is the same via Bash.
