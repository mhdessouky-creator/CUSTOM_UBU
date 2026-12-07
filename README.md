# Claude Code Workshop

Claude Code project with the full Ruflo CLI install (`ruflo@3.84.1`, pinned).

## Layout

| Path | What |
|---|---|
| `src/` | Source code |
| `tests/` | Tests |
| `docs/` | Documentation |
| `config/` | Configuration |
| `scripts/` | Scripts |
| `CLAUDE.md` | Instructions Claude follows in this repo |
| `.claude/` | Settings, hooks, 89 agents, 40 skills, 21 commands, helpers |
| `.claude-flow/` | Ruflo runtime config (`config.yaml`); data, logs and sessions are gitignored |
| `.harness/mcp-policy.json` | MCP governance policy (default-deny) |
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
ruflo
/CLAUDE.md

Preview

Code

Blame
Claude Code Configuration - Ruflo V3
Public release train: @claude-flow/cli, claude-flow, and ruflo. Use package manifests and the registry as version truth; do not copy stale version or capability counts into agent guidance.

Behavioral Rules (Always Enforced)
Do what has been asked; nothing more, nothing less
NEVER create files unless they're absolutely necessary for achieving your goal
ALWAYS prefer editing an existing file to creating a new one
NEVER proactively create documentation files (*.md) or README files unless explicitly requested
NEVER save working files, text/mds, or tests to the root folder
Never continuously check status after spawning a swarm — wait for results
ALWAYS read a file before editing it
NEVER commit secrets, credentials, or .env files
Capability Brain and Governed Implementation
Ruflo is the coordination ledger and policy decision point. Claude Code executes code, tests, commands, and file changes. A Ruflo coordination call records work; it does not perform the implementation.

When registered, call guidance_brain({ mode: "recommend", task: "..." }) before complex Ruflo work. Use its live registry rather than guessing tool names. Treat registered, configured, reachable, healthy, and authorized as separate facts. If unavailable, continue with compatible guidance tools, CLI discovery, and these repository instructions.

Use this loop: recall → inspect → route → plan → execute → test → validate → benchmark → optimize → receipt → handoff → separately authorized publish.

File Organization
NEVER save to root folder — use the directories below
Use /src for source code files
Use /tests for test files
Use /docs for documentation and markdown files
Use /config for configuration files
Use /scripts for utility scripts
Use /examples for example code
Project Architecture
Follow Domain-Driven Design with bounded contexts
Keep files under 500 lines
Use typed interfaces for all public APIs
Prefer TDD London School (mock-first) for new code
Use event sourcing for state changes
Ensure input validation at system boundaries
Key Packages
Package	Path	Purpose
@claude-flow/cli	v3/@claude-flow/cli/	CLI entry point (26 commands)
@claude-flow/codex	v3/@claude-flow/codex/	Dual-mode Claude + Codex collaboration
@claude-flow/guidance	v3/@claude-flow/guidance/	Governance control plane
@claude-flow/hooks	v3/@claude-flow/hooks/	17 hooks + 12 workers
@claude-flow/memory	v3/@claude-flow/memory/	AgentDB + HNSW search
@claude-flow/security	v3/@claude-flow/security/	Input validation, CVE remediation
Concurrent Automated Development
Parallelize independent research, tests, reviews, and non-overlapping implementation.
Never allow two writers in one worktree. Give every writing agent an isolated worktree and explicit file ownership.
Read-only agents may share a checkout; writing agents may not.
Only the integration owner edits shared manifests and lockfiles or reconciles overlapping changes.
Continue independent local work after spawning agents; wait only when a real dependency blocks progress. Do not repeatedly poll.
A lease or work claim coordinates ownership; it never grants authority.
Bind tests, benchmarks, policy decisions, and handoffs to an exact clean commit or immutable dirty-worktree snapshot.
Darwin, Flywheel, MetaHarness, memory, and neural systems may propose and evaluate candidates, but cannot self-promote or expand tools, network, secrets, spend, concurrency, or release authority.
Swarm Orchestration
MUST initialize the swarm using MCP tools when starting complex tasks
MUST spawn concurrent agents using Claude Code's Task tool
Never use MCP tools alone for execution — Task tool agents do the actual work
MCP + Task Tool in SAME Message
MUST call MCP tools AND Task tool in ONE message for complex work
Always call MCP first, then IMMEDIATELY call Task tool to spawn agents
3-Tier Model Routing (ADR-026, ADR-143)
Tier	Handler	Latency	Cost	Use Cases
1	Deterministic codemod	~1ms	$0	Structural transforms with no LLM: var-to-const, remove-console, add-logging
2	Haiku	~500ms	$0.0002	Simple tasks, low complexity (<30%)
3	Sonnet/Opus	2-5s	$0.003-0.015	Complex reasoning, architecture, security (>30%)
Always check for [CODEMOD_AVAILABLE] or [TASK_MODEL_RECOMMENDATION] before spawning agents
When you see [CODEMOD_AVAILABLE], call the hooks_codemod MCP tool (intent + file) — it applies the transform deterministically via the TypeScript compiler at $0, no LLM. Deterministic intents only: var-to-const, remove-console, add-logging
add-types, add-error-handling, async-await need judgement and route to a model (Tier 2/3) — they are not $0 codemods (see ADR-143)
Agent Booster (agent-booster) is a fast-apply merge engine for arbitrary LLM-produced edit snippets, not an intent-transform engine — it is not the Tier-1 path
Swarm Configuration & Anti-Drift
Anti-Drift Coding Swarm (PREFERRED DEFAULT)
ALWAYS use hierarchical topology for coding swarms
Keep maxAgents at 6-8 for tight coordination
Use specialized strategy for clear role boundaries
Use raft consensus for hive-mind (leader maintains authoritative state)
Run frequent checkpoints via post-task hooks
Keep shared memory namespace for all agents
Keep task cycles short with verification gates
mcp__ruv-swarm__swarm_init({
  topology: "hierarchical",
  maxAgents: 8,
  strategy: "specialized"
})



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
  subagent_type: "researcher", name: "researcher", run_in_background: true })
