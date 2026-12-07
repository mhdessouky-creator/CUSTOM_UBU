# V2a: independent validation of T2.01, T2.02, T2.03, T2.04

- Validator: V2a. I did not write any of the four reports. I did not edit them.
- Source: `SRC=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`. `git rev-parse HEAD` returned `097b09ae850a71b8fda938f49469e35b9c1f8d91`. `git rev-parse --is-shallow-repository` returned `false`.
- Method: every citation below was opened with `git -C $SRC show HEAD:<path> | cat -n | sed -n 'A,Bp'`. Ledgers were checked with `git ls-tree -r --name-only HEAD <scope>` plus a per-row `wc -l` comparison. Scratch files are in `/tmp/claude-0/s/793831093468/scratchpad/v2a/`.
- Labels: CONFIRMED (the claim matches the cited lines), MISCITED (the claim is right but the lines are wrong or incomplete), WRONG (the cited lines do not support the claim), MISLABELLED (the text exists but has the wrong evidence class, tense or status).

---

## T2.01: `v3/implementation/PLUGIN_INTEGRATION.md`

**Ledger:** 1 row, and `git ls-tree` returns 1 path (8145 bytes, blob `9082f41c`). The file has 240 lines. **RECONCILED.**

| finding | citation | result |
|---|---|---|
| F1: marketplace commands, verbatim | PLUGIN_INTEGRATION.md:L111, L114 | CONFIRMED |
| F1/C3: the root marketplace is `ruflo` and has no `claude-flow` or `plugin` entry | .claude-plugin/marketplace.json:L2, L10-11, L55-70; grep for `claude-flow` and `"plugin"` returns nothing | CONFIRMED |
| F1: engines `>=1.0.0` | plugin/.claude-plugin/plugin.json:L28-30 | CONFIRMED |
| F2: `git clone` plus `claude --plugin-dir ./claude-flow/plugin`; `plugin/` is a tree at HEAD | doc L121-122; `ls-tree HEAD plugin/` | CONFIRMED |
| F3/F10/C6: `init --hooks` flag not found | doc L128; init.ts | CONFIRMED but **incomplete**: there is no `--hooks` flag, but init.ts has a `hooks` **subcommand** (`init.ts:L1722-1724`, "Initialize only hooks configuration", with options `--all` and `--minimal`). The working form is `npx ruflo init hooks`, not `init --hooks`. |
| F3: init.ts description and commands | init.ts:L317-318, L321 | CONFIRMED |
| F4: the selective-hook JSON in the doc | doc L153-164 | CONFIRMED |
| F4/C4: hooks.json forbids bare `npx <pkg>@alpha`; the shim falls back to `ruflo@latest` | plugin/hooks/hooks.json:L5; plugin/scripts/ruflo-hook.sh:L34 | CONFIRMED |
| F5/C1: symlinks are agents, commands and skills pointing to `../.claude/*`; `v2/` has 0 tracked files | `git show HEAD:plugin/agents` etc. | CONFIRMED |
| F5/C2: `plugin/.mcp.json` is absent but `plugin.json:L43` points to it | `cat-file -e` fails | CONFIRMED |
| F5/C9: counts are 42 files (38 `SKILL.md`), 168 command files and 108 agent files | `ls-tree` counts | CONFIRMED |
| F6/C5: `main` block, `capabilities` and version | plugin.json:L4, L31-37, L38-44 | CONFIRMED |
| F7: event keys and matcher lines | hooks.json:L11, 73, 135, 148, 161, 172, 183, 196; matchers L13, 25, 37, 49, 61, 75, 87, 99, 111, 123, 198 | CONFIRMED. Minor: the `hooks` block runs past L198 (to about L209), and hooks.json L212-225 has an internal mapping table identical to the doc's table. That bears on C11: the doc table is the shipped mapping, but the shipped hooks add extra matchers and events. |
| F8: bridge exports | official-hooks-bridge.ts:L132, L330, L362, L369, L378 | CONFIRMED |
| F8/C12: re-exports of the three functions are unverified | hooks/src/index.ts | **Resolvable**: `index.ts:L86, L89-91` re-export `OfficialHooksBridge`, `processOfficialHookInput`, `outputOfficialHookResult` and `executeWithBridge` (from `./bridge/official-hooks-bridge.js`, L95). C12 is closed. |
| F9: shim dispatch, `exec 1>/dev/null 2>/dev/null`, `exit 0` | ruflo-hook.sh:L25, L29-35, L37 | CONFIRMED |
| F9/C7/C8: POSIX-only and the legacy unaudited shim | hooks.json:L6-9 | CONFIRMED |
| F11/C13: `task_orchestrate` and `memory_usage` are absent from `v3/@claude-flow/cli/src` | git grep | CONFIRMED. They occur only in `.claude/agents/*.md` prose, not in tool source. |

