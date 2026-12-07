# Agent catalog baseline (.claude/agents)

Scope: every regular file under `/home/user/SOKKARY-Engine/.claude/agents/` (recursive). Read-only inventory; no agent file was modified.

## 1. Commands and diff check

```
git -C /home/user/SOKKARY-Engine log -1 --format=%H d965c5199b869ae88d4d173c43f2cf5be7527a8f -- .claude/agents
  -> d0be272c1dfff4bd77965d56d61d03ea40be7ae3  (last commit touching .claude/agents at or before d965c51)
git -C /home/user/SOKKARY-Engine merge-base --is-ancestor d965c51 HEAD  -> ancestor: yes
git -C /home/user/SOKKARY-Engine diff --stat d965c51 HEAD -- .claude/agents  -> (empty)
find /home/user/SOKKARY-Engine/.claude/agents -type f | wc -l  -> 60
find /home/user/SOKKARY-Engine/.claude/agents -name '.*'  -> only '.' (no hidden files)
```

Diff result: `.claude/agents` at HEAD is identical to d965c51 (empty diff stat). Tip d965c51 is an ancestor of HEAD.

Frontmatter fields were parsed with a script over each file's leading `---` block; tools were also read from body-level `allowed_tools` / `restricted_tools` blocks, and MCP prefixes were counted across the whole file.

## 2. Per-file inventory (60 rows)

