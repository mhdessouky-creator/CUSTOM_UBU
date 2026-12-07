# Coverage Manifest: ruflo integration run-20261207, task T1a

Inventory only. No interpretation. Generated from the pinned read-only checkout.

## 1. Header

- Source SHA: `097b09ae850a71b8fda938f49469e35b9c1f8d91` (HEAD of `/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`)
- Commands used (verbatim, run from the checkout):

```bash
git -C $SRC rev-parse HEAD
git -C $SRC ls-tree HEAD v3/implementation/
git -C $SRC ls-tree -r --name-only HEAD v3/implementation
git -C $SRC ls-tree -r -l HEAD v3/implementation
git -C $SRC ls-tree HEAD plugins/
git -C $SRC ls-tree -r --name-only HEAD plugins
git -C $SRC show HEAD:.claude-plugin/marketplace.json
git -C $SRC show HEAD:v3/implementation/README.md   # lines 5-18 read
git -C $SRC show HEAD:plugins/README.md            # line 3 read
```

Where `$SRC=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`. Plugin-level counts were computed with `git ls-tree -r --name-only HEAD plugins/<dir>` filtered by path prefix, and `git cat-file -e HEAD:<path>` for marker files. Marketplace parsed with `python3 -I` (json.load).

## 2. v3/implementation

### 2a. Immediate entries

Observed immediate entries: **16** (2 blobs, 14 trees). Expected per brief: 15. **Count mismatch: observed 16 vs expected 15.** The brief's expectation is not met; the observed list is authoritative.

| Entry | Type | Tracked files (recursive) | Bytes (recursive) | Owner |
|---|---|---:|---:|---|
| `PLUGIN_INTEGRATION.md` | blob | 1 | 8145 | T2.01 |
| `README.md` | blob | 1 | 4759 | T2.02 |
| `adrs` | tree | 91 | 1720273 | T2.03 |
| `architecture` | tree | 3 | 177278 | T2.04 |
| `hooks` | tree | 4 | 78437 | T2.05 |
| `init` | tree | 5 | 30907 | T2.06 |
| `integration` | tree | 2 | 35228 | T2.07 |
| `migration` | tree | 2 | 37845 | T2.08 |
| `optimization` | tree | 1 | 11402 | T2.09 |
| `planning` | tree | 3 | 91405 | T2.10 |
| `plugins` | tree | 1 | 9673 | T2.11 |
| `reports` | tree | 1 | 12010 | T2.12 |
| `research` | tree | 4 | 79462 | T2.13 |
| `security` | tree | 3 | 40817 | T2.14 |
| `swarm-plans` | tree | 7 | 118420 | T2.15 |
| `v3-migration` | tree | 9 | 123832 | T2.16 |
| **Total** | | **138** | **2579893** | |

### 2b. README Directory Structure block coverage

`v3/implementation/README.md` lines 7-18 (the "Directory Structure" code block, under heading at line 5) list: adrs, architecture, integration, migration, optimization, planning, research, security, swarm-plans (9 entries).

Immediate entries NOT listed in that block (7):

- `PLUGIN_INTEGRATION.md`
- `README.md`
- `hooks`
- `init`
- `plugins`
- `reports`
- `v3-migration`
### 2c. Full recursive list of tracked descendants

Source: `git -C $SRC ls-tree -r -l HEAD v3/implementation`. Hidden paths: 0 (no path component begins with `.`). Columns: blob sha, size in bytes, path.