**Verdict: PASS-WITH-NOTES.** Every command and placement claim checks out. Notes: (1) C6 should be restated, because the capability exists as `init hooks` and only the flag form is wrong. (2) C12 is closed: all bridge functions are re-exported.

---

## T2.02: `v3/implementation/README.md`

**Ledger:** 1 row, and `git ls-tree` returns 1 path (4759 bytes, blob `ca9b9f62`, 108 lines). **RECONCILED.**

| finding | citation | result |
|---|---|---|
| F1: no install route; the only fence is the tree | README.md:L7-18 | CONFIRMED |
| F2: "all implementation documentation…" | L3 | CONFIRMED |
| F3: six immediate entries missing from the tree (PLUGIN_INTEGRATION.md, hooks, init, plugins, reports, v3-migration) | L8-17 vs `ls-tree -l HEAD v3/implementation/` | CONFIRMED |
| F4: adrs has 91 files and 1,720,273 bytes; v3-adrs.md is 23,198 bytes | L94 | CONFIRMED (91 / 1720273) |
| F4: 26 indexed files total 615,055 bytes | L103 | CONFIRMED |
| F4: swarm-plans has 7 files and 118,420 bytes vs the claimed 111KB | L102 | CONFIRMED |
| F4/F5: 138 tracked files | `ls-tree -r` | CONFIRMED |
| F6: v3-adrs.md has 10 `## ADR-0` headings | L25 | CONFIRMED |
| F7: Last Updated 2026-01-05; "Claude-Flow V3" | L1, L3, L107 | CONFIRMED |
| F8: the three recovery SHAs do not resolve | L108 | CONFIRMED. Refinement: the checkout is **not** shallow (`is-shallow-repository` returned false), so these commits are absent from this history rather than truncated. |
| Link table: 26/26 index links resolve; `../docs/adrs/` is broken; `../@claude-flow/` resolves | L25-82, L87, L88 | CONFIRMED (`cat-file -e HEAD:v3/docs/adrs` fails) |

**Verdict: PASS.** The only note is the shallow-checkout refinement to F8.

---

## T2.03: `v3/implementation/adrs/` (91 files)

### Ledger reconciliation

- Paths: the 91 ledger rows match `git ls-tree -r --name-only HEAD v3/implementation/adrs` exactly (`diff` is empty, with no duplicates).
- Line counts: all 91 match `git show HEAD:<path> | wc -l`.
- Dispositions: 60 relevant-evidence and 31 inspected-no-relevant-content. Both counts match the header.
- Status column (opened lines 1-15 of every file): 89 of 91 are correct. Errors:
  - `ADR-001-AGENT-IMPLEMENTATION.md`: the ledger says "Complete (header)". There is **no status header** and the word "Complete" does not occur. It should read "none stated (README index: Implemented, README.md:L15)". **WRONG.**
  - `ADR-042`, `ADR-044`, `ADR-055`, `ADR-056`, `ADR-065` and `ADR-030` keep their status under a `## Status` heading on the next line. The values are correct.

**RECONCILED**, with one wrong status cell.

### Plausibility of the 31 "no-relevant" dispositions

The broad grep (`init|plugin|mcp|hook|settings|install`) hits 29 of the 31 files, which is expected for plugin and MCP design ADRs. A narrow install-artifact grep (`npx |npm install|settings.json|.mcp.json|claude mcp add|.claude/|init --|plugins install|hooks.json`) hits only one file:

| file | hits | assessment |
|---|---|---|
| ADR-042-gas-town-analysis.md | L251-252 `npx claude-flow tmux attach/crew`; L259-260 `npx claude-flow formulas search/install` | **Flag.** The ledger note "CLI examples belong to Gas Town" is WRONG: these are *proposed claude-flow* commands. The status is Research, so they are design proposals, not install routes. The disposition is defensible but the note is wrong. |
| ADR-031-prime-radiant-integration.md | `PluginBuilder…withMCPTools/withHooks` L172-197, L529-536, L908-913 | Plugin-author API, not install or placement. Plausible. |
| ADR-078-agent-llm-federation-plugin.md | plugin src layout L497-498, registration plan L535-539 (PROPOSED) | Plausible. |
| v3-adrs.md | Index L12-26 and microkernel/plugin decision L445-470 | Plausible. Note: its "ADR-005 MCP-First API Design" (L18) is a different decision from `ADR-005-implementation-summary.md`, which adds to C14 numbering ambiguity. |
| other 27 | design or domain only | Plausible |