Agent({ prompt: "Wait for 'researcher'. Design solution. SendMessage to 'coder'.",
  subagent_type: "system-architect", name: "architect", run_in_background: true })
Agent({ prompt: "Wait for 'architect'. Implement it. SendMessage to 'tester'.",
  subagent_type: "coder", name: "coder", run_in_background: true })
Agent({ prompt: "Wait for 'coder'. Write tests. SendMessage results to 'reviewer'.",
  subagent_type: "tester", name: "tester", run_in_background: true })
Agent({ prompt: "Wait for 'tester'. Review code quality and security.",
  subagent_type: "reviewer", name: "reviewer", run_in_background: true })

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
npx @claude-flow/cli@3.80.1 swarm init --topology hierarchical --max-agents 8 --strategy specialized
```

### Agent Routing

| Task | Agents | Topology |
|------|--------|----------|
| Bug Fix | researcher, coder, tester | hierarchical |
| Feature | architect, coder, tester, reviewer | hierarchical |
| Refactor | architect, coder, reviewer | hierarchical |
| Performance | perf-engineer, coder | hierarchical |
| Security | security-architect, auditor | hierarchical |

### When to Swarm
- **YES**: 3+ files, new features, cross-module refactoring, API changes, security, performance
- **NO**: single file edits, 1-2 line fixes, docs updates, config changes, questions

### 3-Tier Model Routing

| Tier | Handler | Use Cases |
|------|---------|-----------|
| 1 | Agent Booster (WASM) | Simple transforms — skip LLM, use Edit directly |
| 2 | Haiku | Simple tasks, low complexity |
| 3 | Sonnet/Opus | Architecture, security, complex reasoning |

## Memory & Learning

### Before Any Task
```bash
npx @claude-flow/cli@3.80.1 memory search --query "[task keywords]" --namespace patterns
npx @claude-flow/cli@3.80.1 hooks route --task "[task description]"
```

### After Success
```bash
npx @claude-flow/cli@3.80.1 memory store --namespace patterns --key "[name]" --value "[what worked]"
npx @claude-flow/cli@3.80.1 hooks post-task --task-id "[id]" --success true --store-results true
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
npx @claude-flow/cli@3.80.1 hooks worker dispatch --trigger audit
```

## Agents

**Core**: `coder`, `reviewer`, `tester`, `planner`, `researcher`
**Architecture**: `system-architect`, `backend-dev`, `mobile-dev`
**Security**: `security-architect`, `security-auditor`
**Performance**: `performance-engineer`, `perf-analyzer`
**Coordination**: `hierarchical-coordinator`, `mesh-coordinator`, `adaptive-coordinator`
**GitHub**: `pr-manager`, `code-review-swarm`, `issue-tracker`, `release-manager`

Any string works as a custom agent type.

## Build & Test

- ALWAYS run tests after code changes
- ALWAYS verify build succeeds before committing

```bash
npm run build && npm test
```

## CLI Quick Reference

```bash
npx @claude-flow/cli@3.80.1 init --wizard           # Setup
npx @claude-flow/cli@3.80.1 swarm init --v3-mode     # Start swarm
npx @claude-flow/cli@3.80.1 memory search --query "" # Vector search
npx @claude-flow/cli@3.80.1 hooks route --task ""    # Route to agent
npx @claude-flow/cli@3.80.1 doctor --fix             # Diagnostics
npx @claude-flow/cli@3.80.1 security scan            # Security scan
npx @claude-flow/cli@3.80.1 performance benchmark    # Benchmarks
```

26 commands, 140+ subcommands. Use `--help` on any command for details.

## Setup

```bash
claude mcp add claude-flow -- npx -y ruflo@3.80.1 mcp start
npx ruflo@3.80.1 doctor --fix
```

> The background `daemon` is optional. It runs interval workers that each spawn
> a headless `claude` session, so it consumes tokens continuously. Start it only
> if you want those sweeps: `npx ruflo@3.80.1 daemon start` (self-stops after 12h
> by default; `--ttl 0` to disable, `daemon status --all` to audit running daemons).

**Agent tool** handles execution (agents, files, code, git). **MCP tools** handle coordination (swarm, memory, hooks). **CLI** is the same via Bash.


## MCP policy

`.harness/mcp-policy.json` is Ruflo's own policy (policyVersion 2), with `approvedServers: ["ruflo"]`. `RUFLO_MCP_ENFORCE_POLICY=1` in `.claude/settings.json` turns it on: MCP tools that run shell or network (`terminal_execute`, `http_fetch`, `github_*`, `browser_*`) are denied. File writes are allowed (`allowFileWrite: true`) so Tier-1 routing can use `hooks_codemod`; this also allows `hooks_fast-apply`, since the policy has no per-tool switch. Memory, swarm, hooks and agent tools are not affected. Claude Code's own Bash, Edit and Write tools follow `.claude/settings.json`, not this policy.

## Model routing

`ruflo hooks model-route --task "..."` returns a tier: `haiku`, `sonnet` or `opus`. Pass the alias to the Agent tool; Claude Code maps it to the current model. Do not use full model IDs from Ruflo: 3.84.1 hardcodes older ones for its direct-API path (`agent_execute`), which needs `ANTHROPIC_API_KEY`.

## Memory

`ruflo-rag-memory` gives semantic store/search/recall over AgentDB (`/recall`, `/memory-search`, `/memory-bridge`) and refuses to store secrets.

- **Embeddings** come with the global `ruflo@3.84.1` install: local ONNX model `Xenova/all-MiniLM-L6-v2`, 384 dimensions. No extra package.
- **Storage** is `.swarm/` (AgentDB SQLite), gitignored: binary database files and WAL files change on every read and do not merge.
- **Across sessions**, `scripts/memory-sync.sh` carries memory through `.claude-flow/memory/ruflo-memory.json`, which is committed. The SessionStart hook imports it (merge, skips duplicates; embeddings are rebuilt on import), and the Stop hook exports it. The file only changes when memory content changes. Commit and push it, or it is lost with the session.
- **Ruflo skill** (`npx skills add ruvnet/ruflo --skill ruflo`) is not installed: it copies the whole Ruflo repo (193 MB) and its `SKILL.md` (v3.31.0) points to `mcp__claude-flow__*` tools and `ruflo init`, which do not match this setup. `CLAUDE.md` covers the same ground.
