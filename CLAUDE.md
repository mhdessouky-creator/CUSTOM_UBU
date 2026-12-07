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
- **Topology**: hierarchical (prevents drift via central coordination)
- **Max Agents**: 8 (smaller team = less drift)
- **Strategy**: specialized (clear roles, no overlap)
- **Consensus**: raft (leader maintains authoritative state)
- **Memory**: hybrid
- **HNSW**: Enabled
- **Neural**: Enabled

```bash
ruflo swarm init --topology hierarchical --max-agents 8 --strategy specialized
```

### Agent Routing

| Code | Task | Agents | Topology |
|------|------|--------|----------|
| 1 | Bug Fix | ruflo-swarm:coordinator, ruflo-core:researcher, ruflo-core:coder, tdd-london-swarm | hierarchical/specialized |
| 3 | Feature | ruflo-swarm:coordinator, ruflo-swarm:architect, ruflo-core:coder, tdd-london-swarm, ruflo-core:reviewer | hierarchical/specialized |
| 5 | Refactor | ruflo-swarm:coordinator, ruflo-swarm:architect, ruflo-core:coder, ruflo-core:reviewer | hierarchical/specialized |
| 7 | Performance | ruflo-swarm:coordinator, performance-engineer, ruflo-core:coder | hierarchical/specialized |
| 9 | Security | ruflo-swarm:coordinator, security-architect, ruflo-core:reviewer | hierarchical/specialized |
| 11 | Memory | ruflo-swarm:coordinator, swarm-memory-manager, performance-engineer | hierarchical/specialized |
| 13 | Docs | ruflo-core:researcher, api-docs | mesh/balanced |

- Coding swarms: hierarchical, 6-8 agents, specialized roles, short task cycles with a verification gate.
- Call the MCP coordination tool and spawn the Agent-tool workers in the same message; MCP coordinates, agents do the work.

### When to Swarm
- **YES**: 3+ files, new features, cross-module refactoring, API changes, security, performance
- **NO**: single file edits, 1-2 line fixes, docs updates, config changes, questions

### 3-Tier Model Routing

| Tier | Handler | Use Cases |
|------|---------|-----------|
| 1 | Deterministic codemod (`hooks_codemod`) | Structural transforms with no LLM: `var-to-const`, `remove-console`, `add-logging` |
| 2 | Haiku | Simple tasks, low complexity |
| 3 | Sonnet/Opus | Architecture, security, complex reasoning |

- Tier 1 is allowed: `.harness/mcp-policy.json` sets `allowFileWrite: true` so `hooks_codemod` (and `hooks_fast-apply`) can write project files. Shell and network MCP tools stay denied.
- Agent Booster is a fast-apply merge engine, not the Tier-1 path (ADR-143).
- Before spawning an agent for a non-trivial task, get a tier with `hooks_model-route` (or the `/ruflo-intelligence:intelligence-route` skill, only once the ruflo-intelligence plugin is installed) and pass that `model` to the Agent tool.
- After the task, record the result with `hooks_model-outcome` (`success`, `failure` or `escalated`). The router learns only from these calls.

- `ruflo hooks model-route --task "..."` picks the tier. Pass it to the Agent tool as the alias `haiku`, `sonnet` or `opus`; Claude Code maps aliases to the current models (Haiku 5.5, Sonnet 5.5, Opus 5.5).
- Never pass a full model ID taken from Ruflo's output: ruflo 3.84.1 hardcodes older IDs (`claude-sonnet-5`, `claude-haiku-4-5-20251001`, `claude-opus-4-8`) for its direct-API path (`agent_execute`), which needs `ANTHROPIC_API_KEY` and is not used here.

## Memory & Learning

### Persistence across cloud sessions
- Memory lives in `.swarm/` (gitignored). `scripts/memory-sync.sh` keeps it in `.claude-flow/memory/ruflo-memory.json`: imported at SessionStart, exported by the Stop hook.
- When `.claude-flow/memory/ruflo-memory.json` has changed, commit and push it with the rest of the work. Uncommitted memory is lost when the session ends.
- Never store secrets in memory: the file is committed (ruflo-rag-memory also refuses them).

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

The server is `ruflo` from the ruflo-core plugin: tool names are `mcp__plugin_ruflo-core_ruflo__<tool>`. Shell and network tools are denied by `.harness/mcp-policy.json`; file-write tools are allowed.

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

**Core (plugin)**: `ruflo-core:coder`, `ruflo-core:reviewer`, `ruflo-core:researcher`, `ruflo-swarm:architect`, `ruflo-swarm:coordinator`; testing: `tdd-london-swarm`, `production-validator`; planning: `planner`
**Architecture**: `system-architect`, `backend-dev`, `mobile-dev`
**Security**: `security-architect`, `security-architect-aidefence`, `security-manager`
**Performance**: `performance-engineer`, `perf-analyzer`
**Coordination**: `hierarchical-coordinator`, `mesh-coordinator`, `adaptive-coordinator`
**GitHub**: `pr-manager`, `code-review-swarm`, `issue-tracker`, `release-manager`

Use only agent names that exist in `.claude/agents` or an enabled plugin; an unknown name fails.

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

## Setup (Claude Code cloud sessions)

- The environment setup script runs `npm install -g --no-audit --no-fund ruflo@3.84.1`, so `ruflo` is on PATH pinned to 3.84.1.
- A plugin in `enabledPlugins` (`.claude/settings.json`) loads only if it is also installed. Check with `claude plugin list`; install a missing one with `claude plugin install <name>@ruflo --scope project`. The MCP server `ruflo` comes from ruflo-core: do NOT run `claude mcp add`, it would start a second server.
- Hooks, memory import/export and learned state (`.swarm/model-router-state.json`, `.swarm/ewc-fisher.json`, `.claude-flow/neural/`) need no manual step. Commit and push them when they change.
- The daemon auto-starts with AI workers off, so it spends no tokens. Check whether it is running with `ruflo daemon status`.
- Diagnostics: `ruflo doctor`.

**Agent tool** handles execution (agents, files, code, git). **MCP tools** handle coordination (swarm, memory, hooks). **CLI** is the same via Bash.