### Command, placement and status checks

| finding | citation | result |
|---|---|---|
| F1: `npx ruflo@latest init --wizard` / `npx claude-flow@latest init --wizard` / `npx ruflo@latest init` | ADR-046:L182, L185, L236 | CONFIRMED |
| F1: `npx @claude-flow/cli@latest init --force` | ADR-021:L1687-1689 | CONFIRMED (L1692 also gives `init wizard`, which the report omits) |
| F1: `init --start-all` equivalence | ADR-018:L659-673 | CONFIRMED |
| F1: init counts of 91/29/10/38 | ADR-005:L495 | CONFIRMED |
| F1: `.claude-flow/` tree | ADR-005:L444-450 | CONFIRMED |
| F1/F6: statusLine `node .claude/helpers/statusline.cjs`, refreshMs, enabled | ADR-052:L270-277 | CONFIRMED |
| F1/F5: `hookCmd` makes `node .claude/helpers/hook-handler.cjs …`; `claudeFlow.platform` | ADR-062:L39-48, L56-68, L76-80 | CONFIRMED |
| F2: `memory init` options, 6 tables, `.swarm/memory.db` and `.claude/memory.db` | ADR-006:L151-158, L161-170, L178-180 | CONFIRMED |
| F3: daemon commands; SessionStart `daemon start --quiet` | ADR-014:L369-385, L439-447 | CONFIRMED |
| F3: headless flags | ADR-020:L614-620 | CONFIRMED |
| F3: PID file `$PROJECT/.claude-flow/daemon.pid` | ADR-067-critical…:L74-78 | CONFIRMED |
| F4a: `.mcp.json` Windows (`cmd /c`) and POSIX (`npx @claude-flow/cli@latest mcp start`) | ADR-021:L1641-1647, L1651-1665, L1669-1681, L1719-1729 | CONFIRMED |
| F4b: `claude mcp add ruflo npx ruflo@latest mcp start` | ADR-046:L195 | MISCITED/incomplete: L194 is `claude mcp remove claude-flow`. The documented switch is remove-then-add (see C3). |
| F4b: `claude mcp add … claude-flow@v3alpha mcp start` | ADR-018:L406 | CONFIRMED |
| F4c: `npx claude-flow@v3alpha mcp start` | ADR-027-codex-templates:L212-213 | CONFIRMED |
| F4: PID-reuse guard and `/tmp/claude-flow-mcp.pid` | ADR-071:L56, L58 | CONFIRMED |
| F4: 171 tools | ADR-STATUS-SUMMARY.md:L47-48 | CONFIRMED |
| F5: 4 hook matchers added in v3.5.6 | ADR-060:L58-62 | CONFIRMED |
| F5: `TaskCompleted`/`TeammateIdle` "were removed" | ADR-053:L153 | MISLABELLED: L153 is a work item in the "Phase 1" plan table (L145-155), not a recorded completion. |
| F5: `PermissionRequest` removed and patterns changed to `:*` | ADR-005:L497-500 | CONFIRMED |
| F5: stdin fix PR #1300 | ADR-060:L36-42 | CONFIRMED |
| F5 (scope gap) | ADR-018:L369-370, L425-440 | Not reported: ADR-018's `installHooks()` writes to `CLAUDE_CODE_CONFIG`, which defaults to **user-scope** `~/.claude/settings.json`, not the project `.claude/settings.json`. This is a scope conflict with F1, which says everything is project scope. |
| F7: auto-memory paths, 200-line limit, env flag, config block, Phase 2 pending | ADR-048:L15-30, L430-462, L533-537, L562-564, L619 | CONFIRMED |
| F7: ADR-076 Phase 1/2 tools and results | ADR-076:L18-47, L90-100 | CONFIRMED |
| F8: codex auto-detect and `--no-codex-detect`; `.agents` scan order | ADR-080:L3, L32-34, L45-63 | CONFIRMED |
| F8: `@claude-flow/codex init`; `init --codex/--dual`; `coflow` | ADR-027-codex-templates:L989-1006, L1014-1022 | CONFIRMED |
| F9: `plugins install/list/uninstall/toggle/upgrade`; TBD rows; installed.json | ADR-015-v2:L466-469, L572-590, L599, L609-610 | CONFIRMED |
| F9: S-3 shell injection Fixed | ADR-061:L29-33, L133 | CONFIRMED |
| F10: update commands; `~/.claude-flow/update-state.json` | ADR-025:L132, L175-191 | CONFIRMED |
| F10: `doctor --install` | README.md:L197-204 | CONFIRMED |
| F11: `embeddings init` | ADR-023:L161 | CONFIRMED |
| F12: Postgres install commands | ADR-027-ruvector-postgresql:L1068, L1071, L1091 | CONFIRMED |
| F13: `npx @claude-flow/headless serve …` | ADR-019:L574 | CONFIRMED |
| F14: 1.3 GB / 914 packages / 35 s | ADR-057:L17 | CONFIRMED |
| F15: env vars, `CLAUDE_CODE_CONFIG` default, version gates | ADR-018:L146-161, L372-381 | CONFIRMED |
| F16: `MINIMUM_CLAUDE_CODE_VERSION = '2.1.19'` | ADR-027-teammate:L1267 | CONFIRMED |
| F17: packaging (two umbrellas; internal `@claude-flow/*`) | ADR-046:L37-43, L60-61 | CONFIRMED |
| F19: preinstall script removed | ADR-059-bug-triage:L26-27 | CONFIRMED |
| F19: `@claude-flow/guidance` undeclared, so commands silently fail | ADR-045:L20-26 | MISLABELLED: this is the Context section. ADR-045 (Accepted) decides to add the dependency (L28-60). It is the pre-decision state, not a current hazard. |
| C1: ADR-018 uses a bare-string hook array; ADR-014 uses objects; ADR-072 uses objects | ADR-018:L116-144, L437-440; ADR-014:L319-329, L440-447; ADR-072:L242-260 | CONFIRMED |
| C2: statusline `.sh` vs `.cjs` conflict | ADR-052:L54-57, L140-142 | WRONG: ADR-052 separates the repo's own active script (`.claude/statusline.sh`, "for the current project", item 1) from the init-generated script (`.claude/helpers/statusline.cjs`, "created by `npx claude-flow init`", item 2). A fresh init's default is clear: `.cjs`. |
| C3: three MCP mechanisms and three package specs | ADR-021, ADR-018, ADR-046, ADR-014, ADR-057 | CONFIRMED. The sentence "No ADR addresses this" (duplicate entries) is WRONG for the CLI route: ADR-046:L194 removes `claude-flow` before adding `ruflo`. No ADR addresses a duplicate between the `.mcp.json` and CLI routes. |
| C4: index vs header for ADR-015/017/018/019/023/027-pg/028/029/048 | README.md:L34, 36, 42, 43, 47, 56, 57-58, 68; headers at L3/L4 | CONFIRMED (all 9) |
| C4: "ADR-046 and ADR-045 agree (Accepted)" | README.md:L62-68 | WRONG for ADR-045: it is **not in the index** (the "042 to 048" table lists only 046, 047 and 048). |
| C4 (omissions) | README.md:L46, L60 | Not reported: ADR-022 is Proposed in the file but Implemented in the index (L46), and ADR-031 is Accepted in the file but Implemented in the index (L60). |
| C5: ADR-020 extends Proposed ADR-019 | ADR-020:L8; ADR-019:L3 | CONFIRMED |
| C5: ADR-080 relies on Proposed ADR-027 codex | ADR-080:L11-13; ADR-027-codex-integration:L4 | CONFIRMED |
| C5: "ADR-072 Phase 3 depends on ADR-058 (Proposed)" | ADR-072:L5, L22 | WRONG: L5 reads "Depends on: ADR-058 (Autopilot Swarm Completion **in agentic-flow**)". That is agentic-flow's ADR-058, not this tree's `ADR-058-self-contained-ruflo-rvf-appliance.md`, and the dependency is for the whole ADR, not Phase 3. |
| C9: 768 / 1536 / 384 dimensions | ADR-006:L166; ADR-009:L266; ADR-076:L96; ADR-053:L71 | CONFIRMED |
| C10: 107 agents / 37 skills / 259 tools; YAML conversion | ADR-071:L11, L44-49, L64 | CONFIRMED |
| C11: ADR-048 Implemented with Phase 2 pending | ADR-048:L3, L533-537 | CONFIRMED |
| C14: duplicate numbers 003, 015, 027 (×7), 059, 067 | ledger | CONFIRMED |