| # | Path | name | type | model | tools | MCP prefixes referenced (count) |
|---|---|---|---|---|---|---|
| 1 | `analysis/analyze-code-quality.md` | `code-analyzer` | analysis | - | body allowed_tools: Read, Grep, Glob, WebSearch; restricted: Write, Edit, MultiEdit, Bash, Task | none |
| 2 | `analysis/code-analyzer.md` | `analyst` | code-analyzer | - | none declared | none |
| 3 | `architecture/arch-system-design.md` | `system-architect` | architecture | - | body allowed_tools: Read, Write, Grep, Glob, WebSearch; restricted: Edit, MultiEdit, Bash, Task | none |
| 4 | `browser/browser-agent.yaml` | `browser-agent` | - | sonnet | browser/* tool list in YAML (not mcp__-prefixed) | none |
| 5 | `consensus/byzantine-coordinator.md` | `byzantine-coordinator` | coordinator | - | none declared | none |
| 6 | `consensus/crdt-synchronizer.md` | `crdt-synchronizer` | synchronizer | - | none declared | none |
| 7 | `consensus/gossip-coordinator.md` | `gossip-coordinator` | coordinator | - | none declared | none |
| 8 | `consensus/performance-benchmarker.md` | `performance-benchmarker` | analyst | - | none declared | none |
| 9 | `consensus/quorum-manager.md` | `quorum-manager` | coordinator | - | none declared | none |
| 10 | `consensus/raft-manager.md` | `raft-manager` | coordinator | - | none declared | none |
| 11 | `consensus/security-manager.md` | `security-manager` | security | - | none declared | none |
| 12 | `core/planner.md` | `planner` | coordinator | - | none declared | none |
| 13 | `custom/test-long-runner.md` | `test-long-runner` | - | - | none declared | none |
| 14 | `data/data-ml-model.md` | `ml-developer` | data | - | body allowed_tools: Read, Write, Edit, MultiEdit, Bash, NotebookRead, NotebookEdit; restricted: Task, WebSearch | none |
| 15 | `development/dev-backend-api.md` | `backend-dev` | development | - | body allowed_tools: Read, Write, Edit, MultiEdit, Bash, Grep, Glob, Task; restricted: WebSearch | none |
| 16 | `devops/ops-cicd-github.md` | `cicd-engineer` | devops | - | body allowed_tools: Read, Write, Edit, MultiEdit, Bash, Grep, Glob; restricted: WebSearch, Task | none |
| 17 | `documentation/docs-api-openapi.md` | `api-docs` | documentation | - | body allowed_tools: Read, Write, Edit, MultiEdit, Grep, Glob; restricted: Bash, Task, WebSearch | none |
| 18 | `github/code-review-swarm.md` | `code-review-swarm` | development | - | Bash, Read, Write, TodoWrite + 6 mcp__ tools (full list in file) | `mcp__plugin_ruflo-core_ruflo__` ×6 |
| 19 | `github/github-modes.md` | `github-modes` | development | - | mcp__plugin_ruflo-core_ruflo__swarm_init, mcp__plugin_ruflo-core_ruflo__agent_spawn, mcp__plugin_ruflo-core_ruflo__coordination_orchestrate, Bash, TodoWrite, Read, Write | `mcp__plugin_ruflo-core_ruflo__` ×8 |
| 20 | `github/issue-tracker.md` | `issue-tracker` | development | - | Bash, TodoWrite, Read, Write + 7 mcp__ tools (full list in file) | `mcp__github__` ×11; `mcp__plugin_ruflo-core_ruflo__` ×20 |
| 21 | `github/pr-manager.md` | `pr-manager` | development | - | Bash, Read, Write, Edit, Glob, Grep, LS, TodoWrite + 11 mcp__ tools (full list in file) | `mcp__github__` ×6; `mcp__plugin_ruflo-core_ruflo__` ×21 |
| 22 | `github/release-manager.md` | `release-manager` | development | - | Bash, Read, Write, Edit, TodoWrite, TodoRead, Task, WebFetch + 12 mcp__ tools (full list in file) | `mcp__github__` ×9; `mcp__plugin_ruflo-core_ruflo__` ×22 |
| 23 | `github/repo-architect.md` | `repo-architect` | architecture | - | Bash, Read, Write, Edit, LS, Glob, TodoWrite, TodoRead, Task, WebFetch + 9 mcp__ tools (full list in file) | `mcp__github__` ×11; `mcp__plugin_ruflo-core_ruflo__` ×17 |
| 24 | `github/sync-coordinator.md` | `sync-coordinator` | coordination | - | TodoWrite, TodoRead, Bash, Read, Write, Edit, MultiEdit + 12 mcp__ tools (full list in file) | `mcp__github__` ×14; `mcp__plugin_ruflo-core_ruflo__` ×43 |
| 25 | `optimization/benchmark-suite.md` | `Benchmark Suite` | agent | - | none declared | none |
| 26 | `optimization/load-balancer.md` | `Load Balancing Coordinator` | agent | - | none declared | none |
| 27 | `optimization/performance-monitor.md` | `Performance Monitor` | agent | - | none declared | none |
| 28 | `optimization/resource-allocator.md` | `Resource Allocator` | agent | - | none declared | none |
| 29 | `optimization/topology-optimizer.md` | `Topology Optimizer` | agent | - | none declared | none |
| 30 | `sona/sona-learning-optimizer.md` | `sona-learning-optimizer` | adaptive-learning | - | none declared | none |
| 31 | `sparc/architecture.md` | `architecture` | architect | - | none declared | none |
| 32 | `sparc/pseudocode.md` | `pseudocode` | architect | - | none declared | none |
| 33 | `sparc/refinement.md` | `refinement` | developer | - | none declared | none |
| 34 | `sparc/specification.md` | `specification` | analyst | - | none declared | none |
| 35 | `specialized/spec-mobile-react-native.md` | `mobile-dev` | specialized | - | body allowed_tools: Read, Write, Edit, MultiEdit, Bash, Grep, Glob; restricted: WebSearch, Task | none |
| 36 | `swarm/adaptive-coordinator.md` | `adaptive-coordinator` | coordinator | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×21 |
| 37 | `swarm/hierarchical-coordinator.md` | `hierarchical-coordinator` | coordinator | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×22 |
| 38 | `swarm/mesh-coordinator.md` | `mesh-coordinator` | coordinator | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×17 |
| 39 | `templates/automation-smart-agent.md` | `smart-agent` | automation | - | none declared | none |
| 40 | `templates/base-template-generator.md` | `base-template-generator` | - | - | none declared | none |
| 41 | `templates/coordinator-swarm-init.md` | `swarm-init` | coordination | - | none declared | none |
| 42 | `templates/implementer-sparc-coder.md` | `sparc-coder` | development | - | none declared | none |
| 43 | `templates/memory-coordinator.md` | `memory-coordinator` | coordination | - | none declared | none |
| 44 | `templates/orchestrator-task.md` | `task-orchestrator` | orchestration | - | none declared | none |
| 45 | `templates/performance-analyzer.md` | `perf-analyzer` | analysis | - | none declared | none |
| 46 | `templates/sparc-coordinator.md` | `sparc-coord` | coordination | - | none declared | none |
| 47 | `testing/production-validator.md` | `production-validator` | validator | - | none declared | none |
| 48 | `testing/tdd-london-swarm.md` | `tdd-london-swarm` | tester | - | none declared | none |
| 49 | `v3/aidefence-guardian.md` | `aidefence-guardian` | security | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×3 |
| 50 | `v3/claims-authorizer.md` | `claims-authorizer` | security | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×4 |
| 51 | `v3/collective-intelligence-coordinator.md` | `collective-intelligence-coordinator` | coordinator | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×30 |
| 52 | `v3/ddd-domain-expert.md` | `ddd-domain-expert` | architect | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×5 |
| 53 | `v3/injection-analyst.md` | `injection-analyst` | security | - | none declared | none |
| 54 | `v3/performance-engineer.md` | `performance-engineer` | optimization | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×9 |
| 55 | `v3/pii-detector.md` | `pii-detector` | security | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×1 |
| 56 | `v3/reasoningbank-learner.md` | `reasoningbank-learner` | specialist | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×4 |
| 57 | `v3/security-architect-aidefence.md` | `security-architect-aidefence` | security | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×3 |
| 58 | `v3/security-architect.md` | `security-architect` | security | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×2 |
| 59 | `v3/swarm-memory-manager.md` | `swarm-memory-manager` | coordinator | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×20 |
| 60 | `v3/v3-integration-architect.md` | `v3-integration-architect` | architect | - | none declared | `mcp__plugin_ruflo-core_ruflo__` ×2 |

## 3. Totals

- Files: **60** (`find -type f` = 60; table rows = 60; acceptance test passes).
- Distinct `name` values: **60**.
- Duplicate names: **none** (every name is unique).
- Files with no `type`: 3 (`browser/browser-agent.yaml`, `custom/test-long-runner.md`, `templates/base-template-generator.md`).
- `model` field: present only in `browser/browser-agent.yaml` (`sonnet`, under `routing:`); none of the .md files declare `model`.
- Files with a frontmatter `tools` key: 8 (7 github `.md` files + the browser YAML).
- Files with body-level `allowed_tools`/`restricted_tools`: 7.
- Files with no declared tools at all: 45.

Files per category directory:

| Directory | Files |
|---|---|
| `analysis/` | 2 |
| `architecture/` | 1 |
| `browser/` | 1 |
| `consensus/` | 7 |
| `core/` | 1 |
| `custom/` | 1 |
| `data/` | 1 |
| `development/` | 1 |
| `devops/` | 1 |
| `documentation/` | 1 |
| `github/` | 7 |
| `optimization/` | 5 |
| `sona/` | 1 |
| `sparc/` | 4 |
| `specialized/` | 1 |
| `swarm/` | 3 |
| `templates/` | 8 |
| `testing/` | 2 |
| `v3/` | 12 |

## 4. Role-reuse map

No candidate below was fully checked against the run's exact tool needs; each pick is the closest declared fit. Agents with no declared tools inherit the spawner's tool grant, so the spawner must restrict them.

| Role | Pick (name, file) | Declared tools line | Fit / caveat |
|---|---|---|---|
| (a) read-only extraction (Read/Grep/Glob/Bash) | `code-analyzer`, `analysis/analyze-code-quality.md` | allowed: Read, Grep, Glob, WebSearch; restricted: Write, Edit, MultiEdit, Bash, Task | Best read-only fit. Bash is restricted, so shell extraction is not allowed. Alternative: `analyst`, `analysis/code-analyzer.md` (no declared tools). |
| (b) file-copy writer (Bash + Write) | `backend-dev`, `development/dev-backend-api.md` | allowed: Read, Write, Edit, MultiEdit, Bash, Grep, Glob, Task; restricted: WebSearch | Has Bash + Write and no mcp__ references. Broader than a copy job (also Edit/MultiEdit). Alternative: `github-modes`, `github/github-modes.md` (tools: Bash, TodoWrite, Read, Write + 3 ruflo MCP tools). |
| (c) validator / auditor | `production-validator`, `testing/production-validator.md` | none declared (type: validator) | Only agent typed `validator`. Needs spawner-granted tools. Alternative reviewer: `code-review-swarm`, `github/code-review-swarm.md` (tools: Bash, Read, Write, TodoWrite + 6 ruflo MCP tools). |
| (d) architect | `system-architect`, `architecture/arch-system-design.md` | allowed: Read, Write (architecture docs only), Grep, Glob, WebSearch; restricted: Edit, MultiEdit, Bash, Task | Good fit: design-only, no code execution. Alternatives: `ddd-domain-expert`, `v3/ddd-domain-expert.md` and `v3-integration-architect`, `v3/v3-integration-architect.md` (type architect, no declared tools; both reference ruflo MCP). |
| (e) runtime tester | `tdd-london-swarm`, `testing/tdd-london-swarm.md` | none declared (type: tester); body cites jest and npm test | Type matches. No tool grant declared, so Bash must be granted at spawn time. Alternative: `implementer-sparc-coder` (`templates/implementer-sparc-coder.md`, body uses Bash/Write/npm test; no declared tools). `test-long-runner` (`custom/test-long-runner.md`) is a long-run test agent with no declared tools. |

## 5. Agents depending on an MCP server prefix

| Prefix | Files referencing it | Total references | Dependency |
|---|---|---|---|
| `mcp__plugin_ruflo-core_ruflo__` | 21 | 280 | Needs the ruflo-core plugin's MCP server. |
| `mcp__github__` | 5 | 51 | Needs a GitHub MCP server. |

Files whose declared tools reference an MCP prefix (frontmatter `tools:`):

- `github/code-review-swarm.md` (code-review-swarm)
- `github/github-modes.md` (github-modes)
- `github/issue-tracker.md` (issue-tracker)
- `github/pr-manager.md` (pr-manager)
- `github/release-manager.md` (release-manager)
- `github/repo-architect.md` (repo-architect)
- `github/sync-coordinator.md` (sync-coordinator)

Files referencing an MCP prefix in their body only (no frontmatter `tools` line): the 14 `swarm/*` and `v3/*` agents with `mcp__plugin_ruflo-core_ruflo__` references that have no declared tools (see section 2, MCP column).

The `browser/browser-agent.yaml` tool list uses `browser/*` names (not mcp__-prefixed); it depends on a browser-automation backend that is not named in the file.