| # | Path | Size (bytes) | Blob |
|---:|---|---:|---|
| 1 | `v3/implementation/PLUGIN_INTEGRATION.md` | 8145 | `9082f41cc3d6` |
| 2 | `v3/implementation/README.md` | 4759 | `ca9b9f622c17` |
| 3 | `v3/implementation/adrs/ADR-001-AGENT-IMPLEMENTATION.md` | 8475 | `7eff97c1c06b` |
| 4 | `v3/implementation/adrs/ADR-002-DDD-STRUCTURE.md` | 4922 | `ec6a178d87da` |
| 5 | `v3/implementation/adrs/ADR-003-CONSOLIDATION-COMPLETE.md` | 11070 | `6f65be2300a7` |
| 6 | `v3/implementation/adrs/ADR-003-implementation-status.md` | 9275 | `78840f473102` |
| 7 | `v3/implementation/adrs/ADR-004-PLUGIN-ARCHITECTURE.md` | 2649 | `e876d7bf5b2f` |
| 8 | `v3/implementation/adrs/ADR-005-implementation-summary.md` | 20974 | `08fe3de943ca` |
| 9 | `v3/implementation/adrs/ADR-006-UNIFIED-MEMORY.md` | 5172 | `581163288274` |
| 10 | `v3/implementation/adrs/ADR-007-EVENT-SOURCING.md` | 2739 | `6fb783ad9239` |
| 11 | `v3/implementation/adrs/ADR-008-VITEST.md` | 2023 | `79b0237dddd2` |
| 12 | `v3/implementation/adrs/ADR-009-IMPLEMENTATION.md` | 13305 | `2068e1dc8bc9` |
| 13 | `v3/implementation/adrs/ADR-010-NODE-ONLY.md` | 1535 | `9122476b6b5a` |
| 14 | `v3/implementation/adrs/ADR-011-llm-provider-system.md` | 6105 | `2c200240af3b` |
| 15 | `v3/implementation/adrs/ADR-012-mcp-security-features.md` | 10833 | `5e535412e3ed` |
| 16 | `v3/implementation/adrs/ADR-013-core-security-module.md` | 4657 | `e5e6895a2c09` |
| 17 | `v3/implementation/adrs/ADR-014-workers-system.md` | 14089 | `c8b3d957598a` |
| 18 | `v3/implementation/adrs/ADR-015-unified-plugin-system.md` | 9474 | `875ee1857d19` |
| 19 | `v3/implementation/adrs/ADR-015-v2-unified-plugin-system.md` | 20138 | `7900e91f138e` |
| 20 | `v3/implementation/adrs/ADR-016-collaborative-issue-claims.md` | 25113 | `1e5068ddd5c7` |
| 21 | `v3/implementation/adrs/ADR-017-ruvector-integration.md` | 47361 | `44907978dfd3` |
| 22 | `v3/implementation/adrs/ADR-018-claude-code-integration.md` | 17129 | `d16ff2df7dfb` |
| 23 | `v3/implementation/adrs/ADR-019-headless-runtime-package.md` | 20400 | `f2d30f15c8c7` |
| 24 | `v3/implementation/adrs/ADR-020-headless-worker-integration.md` | 27361 | `2282fb464ecf` |
| 25 | `v3/implementation/adrs/ADR-021-transfer-hook-ipfs-pattern-sharing.md` | 66320 | `eb8a5dad70b4` |
| 26 | `v3/implementation/adrs/ADR-022-aidefence-integration.md` | 25375 | `702fbae09d56` |
| 27 | `v3/implementation/adrs/ADR-023-onnx-hyperbolic-embeddings-init.md` | 25198 | `f9d6f5acfa20` |
| 28 | `v3/implementation/adrs/ADR-024-embeddings-mcp-tools.md` | 10926 | `8fc46574d3bd` |
| 29 | `v3/implementation/adrs/ADR-025-auto-update-system.md` | 9699 | `ec2ce8279ec2` |
| 30 | `v3/implementation/adrs/ADR-026-agent-booster-model-routing.md` | 20207 | `c58f3e4f20c0` |
| 31 | `v3/implementation/adrs/ADR-027-GAPS.md` | 14328 | `7c6cbe386a4e` |
| 32 | `v3/implementation/adrs/ADR-027-codex-ddd.md` | 29434 | `66be0c7116f7` |
| 33 | `v3/implementation/adrs/ADR-027-codex-integration.md` | 20594 | `2d817d109add` |
| 34 | `v3/implementation/adrs/ADR-027-codex-package-analysis.md` | 20633 | `dc5a5ee59569` |
| 35 | `v3/implementation/adrs/ADR-027-codex-templates.md` | 23730 | `c3235f871cef` |
| 36 | `v3/implementation/adrs/ADR-027-ruvector-postgresql-integration.md` | 39061 | `f13955dae79a` |
| 37 | `v3/implementation/adrs/ADR-027-teammate-tool-integration.md` | 39300 | `9ecdaf9f0561` |
| 38 | `v3/implementation/adrs/ADR-028-neural-attention-mechanisms.md` | 31669 | `b20cf92c7be2` |
| 39 | `v3/implementation/adrs/ADR-029-gnn-integration.md` | 62236 | `d66c0ba91a8c` |
| 40 | `v3/implementation/adrs/ADR-030-agentic-qe-integration.md` | 72467 | `3c749c43629d` |
| 41 | `v3/implementation/adrs/ADR-031-prime-radiant-integration.md` | 51174 | `c72af8e70ab8` |
| 42 | `v3/implementation/adrs/ADR-032-healthcare-clinical-plugin.md` | 14883 | `9891360db204` |
| 43 | `v3/implementation/adrs/ADR-033-financial-risk-plugin.md` | 15787 | `1967f0686212` |
| 44 | `v3/implementation/adrs/ADR-034-legal-contract-plugin.md` | 17028 | `9a8fa5e581ee` |
| 45 | `v3/implementation/adrs/ADR-035-code-intelligence-plugin.md` | 14431 | `dbeffe404b58` |
| 46 | `v3/implementation/adrs/ADR-036-test-intelligence-plugin.md` | 13898 | `0d595eb769d8` |
| 47 | `v3/implementation/adrs/ADR-037-performance-optimization-plugin.md` | 14750 | `b969c1d77491` |
| 48 | `v3/implementation/adrs/ADR-038-multi-agent-coordination-plugin.md` | 17261 | `49eb4557bf44` |
| 49 | `v3/implementation/adrs/ADR-039-cognitive-kernel-plugin.md` | 15955 | `80ef7eb9b533` |
| 50 | `v3/implementation/adrs/ADR-040-quantum-inspired-plugin.md` | 18958 | `c8e7ae3d619b` |
| 51 | `v3/implementation/adrs/ADR-041-hyperbolic-reasoning-plugin.md` | 19051 | `f8b15b832918` |
| 52 | `v3/implementation/adrs/ADR-042-gas-town-analysis.md` | 10821 | `9a8e99a9941c` |
| 53 | `v3/implementation/adrs/ADR-043-gastown-bridge-plugin.md` | 33612 | `f89c6585f64e` |
| 54 | `v3/implementation/adrs/ADR-044-ipfs-plugin-registry.md` | 17546 | `5b87c5286904` |
| 55 | `v3/implementation/adrs/ADR-045-guidance-system-v31-integration.md` | 4592 | `c4f2bb8929c1` |
| 56 | `v3/implementation/adrs/ADR-046-ruflo-rebrand.md` | 7912 | `0178f96e7cc5` |
| 57 | `v3/implementation/adrs/ADR-047-fast-mode-integration.md` | 8343 | `cfeb6872756b` |
| 58 | `v3/implementation/adrs/ADR-048-auto-memory-integration.md` | 25997 | `649fc1267db5` |
| 59 | `v3/implementation/adrs/ADR-049-self-learning-memory-gnn.md` | 10808 | `8bec225b0ad8` |
| 60 | `v3/implementation/adrs/ADR-050-intelligence-loop.md` | 5110 | `ea0243c9e873` |
| 61 | `v3/implementation/adrs/ADR-051-infinite-context-compaction-bridge.md` | 39296 | `740423c11d19` |
| 62 | `v3/implementation/adrs/ADR-052-statusline-observability-system.md` | 20099 | `a531b3f7dd90` |
| 63 | `v3/implementation/adrs/ADR-053-agentdb-v3-controller-activation.md` | 31144 | `fa3f70064922` |
| 64 | `v3/implementation/adrs/ADR-054-rvf-powered-plugin-marketplace.md` | 24547 | `33b4111e9e9c` |
| 65 | `v3/implementation/adrs/ADR-055-agentdb-controller-bug-remediation.md` | 7433 | `a85b327bc8c3` |
| 66 | `v3/implementation/adrs/ADR-056-agentic-flow-v3-integration.md` | 14865 | `f084ce3caeb8` |
| 67 | `v3/implementation/adrs/ADR-057-rvf-native-storage-backend.md` | 54666 | `fa3007b5071e` |
| 68 | `v3/implementation/adrs/ADR-058-self-contained-ruflo-rvf-appliance.md` | 27355 | `6e8e9b0890d5` |
| 69 | `v3/implementation/adrs/ADR-059-bug-triage-2026-03.md` | 14666 | `8f05f4245a3c` |
| 70 | `v3/implementation/adrs/ADR-059-rvagent-wasm-integration.md` | 8778 | `2b5309bbebf1` |
| 71 | `v3/implementation/adrs/ADR-060-remaining-bugs-2026-03.md` | 15987 | `4c37adfa15d6` |
| 72 | `v3/implementation/adrs/ADR-061-deep-audit-findings-2026-03.md` | 10695 | `7268f0811394` |
| 73 | `v3/implementation/adrs/ADR-062-cross-platform-hook-commands-2026-03.md` | 4055 | `ae1280b32a08` |
| 74 | `v3/implementation/adrs/ADR-063-deep-capability-audit-v3519.md` | 8580 | `2c9e368fbc19` |
| 75 | `v3/implementation/adrs/ADR-064-stub-remediation-v3522.md` | 8429 | `6237641b4666` |
| 76 | `v3/implementation/adrs/ADR-065-external-pr-review-v3523.md` | 7863 | `5ada11a376e8` |
| 77 | `v3/implementation/adrs/ADR-066-v3524-audit-remediation.md` | 4319 | `46e60cdca646` |
| 78 | `v3/implementation/adrs/ADR-067-critical-issue-remediation-v3543.md` | 9973 | `302a753e76eb` |
| 79 | `v3/implementation/adrs/ADR-067-ruvector-wasm-utilization.md` | 4613 | `634b36a4b79c` |
| 80 | `v3/implementation/adrs/ADR-070-rvagent-wasm-completion.md` | 3854 | `ad14273d742c` |
| 81 | `v3/implementation/adrs/ADR-071-guidance-tools-mcp-fixes.md` | 5273 | `d0b57e44c756` |
| 82 | `v3/implementation/adrs/ADR-072-autopilot-persistent-completion.md` | 22963 | `dd0b7a32455f` |
| 83 | `v3/implementation/adrs/ADR-073-stub-tool-honesty-real-predictions.md` | 9929 | `c3857e8b52ee` |
| 84 | `v3/implementation/adrs/ADR-075-wire-learning-pipeline.md` | 2986 | `d4715a4f8de3` |
| 85 | `v3/implementation/adrs/ADR-076-claude-code-memory-bridge.md` | 5646 | `608352384d8e` |
| 86 | `v3/implementation/adrs/ADR-077-diskann-vector-backend.md` | 4026 | `eb45a73a1f1a` |
| 87 | `v3/implementation/adrs/ADR-078-agent-llm-federation-plugin.md` | 36869 | `1507d6d85f1d` |
| 88 | `v3/implementation/adrs/ADR-079-iot-cognitum-plugin.md` | 78924 | `5fe26c35c648` |
| 89 | `v3/implementation/adrs/ADR-080-codex-auto-detect-on-init.md` | 7325 | `37edbd42d4de` |
| 90 | `v3/implementation/adrs/ADR-STATUS-SUMMARY.md` | 29928 | `d1e77e0b96e2` |
| 91 | `v3/implementation/adrs/README.md` | 28240 | `d126e24d24ad` |
| 92 | `v3/implementation/adrs/SECURITY-REVIEW-SUMMARY.md` | 9856 | `c1ebca288c6c` |
| 93 | `v3/implementation/adrs/v3-adrs.md` | 23198 | `3dbf33f091e0` |
| 94 | `v3/implementation/architecture/AGENTIC-FLOW-INTEGRATION-ANALYSIS.md` | 46289 | `7e4e676e0f82` |
| 95 | `v3/implementation/architecture/SDK-ARCHITECTURE-ANALYSIS.md` | 86009 | `1901649a1dcc` |
| 96 | `v3/implementation/architecture/v3-assessment.md` | 44980 | `5d91f059f109` |
| 97 | `v3/implementation/hooks/CLI-REFERENCE.md` | 30329 | `3fecb0b94a9b` |
| 98 | `v3/implementation/hooks/MCP-TOOLS.md` | 12703 | `e7bf7b1775af` |
| 99 | `v3/implementation/hooks/README.md` | 19167 | `e2197b82316b` |
| 100 | `v3/implementation/hooks/STATUSLINE-DAEMONS.md` | 16238 | `fff39def5d39` |
| 101 | `v3/implementation/init/API.md` | 7792 | `decf099f4433` |
| 102 | `v3/implementation/init/COMPONENTS.md` | 6850 | `6bf01f48f492` |
| 103 | `v3/implementation/init/CONFIGURATION.md` | 7254 | `333290f1857f` |
| 104 | `v3/implementation/init/HOOKS.md` | 5823 | `14b0b3c8ab93` |
| 105 | `v3/implementation/init/README.md` | 3188 | `af3c9d79c55e` |
| 106 | `v3/implementation/integration/AGENTS-SKILLS-COMMANDS-HOOKS.md` | 21885 | `844c33c7e567` |
| 107 | `v3/implementation/integration/HOOKS-LEARNING-INTEGRATION.md` | 13343 | `faae09dad07c` |
| 108 | `v3/implementation/migration/MIGRATION-GUIDE.md` | 7442 | `c35488ae25dc` |
| 109 | `v3/implementation/migration/v3-migration-roadmap.md` | 30403 | `00e2487b724b` |
| 110 | `v3/implementation/optimization/V3-OPTIMIZATION-ROADMAP.md` | 11402 | `912b769416e0` |
| 111 | `v3/implementation/planning/CLAUDE-FLOW-V3-MASTER-PLAN.md` | 35718 | `ee32342af30b` |
| 112 | `v3/implementation/planning/LEARNING-OPTIMIZED-PLAN.md` | 28557 | `e9570fc84cf4` |
| 113 | `v3/implementation/planning/V3-OPTIMIZED-PLAN.md` | 27130 | `31b67cc484f3` |
| 114 | `v3/implementation/plugins/README.md` | 9673 | `b38febfe73ac` |
| 115 | `v3/implementation/reports/V2-COMPATIBILITY-REPORT.md` | 12010 | `bd3df3b2837b` |
| 116 | `v3/implementation/research/better-sqlite3-usage-inventory.md` | 15619 | `40b496faf38a` |
| 117 | `v3/implementation/research/sqljs-implementation-guide.md` | 32204 | `d3c91391a4c7` |
| 118 | `v3/implementation/research/windows-sqlite-sqljs-migration.md` | 23812 | `0d01ec7fe332` |
| 119 | `v3/implementation/research/windows-support-summary.md` | 7827 | `1b3f24c76d7a` |
| 120 | `v3/implementation/security/SECURITY_AUDIT_REPORT.md` | 19200 | `a273f8de6d41` |
| 121 | `v3/implementation/security/SECURITY_FIXES_CHECKLIST.md` | 17958 | `35c833e506ef` |
| 122 | `v3/implementation/security/SECURITY_SUMMARY.md` | 3659 | `4f4ccd724837` |
| 123 | `v3/implementation/swarm-plans/AGENT-SPECIFICATIONS.md` | 18949 | `054b9beb92a0` |
| 124 | `v3/implementation/swarm-plans/BENCHMARK-OPTIMIZATION.md` | 21655 | `38073a766a63` |
| 125 | `v3/implementation/swarm-plans/DEPLOYMENT-PLAN.md` | 16012 | `67b44a04b88e` |
| 126 | `v3/implementation/swarm-plans/GITHUB-ISSUE-TRACKING.md` | 17930 | `bcde4e4d2466` |
| 127 | `v3/implementation/swarm-plans/SWARM-OVERVIEW.md` | 15044 | `9f9c0ead53f1` |
| 128 | `v3/implementation/swarm-plans/TDD-LONDON-SCHOOL-PLAN.md` | 20927 | `a799cce155ee` |
| 129 | `v3/implementation/swarm-plans/hooks/STATUSLINE-DAEMON.md` | 7903 | `87643a661305` |
| 130 | `v3/implementation/v3-migration/BACKWARD-COMPATIBILITY.md` | 11313 | `39a69018599f` |
| 131 | `v3/implementation/v3-migration/CAPABILITY-GAP-ANALYSIS.md` | 13138 | `f7440c487c69` |
| 132 | `v3/implementation/v3-migration/CLI-MIGRATION.md` | 12715 | `84d6223b1f3d` |
| 133 | `v3/implementation/v3-migration/HIVE-MIND-MIGRATION.md` | 9896 | `0d0bacded964` |
| 134 | `v3/implementation/v3-migration/HOOKS-MIGRATION.md` | 14006 | `1e0889eaa34f` |
| 135 | `v3/implementation/v3-migration/MCP-TOOLS-MIGRATION.md` | 15451 | `c7bd795db637` |
| 136 | `v3/implementation/v3-migration/MEMORY-NEURAL-MIGRATION.md` | 12967 | `59acd34ecebb` |
| 137 | `v3/implementation/v3-migration/MIGRATION.md` | 30620 | `16612d7ff76e` |
| 138 | `v3/implementation/v3-migration/README.md` | 3726 | `d6e898c5bb58` |