**Verdict: PASS-WITH-NOTES.** The ledger reconciles, and every command string and placement path checked is verbatim correct. There are four wrong items, all in the analysis rather than in extracted commands: C2 (a false contradiction), C5 bullet 3 (the wrong ADR-058), the C4 ADR-045 claim, and the ADR-001 status cell. There are also three mislabels or omissions (the ADR-053 work item stated as done, the ADR-045 context stated as a current hazard, and the ADR-042 note) and one missed scope fact (ADR-018 hooks go to user-scope settings). None of these changes an install command, so this is not a FAIL. A downstream task should not try to resolve C2 or C5 bullet 3 as written.

---

## T2.04: `v3/implementation/architecture/` (3 files)

**Ledger:** 3 rows, and `git ls-tree` returns the same 3 paths, with no subdirectories. Line counts are 1505, 2806 and 1460, which match. **RECONCILED.**

| finding | citation | result |
|---|---|---|
| R1: `npm install claude-flow@3 --save`, `npm install -g claude-flow@3` | AGENTIC:L1156, L1290 | CONFIRMED (trivial: L1293 is the same command without `--save`, not a repeat) |
| R2: tiered install, `enable-learning`, `enable-swarm` | SDK:L475, L481, L487 | CONFIRMED |
| R3: `npx claude-flow install <component>`, plus native, wasm and quick-start variants | AGENTIC:L1170-1178, L1185-1200, L1296-1302 | CONFIRMED |
| R3/F3: `.claude-flow/config.json` component states | AGENTIC:L1257-1271 | CONFIRMED |
| R4: scoped `@claude-flow/*` install lines | SDK:L1082-1124 | CONFIRMED |
| R4/F7: `npx @claude-flow/cli init/status`; `mcp start`/`list-tools` | SDK:L1028-1029, L1051-1052 | CONFIRMED |
| R5: `npm install @community/claude-flow-security`; naming patterns | SDK:L1994, L1996-1997 | CONFIRMED |
| R6: `@claude-flow/migrate` sequence | SDK:L1841-1848 | CONFIRMED |
| R7: `"agentic-flow": "^2.0.1-alpha.0"`; "Pin exact version" | AGENTIC:L194, L534 | CONFIRMED |
| R8: changeset commands | SDK:L2153, L2157, L2160 | CONFIRMED |
| R9: `workers.yaml` / `.agentic-flow/workers.yaml` | SDK:L2577 | CONFIRMED |
| F6: HOOK_MAP; `ClaudeCodeEvent` includes TaskStart/TaskEnd | SDK:L507-513, L1305-1309 | CONFIRMED |
| F10: `.agentic-flow/intelligence.db` priorities; `.claude-flow/memory` | SDK:L418-419, L2045 | CONFIRMED |
| F12: config cascade; `.claude-flow.json` | SDK:L2006-2011, L2016 | CONFIRMED |
| F13: MCP allowlist/denylist; `npm audit` and `verify --checksums` | AGENTIC:L1463, L1466, L1483-1496 | CONFIRMED |
| F14/C7: `src-v3/` | ASSESS:L671 | CONFIRMED |
| F17: no `.claude/`, `settings.json`, `.mcp.json`, `claude mcp add`, `plugin.json`, `daemon` or `SKILL.md` in scope | sweep over all 3 files: 0 hits | CONFIRMED |
| C1: `ruflo` never named in scope | `git grep -ci ruflo` exits 1 | CONFIRMED |
| C4: Node `>=20.0.0` vs `≥18.x` | ASSESS:L19; SDK:L1192-1193 | CONFIRMED |
| C5: "10 packages" but 11 table rows including the CLI | SDK:L2298, L2302-2312 | CONFIRMED |
| C9: `core.loadPlugin` | ASSESS:L604 | CONFIRMED |
| C11: Q2/Q3 2026 timeline | ASSESS:L1341-1342, L1350 | CONFIRMED |
| F18: docs dated 2026-01-03 | SDK:L2805; ASSESS:L1349 | CONFIRMED |

