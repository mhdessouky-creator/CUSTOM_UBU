# ruflo → Claude Code integration — delivery (run-20261207)

## Status: COMPLETE for plugin placement, loading and runtime; 3 open decisions (below)

| Item | Value |
|---|---|
| ruflo source | `ruvnet/ruflo` @ `097b09ae850a71b8fda938f49469e35b9c1f8d91` |
| External source | `proffesor-for-testing/agentic-qe` @ `b177b2315521376b83f2eed40e4994fd7581d067` (tag v3.15.17) |
| Destination | `mhdessouky-creator/SOKKARY-Engine`, branch `claude-code/quirky-cori-gozmik` |
| Claude Code | 2.1.339 |
| Coverage | v3/implementation: 16 entries / 138 files, all 138 have a disposition (brief expected 15). Requested plugins: 27 (brief said 30). plugins/: 48 dirs; marketplace: 49 entries (README headline: 32) |
| Installed | 29 plugins = 27 requested + ruflo-mods, ruflo-console (already enabled, vendored in R6.1) — 1,727 files + marketplace.json |

## Architecture (final)

```
SOKKARY-Engine/
├── .claude/                      # Claude-native, project scope (unprefixed names)
│   ├── settings.json             # hooks, extraKnownMarketplaces.ruflo-local → ./.plugins, enabledPlugins ×29
│   ├── agents/  (60)  skills/  commands/  helpers/
├── .plugins/                     # vendored ruflo plugins, loaded IN PLACE (names prefixed <plugin>:)
│   ├── .claude-plugin/marketplace.json   # "ruflo-local", 29 entries, source "./<name>" (integration-authored)
│   └── <plugin>/ .claude-plugin/ agents/ commands/ skills/ hooks/ scripts/ [.mcp.json] README.md …
├── .mcp.json                     # project "claude-flow" MCP (duplicate of ruflo-core "ruflo" — decision 1)
├── .claude-flow/  .swarm/        # ruflo runtime state (decision 3)
├── scripts/session-bootstrap.sh  # session init, reads the project (v0.2.0)
└── docs/ruflo-integration/run-20261207/   # this run's evidence
```
Per-plugin subtrees and owners/discovery: `03-architecture/ARCHITECTURE.md` §2.

## Install & startup (reproducible)

```bash
# 1. once per container/session (cloud: put in environment setup script or SessionStart)
BOOTSTRAP_TRUST_PROJECT=1 bash scripts/session-bootstrap.sh
# 2. start Claude Code from the project root
claude
```
Loading rule (verified T2.L, V2L, T5, V5, V6): plugins auto-load from `.plugins` only when the project is
trusted (`~/.claude.json` → `projects["<abs root>"].hasTrustDialogAccepted=true`, set by step 1 or by
accepting the trust dialog) and the session starts at the root. Untrusted/CI fallback:
`claude --plugin-dir ./.plugins` (loads all 29 as `@inline`; plugin MCP servers did not connect untrusted).

## Results per plugin