**Totals:** 138 tracked files, 2579893 bytes.

## 3. plugins/

Immediate plugin directories observed: **48**. Tracked recursive files across all: 2379. `plugins/README.md` line 3 headline states **32** plugins; line 92 states "Full stack | All 32 plugins"; line 142 states "across the 32 plugins". **Observed 48 vs headline 32.** Also `plugins/README.md` is a blob and `plugins/.gitattributes` is a blob (not counted).

| Plugin dir | Tracked files | .claude-plugin/plugin.json | .mcp.json | hooks/ files | agents/ files | commands/ files | skills/ files | scripts/ files |
|---|---:|---|---|---:|---:|---:|---:|---:|
| `ruflo-adr` | 43 | yes | no | 10 | 1 | 1 | 5 | 17 |
| `ruflo-agent` | 35 | yes | no | 9 | 9 | 2 | 5 | 1 |
| `ruflo-agentdb` | 33 | yes | no | 13 | 1 | 2 | 2 | 2 |
| `ruflo-agntcy` | 25 | yes | no | 7 | 0 | 0 | 1 | 1 |
| `ruflo-ai-team` | 88 | yes | yes | 7 | 4 | 6 | 6 | 2 |
| `ruflo-aidefence` | 20 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-arena` | 37 | yes | no | 7 | 0 | 1 | 0 | 1 |
| `ruflo-autopilot` | 21 | yes | no | 8 | 1 | 2 | 2 | 1 |
| `ruflo-bbs-federation` | 16 | yes | no | 8 | 0 | 0 | 1 | 1 |
| `ruflo-browser` | 30 | yes | no | 8 | 1 | 1 | 10 | 3 |
| `ruflo-business-pods` | 25 | yes | no | 8 | 0 | 0 | 1 | 3 |
| `ruflo-chatgpt-federation` | 27 | yes | no | 8 | 0 | 0 | 0 | 2 |
| `ruflo-console` | 811 | yes | no | 379 | 0 | 0 | 3 | 24 |
| `ruflo-core` | 41 | yes | yes | 1 | 4 | 2 | 5 | 24 |
| `ruflo-cost-tracker` | 95 | yes | no | 1 | 1 | 1 | 24 | 47 |
| `ruflo-daa` | 20 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-ddd` | 24 | yes | no | 10 | 1 | 1 | 3 | 1 |
| `ruflo-deepseek-harness` | 22 | yes | no | 8 | 1 | 1 | 2 | 4 |
| `ruflo-docs` | 20 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-federation` | 22 | yes | no | 8 | 1 | 1 | 3 | 1 |
| `ruflo-goals` | 32 | yes | no | 9 | 4 | 1 | 5 | 6 |
| `ruflo-graph-intelligence` | 53 | yes | no | 10 | 0 | 0 | 1 | 1 |
| `ruflo-intelligence` | 24 | yes | no | 9 | 1 | 2 | 3 | 1 |
| `ruflo-iot-cognitum` | 28 | yes | no | 9 | 4 | 1 | 5 | 1 |
| `ruflo-jujutsu` | 19 | yes | no | 6 | 1 | 1 | 2 | 1 |
| `ruflo-knowledge-graph` | 19 | yes | no | 6 | 1 | 1 | 2 | 1 |
| `ruflo-loop-workers` | 20 | yes | no | 6 | 1 | 2 | 2 | 1 |
| `ruflo-market-data` | 19 | yes | no | 6 | 1 | 1 | 2 | 1 |
| `ruflo-metaharness` | 68 | yes | no | 6 | 1 | 1 | 13 | 40 |
| `ruflo-migrations` | 20 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-mods` | 100 | yes | no | 65 | 0 | 0 | 0 | 4 |
| `ruflo-music` | 26 | yes | no | 8 | 2 | 1 | 7 | 1 |
| `ruflo-neural-trader` | 50 | yes | no | 8 | 4 | 1 | 9 | 2 |
| `ruflo-observability` | 20 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-plugin-creator` | 29 | yes | no | 5 | 1 | 1 | 3 | 3 |
| `ruflo-protector` | 27 | yes | no | 14 | 0 | 0 | 0 | 2 |
| `ruflo-rag-memory` | 24 | yes | no | 9 | 1 | 2 | 2 | 1 |
| `ruflo-ruos` | 37 | yes | no | 4 | 1 | 4 | 1 | 12 |
| `ruflo-rure` | 14 | yes | no | 0 | 1 | 1 | 1 | 2 |
| `ruflo-ruvector` | 24 | yes | no | 9 | 1 | 1 | 4 | 1 |
| `ruflo-ruvllm` | 23 | yes | no | 9 | 1 | 1 | 3 | 1 |
| `ruflo-rvf` | 22 | yes | no | 9 | 1 | 1 | 2 | 1 |
| `ruflo-security-audit` | 21 | yes | no | 8 | 1 | 1 | 2 | 1 |
| `ruflo-sparc` | 25 | yes | no | 10 | 1 | 1 | 3 | 1 |
| `ruflo-swarm` | 50 | yes | no | 20 | 2 | 2 | 2 | 3 |
| `ruflo-testgen` | 23 | yes | no | 7 | 1 | 1 | 3 | 3 |
| `ruflo-workflows` | 47 | yes | no | 8 | 3 | 8 | 5 | 14 |
| `ruflo-x-gateway` | 60 | yes | yes | 7 | 0 | 0 | 0 | 2 |

Counts for hooks/agents/commands/skills/scripts are recursive file counts under those immediate subdirectories, not item counts. `ruflo-ai-team` and `ruflo-x-gateway` also contain a `directory/` subtree (with its own `.claude-plugin/plugin.json` and `.mcp.json`); their marketplace `source` points at that subtree.

## 4. .claude-plugin/marketplace.json

Entries: **49**. Of these, 46 use a local relative `source` path (`./plugins/...`; two point into a `directory/` subfolder); 3 use an external `git-subdir` object (`agentic-qe-fleet`, `agentdb`, `agentic-flow`).

Plugin directories under `plugins/` with no marketplace entry: `ruflo-chatgpt-federation`, `ruflo-rure` (48 dirs vs 46 local entries).

| # | name | source (verbatim) |
|---:|---|---|
| 1 | `ruflo-core` | `./plugins/ruflo-core` |
| 2 | `ruflo-ai-team` | `./plugins/ruflo-ai-team/directory` |
| 3 | `ruflo-x-gateway` | `./plugins/ruflo-x-gateway/directory` |
| 4 | `ruflo-deepseek-harness` | `./plugins/ruflo-deepseek-harness` |
| 5 | `ruflo-swarm` | `./plugins/ruflo-swarm` |
| 6 | `ruflo-loop-workers` | `./plugins/ruflo-loop-workers` |
| 7 | `ruflo-security-audit` | `./plugins/ruflo-security-audit` |
| 8 | `ruflo-rag-memory` | `./plugins/ruflo-rag-memory` |
| 9 | `ruflo-testgen` | `./plugins/ruflo-testgen` |
| 10 | `agentic-qe-fleet` | {"source": "git-subdir", "url": "https://github.com/proffesor-for-testing/agentic-qe.git", "path": "plugins/agentic-qe-fleet", "ref": "v3.15.17", "sha": "b177b2315521376b83f2eed40e4994fd7581d067"} |
| 11 | `agentdb` | {"source": "git-subdir", "url": "https://github.com/ruvnet/agentdb.git", "path": "plugins/agentdb", "ref": "main", "sha": "27678c302e6c70d6db800c9ad1259b41800f420e"} |
| 12 | `agentic-flow` | {"source": "git-subdir", "url": "https://github.com/ruvnet/agentic-flow.git", "path": "plugins/agentic-flow", "ref": "main", "sha": "d19737b8574c956d17d695f09113e8b445d965b0"} |
| 13 | `ruflo-docs` | `./plugins/ruflo-docs` |
| 14 | `ruflo-autopilot` | `./plugins/ruflo-autopilot` |
| 15 | `ruflo-intelligence` | `./plugins/ruflo-intelligence` |
| 16 | `ruflo-agentdb` | `./plugins/ruflo-agentdb` |
| 17 | `ruflo-aidefence` | `./plugins/ruflo-aidefence` |
| 18 | `ruflo-protector` | `./plugins/ruflo-protector` |
| 19 | `ruflo-browser` | `./plugins/ruflo-browser` |
| 20 | `ruflo-jujutsu` | `./plugins/ruflo-jujutsu` |
| 21 | `ruflo-agent` | `./plugins/ruflo-agent` |
| 22 | `ruflo-workflows` | `./plugins/ruflo-workflows` |
| 23 | `ruflo-daa` | `./plugins/ruflo-daa` |
| 24 | `ruflo-ruvllm` | `./plugins/ruflo-ruvllm` |
| 25 | `ruflo-rvf` | `./plugins/ruflo-rvf` |
| 26 | `ruflo-plugin-creator` | `./plugins/ruflo-plugin-creator` |
| 27 | `ruflo-goals` | `./plugins/ruflo-goals` |
| 28 | `ruflo-adr` | `./plugins/ruflo-adr` |
| 29 | `ruflo-cost-tracker` | `./plugins/ruflo-cost-tracker` |
| 30 | `ruflo-ddd` | `./plugins/ruflo-ddd` |
| 31 | `ruflo-federation` | `./plugins/ruflo-federation` |
| 32 | `ruflo-graph-intelligence` | `./plugins/ruflo-graph-intelligence` |
| 33 | `ruflo-iot-cognitum` | `./plugins/ruflo-iot-cognitum` |
| 34 | `ruflo-knowledge-graph` | `./plugins/ruflo-knowledge-graph` |
| 35 | `ruflo-market-data` | `./plugins/ruflo-market-data` |
| 36 | `ruflo-migrations` | `./plugins/ruflo-migrations` |
| 37 | `ruflo-neural-trader` | `./plugins/ruflo-neural-trader` |
| 38 | `ruflo-observability` | `./plugins/ruflo-observability` |
| 39 | `ruflo-ruvector` | `./plugins/ruflo-ruvector` |
| 40 | `ruflo-sparc` | `./plugins/ruflo-sparc` |
| 41 | `ruflo-metaharness` | `./plugins/ruflo-metaharness` |
| 42 | `ruflo-arena` | `./plugins/ruflo-arena` |
| 43 | `ruflo-agntcy` | `./plugins/ruflo-agntcy` |
| 44 | `ruflo-bbs-federation` | `./plugins/ruflo-bbs-federation` |
| 45 | `ruflo-business-pods` | `./plugins/ruflo-business-pods` |
| 46 | `ruflo-music` | `./plugins/ruflo-music` |
| 47 | `ruflo-mods` | `./plugins/ruflo-mods` |
| 48 | `ruflo-ruos` | `./plugins/ruflo-ruos` |
| 49 | `ruflo-console` | `./plugins/ruflo-console` |

## 5. Requested-name checklist

The brief says "30 names". Actual count listed: **27**.

| Requested name | Candidate source | Lookup issue |
|---|---|---|
| `ruflo-core` | local `plugins/ruflo-core` (marketplace: `./plugins/ruflo-core`) | none |
| `ruflo-swarm` | local `plugins/ruflo-swarm` (marketplace: `./plugins/ruflo-swarm`) | none |
| `ruflo-autopilot` | local `plugins/ruflo-autopilot` (marketplace: `./plugins/ruflo-autopilot`) | none |
| `ruflo-loop-workers` | local `plugins/ruflo-loop-workers` (marketplace: `./plugins/ruflo-loop-workers`) | none |
| `ruflo-workflows` | local `plugins/ruflo-workflows` (marketplace: `./plugins/ruflo-workflows`) | none |
| `ruflo-agentdb` | local `plugins/ruflo-agentdb` (marketplace: `./plugins/ruflo-agentdb`) | none |
| `ruflo-ruvector` | local `plugins/ruflo-ruvector` (marketplace: `./plugins/ruflo-ruvector`) | none |
| `ruflo-knowledge-graph` | local `plugins/ruflo-knowledge-graph` (marketplace: `./plugins/ruflo-knowledge-graph`) | none |
| `ruflo-intelligence` | local `plugins/ruflo-intelligence` (marketplace: `./plugins/ruflo-intelligence`) | none |
| `ruflo-adr` | local `plugins/ruflo-adr` (marketplace: `./plugins/ruflo-adr`) | none |
| `ruflo-ddd` | local `plugins/ruflo-ddd` (marketplace: `./plugins/ruflo-ddd`) | none |
| `ruflo-sparc` | local `plugins/ruflo-sparc` (marketplace: `./plugins/ruflo-sparc`) | none |
| `ruflo-security-audit` | local `plugins/ruflo-security-audit` (marketplace: `./plugins/ruflo-security-audit`) | none |
| `ruflo-aidefence` | local `plugins/ruflo-aidefence` (marketplace: `./plugins/ruflo-aidefence`) | none |
| `ruflo-protector` | local `plugins/ruflo-protector` (marketplace: `./plugins/ruflo-protector`) | none |
| `ruflo-testgen` | local `plugins/ruflo-testgen` (marketplace: `./plugins/ruflo-testgen`) | none |
| `ruflo-browser` | local `plugins/ruflo-browser` (marketplace: `./plugins/ruflo-browser`) | none |
| `agentic-qe-fleet` | external git-subdir `https://github.com/proffesor-for-testing/agentic-qe.git` path `plugins/agentic-qe-fleet` ref `v3.15.17` sha `b177b2315521376b83f2eed40e4994fd7581d067` | no local dir; external only |
| `ruflo-docs` | local `plugins/ruflo-docs` (marketplace: `./plugins/ruflo-docs`) | none |
| `ruflo-ruvllm` | local `plugins/ruflo-ruvllm` (marketplace: `./plugins/ruflo-ruvllm`) | none |
| `ruflo-agent` | local `plugins/ruflo-agent` (marketplace: `./plugins/ruflo-agent`) | none |
| `ruflo-plugin-creator` | local `plugins/ruflo-plugin-creator` (marketplace: `./plugins/ruflo-plugin-creator`) | none |
| `ruflo-migrations` | local `plugins/ruflo-migrations` (marketplace: `./plugins/ruflo-migrations`) | none |
| `ruflo-observability` | local `plugins/ruflo-observability` (marketplace: `./plugins/ruflo-observability`) | none |
| `ruflo-goals` | local `plugins/ruflo-goals` (marketplace: `./plugins/ruflo-goals`) | none |
| `ruflo-federation` | local `plugins/ruflo-federation` (marketplace: `./plugins/ruflo-federation`) | none |
| `ruflo-iot-cognitum` | local `plugins/ruflo-iot-cognitum` (marketplace: `./plugins/ruflo-iot-cognitum`) | none |

`agentic-qe-fleet` is the only requested name with no local directory; it resolves only as an external git-subdir marketplace source. All other 26 names resolve to a local `plugins/<name>/` directory and a matching marketplace entry.

## 6. Owner map (v3/implementation immediate entries)

| Entry | Task | Unowned? |
|---|---|---|
| `PLUGIN_INTEGRATION.md` | T2.01 | NO |
| `README.md` | T2.02 | NO |
| `adrs` | T2.03 | NO |
| `architecture` | T2.04 | NO |
| `hooks` | T2.05 | NO |
| `init` | T2.06 | NO |
| `integration` | T2.07 | NO |
| `migration` | T2.08 | NO |
| `optimization` | T2.09 | NO |
| `planning` | T2.10 | NO |
| `plugins` | T2.11 | NO |
| `reports` | T2.12 | NO |
| `research` | T2.13 | NO |
| `security` | T2.14 | NO |
| `swarm-plans` | T2.15 | NO |
| `v3-migration` | T2.16 | NO |

Every immediate entry has an owner. No unowned entries.