**Verdict: PASS.** Cross-report note: Q3 ("is there a daemon?") is answered outside this scope by ADR-014:L366-386 (T2.03 F3).

---

## Material contradictions needing resolution

### 1. MCP registration: three ADR mechanisms vs what ruflo-core actually ships

| mechanism | source | server name | command | scope |
|---|---|---|---|---|
| (a) project `.mcp.json` written by `init` | ADR-021:L1683-1729 (Fully Implemented) | `claude-flow` | `npx @claude-flow/cli@latest mcp start` (`cmd /c` on Windows) | project |
| (b) `claude mcp add` | ADR-018:L406; ADR-046:L194-195 | `claude-flow` or `ruflo` | `npx claude-flow@v3alpha …` / `npx ruflo@latest mcp start` | the `claude mcp add` default (local) |
| (c) `mcpServers` in `settings.json` | ADR-018:L190-200, L239-258 (labelled UNDOCUMENTED) | `claude-flow` | `npx claude-flow@v3alpha mcp start` | settings file |
| **shipped: ruflo-core plugin** | `plugins/ruflo-core/.mcp.json:L1-11` | **`ruflo`** | **`node ${CLAUDE_PLUGIN_ROOT}/scripts/mcp-launch.cjs`**, env `CLAUDE_FLOW_MCP_TRANSPORT=stdio`. The launcher runs a resolved local `@claude-flow/cli` `bin/cli.js mcp start` and falls back to `npx -y @claude-flow/cli@latest mcp start` (`scripts/mcp-launch.cjs:L5-10`). | plugin-bundled. V2L (b2) saw it registered as `plugin:ruflo-core:ruflo`. |