| Plugin | Scope | Source | Destination | Version | Components (a/c/s) | Copy (T4.V/V6 hash+mode) | Manifest | Runtime |
|---|---|---|---|---|---|---|---|---|
| ruflo-core | requested | ruflo@097b09a plugins/ruflo-core | `.plugins/ruflo-core` (41 files) | 0.3.0 | a4 c2 s5 mcp hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-swarm | requested | ruflo@097b09a plugins/ruflo-swarm | `.plugins/ruflo-swarm` (50 files) | 0.3.8 | a2 c2 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-autopilot | requested | ruflo@097b09a plugins/ruflo-autopilot | `.plugins/ruflo-autopilot` (21 files) | 0.3.4 | a1 c2 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-loop-workers | requested | ruflo@097b09a plugins/ruflo-loop-workers | `.plugins/ruflo-loop-workers` (20 files) | 0.3.7 | a1 c2 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-workflows | requested | ruflo@097b09a plugins/ruflo-workflows | `.plugins/ruflo-workflows` (47 files) | 0.7.3 | a3 c8 s5 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-agentdb | requested | ruflo@097b09a plugins/ruflo-agentdb | `.plugins/ruflo-agentdb` (33 files) | 0.4.14 | a1 c2 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-ruvector | requested | ruflo@097b09a plugins/ruflo-ruvector | `.plugins/ruflo-ruvector` (24 files) | 0.4.2 | a1 c1 s4 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-knowledge-graph | requested | ruflo@097b09a plugins/ruflo-knowledge-graph | `.plugins/ruflo-knowledge-graph` (19 files) | 0.3.7 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-intelligence | requested | ruflo@097b09a plugins/ruflo-intelligence | `.plugins/ruflo-intelligence` (24 files) | 0.6.2 | a1 c2 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-adr | requested | ruflo@097b09a plugins/ruflo-adr | `.plugins/ruflo-adr` (43 files) | 0.5.8 | a1 c1 s5 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-ddd | requested | ruflo@097b09a plugins/ruflo-ddd | `.plugins/ruflo-ddd` (24 files) | 0.3.6 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-sparc | requested | ruflo@097b09a plugins/ruflo-sparc | `.plugins/ruflo-sparc` (25 files) | 0.3.7 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-security-audit | requested | ruflo@097b09a plugins/ruflo-security-audit | `.plugins/ruflo-security-audit` (21 files) | 0.3.6 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-aidefence | requested | ruflo@097b09a plugins/ruflo-aidefence | `.plugins/ruflo-aidefence` (20 files) | 0.3.5 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-protector | requested | ruflo@097b09a plugins/ruflo-protector | `.plugins/ruflo-protector` (27 files) | 0.1.4 | hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-testgen | requested | ruflo@097b09a plugins/ruflo-testgen | `.plugins/ruflo-testgen` (23 files) | 0.3.5 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-browser | requested | ruflo@097b09a plugins/ruflo-browser | `.plugins/ruflo-browser` (30 files) | 0.3.9 | a1 c1 s10 hooks | PASS | PASS | loaded 29/29 (V6) |
| agentic-qe-fleet | requested | agentic-qe@b177b23 (tag v3.15.17) | `.plugins/agentic-qe-fleet` (95 files) | 3.15.17 | a11 c9 s9 mcp hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-docs | requested | ruflo@097b09a plugins/ruflo-docs | `.plugins/ruflo-docs` (20 files) | 0.3.5 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-ruvllm | requested | ruflo@097b09a plugins/ruflo-ruvllm | `.plugins/ruflo-ruvllm` (23 files) | 0.4.1 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-agent | requested | ruflo@097b09a plugins/ruflo-agent | `.plugins/ruflo-agent` (35 files) | 0.4.4 | a9 c2 s5 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-plugin-creator | requested | ruflo@097b09a plugins/ruflo-plugin-creator | `.plugins/ruflo-plugin-creator` (29 files) | 0.4.6 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-migrations | requested | ruflo@097b09a plugins/ruflo-migrations | `.plugins/ruflo-migrations` (20 files) | 0.3.6 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-observability | requested | ruflo@097b09a plugins/ruflo-observability | `.plugins/ruflo-observability` (20 files) | 0.3.7 | a1 c1 s2 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-goals | requested | ruflo@097b09a plugins/ruflo-goals | `.plugins/ruflo-goals` (32 files) | 0.4.7 | a4 c1 s5 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-federation | requested | ruflo@097b09a plugins/ruflo-federation | `.plugins/ruflo-federation` (22 files) | 0.4.1 | a1 c1 s3 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-iot-cognitum | requested | ruflo@097b09a plugins/ruflo-iot-cognitum | `.plugins/ruflo-iot-cognitum` (28 files) | 0.3.5 | a4 c1 s5 hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-mods | added (R6.1) | ruflo@097b09a plugins/ruflo-mods | `.plugins/ruflo-mods` (100 files) | 0.17.8 | hooks | PASS | PASS | loaded 29/29 (V6) |
| ruflo-console | added (R6.1) | ruflo@097b09a plugins/ruflo-console | `.plugins/ruflo-console` (811 files) | 0.52.1 | s1 hooks | PASS | PASS | loaded 29/29 (V6) |
Functional test: `mcp__plugin_ruflo-core_ruflo__memory_stats` returned live JSON (T5, V5).

## Repairs made during the run
| ID | Failure (found by) | Fix | Re-verified by |
|---|---|---|---|
| R6.1 | First fresh session loaded 0/27: GitHub `ruflo` marketplace clone outran the session (V5) | Vendored ruflo-mods + ruflo-console; removed GitHub marketplace | V6: 29/29 in session 1 and 2 |
| T3.S-R1 | `--help` truncated; unvalidated JSON names (V3S) | Full help; name allow-list | Orchestrator re-run: injection rejected, not executed |
| T2.06-R1 | F24/Q14 wrong (V2b) | Corrected with citations | — (doc only) |
| settings | SessionStart hook `timeout: 90000` (unit is seconds) (T3) | → 120 | Context7 changelog |

## Open decisions (not changed without your approval)
1. **Duplicate MCP**: ruflo-core `ruflo` and project `.mcp.json` `claude-flow` expose the same 400 tools (≈2× context). Recommend removing `.mcp.json` + `scripts/ruflo-bun.sh`; risk: CLAUDE.md examples use `mcp__claude-flow__*` names.
2. **Overlapping hooks**: ruflo-core hooks repeat project PreToolUse(Bash), PostToolUse(Edit), PreCompact, Stop. Recommend keeping one set.
3. **Runtime state** (`.claude-flow/neural`, `.swarm/*`, `.claude-flow/agents|swarm`): commit or `.gitignore`.

## Remaining risks
- MCP cold start: `npx @claude-flow/cli` fallback took 48 s vs 30 s connect timeout (V5). The bootstrap installs `ruflo@3.85.0` globally so the launcher finds it on PATH.
- AutoMemory Stop hook error seen in V6 (pre-existing project hook, not a plugin).
- Upstream advisories: iot-cognitum confirm guard misses `remove` (V2P); several plugins call `@claude-flow/cli@latest` unpinned.

## Evidence index
- Baseline: `00-baseline/coverage-manifest.md`, `agent-catalog.md` → V1
- Extraction ledgers: `01-extraction/T2.01…T2.16`, `T2.P1–P3`, `T2.L` → V2a–d, V2P, V2L
- Architecture: `03-architecture/ARCHITECTURE.md`, `T3S-bootstrap-test.md` → V3S
- Copy manifest: `04-install/copy-manifest.tsv`, `agentic-qe-fleet-PROVENANCE.txt` → T4V, V6
- Runtime: `05-runtime/T5-runtime.md` → V5, V6
- Ledger / agent registry: `LEDGER.md`