**Resolution:** the current plugin uses **none of (a), (b) or (c) as written**. It ships a fourth mechanism: a plugin-root `.mcp.json`, which Claude Code's plugin loader picks up. It uses the same `mcpServers` JSON shape as (a), but differs in location, server name (`ruflo`) and launcher (`node` plus `mcp-launch.cjs`, not a bare `npx`). `ruflo-core/.claude-plugin/plugin.json:L1-22` declares no `mcp`, `hooks` or `main` keys, so it relies on default discovery. That also answers T2.01 C5: the legacy `plugin/` manifest's `main`/`capabilities` blocks are not what the working plugin uses, and the legacy `plugin/.mcp.json` does not exist. Risk to resolve in architecture: a project that has both the plugin and an init-written `.mcp.json` would run two servers (`claude-flow` and `plugin:ruflo-core:ruflo`) backed by the same `@claude-flow/cli`. No ADR covers this. Pick one route.

### 2. Hook entry schema: ADR-018 strings vs ADR-014/072 objects

- ADR-018:L116-144 and L437-440 use `"hooks": ["<command string>"]`.
- ADR-014:L319-329 and L440-447, and ADR-072:L246-258, use `"hooks": [{"type":"command","command":…}]`.
- **Shipped `plugins/ruflo-core/hooks/hooks.json:L3-94`** uses the **object form**: `{"matcher": "...", "hooks": [{"type": "command", "command": "node -e \"…require(…'scripts','ruflo-hook.cjs')\""}]}`. Its events are `PreToolUse` and `PostToolUse` (matchers `Bash`, `Write|Edit|MultiEdit`), `PostToolUseFailure`, `PreCompact` (`manual`/`auto`) and `Stop`. Matchers are unanchored. The legacy `plugin/hooks/hooks.json` also uses the object form.

**Resolution:** the object form (ADR-014/072) matches what ships. ADR-018's bare-string form is the outlier and should be treated as obsolete. Two remaining tensions:
- ruflo-core still uses a `node -e` bootstrap, although ADR-062:L15-18 removed `node -e` one-liners from settings-generator for Windows quoting. The legacy hooks.json L9 says #2721 rewired ruflo-core to this bootstrap on purpose.
- The legacy `plugin/hooks/hooks.json:L196` ships a `PermissionRequest` event, which ADR-005:L497-499 says was removed as unrecognised. Its current validity was not tested here.

### 3. Other contradictions that still stand

- **Hook settings scope:** ADR-018:L369-370 and L425 write hooks to user-scope `~/.claude/settings.json`. ADR-014, 048, 052 and 062 use project `.claude/settings.json`. The plugin route avoids both by using the plugin's own `hooks/hooks.json`.
- **Package specs:** `claude-flow@v3alpha`, `@claude-flow/cli@latest`, `ruflo@latest` and `claude-flow@alpha` (T2.01 F3) all appear. The shipped launcher resolves `@claude-flow/cli`.
- **`init --hooks` vs `init hooks`:** T2.01. Only the subcommand exists (init.ts:L1722-1724).
- **Withdrawn as non-contradictions:** T2.03 C2 (statusline) and C5 bullet 3 (ADR-072/058).
