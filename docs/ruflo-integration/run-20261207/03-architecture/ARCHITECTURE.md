# T3: Architecture and installation plan (ruflo plugins → SOKKARY-Engine)

- Task: T3. Independent reviewer: V3. Date: 2026-12-07.
- Inputs: `00-baseline/*`, `01-extraction/*`, `02-validation/*`, `04-install/*` (validators win where they corrected a worker), plus the destination files named below, read in place.
- Pins: ruvnet/ruflo `097b09ae850a71b8fda938f49469e35b9c1f8d91`, proffesor-for-testing/agentic-qe `b177b2315521376b83f2eed40e4994fd7581d067` (`LEDGER.md`; `04-install/agentic-qe-fleet-PROVENANCE.txt`). Claude Code under test: `2.1.339` (`02-validation/V2L-loading.md`).
- Abbreviations: `RUN` = `docs/ruflo-integration/run-20261207/`; `SRC` = the read-only upstream checkout `/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src` (scratch; facts quoted from it are re-checkable with `git -C SRC show HEAD:<path>`).
- Labels: **VERIFIED** = reproduced by a validator or by a read-only command in this task; **DERIVED** = read from shipped code but not executed; **UNVERIFIED** = not proven.

---

## 1. Upstream tree (relevant slice)

```
ruvnet/ruflo @ 097b09ae
├── .claude-plugin/
│   ├── marketplace.json          name "ruflo"; 49 entries: 46 local + 3 git-subdir   [V1 #13-15]
│   ├── plugin.json, README.md, docs/, hooks/, scripts/   (repo root is itself a plugin; not vendored)
├── package.json                  name claude-flow 3.85.0, bin {claude-flow}, node >=20  [SRC package.json]
├── ruflo/package.json            name ruflo 3.85.0, bin {ruflo: bin/ruflo.js}, dep @claude-flow/cli [SRC]
├── v3/@claude-flow/cli/package.json  @claude-flow/cli 3.85.0, bins {cli, claude-flow, claude-flow-mcp} [SRC; V2d R1]
├── v3/implementation/            16 entries (2 blobs + 14 trees), 138 files, 2,579,893 bytes [V1 #2-5]
│   ├── PLUGIN_INTEGRATION.md  README.md                         → T2.01, T2.02
│   └── adrs/ architecture/ hooks/ init/ integration/ migration/ optimization/
│       planning/ plugins/ reports/ research/ security/ swarm-plans/ v3-migration/  → T2.03..T2.16
└── plugins/                      48 dirs (+README.md, .gitattributes), 2,379 files [V1 #8-9]
    ├── 26 vendored here: ruflo-{adr,agent,agentdb,aidefence,autopilot,browser,core,ddd,docs,
    │   federation,goals,intelligence,iot-cognitum,knowledge-graph,loop-workers,migrations,
    │   observability,plugin-creator,protector,ruvector,ruvllm,security-audit,sparc,swarm,
    │   testgen,workflows}                                         [V1 #18; T4V]
    ├── NOT vendored but still enabled by this project: ruflo-mods (100 files), ruflo-console (811 files,
    │   379 under hooks/)                                          [coverage-manifest L228, L246]
    ├── NOT vendored, not referenced: ruflo-{agntcy,ai-team,arena,bbs-federation,business-pods,
    │   chatgpt-federation,cost-tracker,daa,deepseek-harness,graph-intelligence,jujutsu,market-data,
    │   metaharness,music,neural-trader,rag-memory,ruos,rure,rvf,x-gateway}
    └── no marketplace entry: ruflo-chatgpt-federation, ruflo-rure   [V1 #16]

External (git-subdir entries in the ruflo marketplace)
├── agentic-qe-fleet  proffesor-for-testing/agentic-qe.git  plugins/agentic-qe-fleet
│                     ref v3.15.17 = b177b231… (ls-remote matched)   VENDORED   [PROVENANCE.txt; V2P §2]
├── agentdb           ruvnet/agentdb.git     ref main @27678c30   not vendored  [SRC marketplace.json]
└── agentic-flow      ruvnet/agentic-flow.git ref main @d19737b8  not vendored  [SRC marketplace.json]
```

Stale upstream counts: `plugins/README.md` says 32 plugins; the tree holds 48 and the marketplace 49 (V1 notes). The brief expected 15 implementation entries and 30 plugin names; reality is 16 and 27 (V1 #2, #17).

---

## 2. Destination tree (`/home/user/SOKKARY-Engine`)

Owner legend: **UV** upstream-vendored (byte-identical copy), **IA** integration-authored (written for this project), **RG** ruflo-runtime-generated, **U** user/project-authored. Discovery legend: how Claude Code finds it. Scope: P = project, U = user.

| Path | Owner | Discovery by Claude Code | Scope |
|---|---|---|---|
| `CLAUDE.md` | U (ruflo-init template, edited) | auto-loaded memory file at session start | P |
| `AGENTS.md`, `README.md` | U | not loaded by Claude Code (UNVERIFIED for AGENTS.md: a built-in `cc-plugin-agents-md` exists in `~/.claude/plugins/store/`) | P |
| `.claude/settings.json` | U + IA (`enabledPlugins`, `extraKnownMarketplaces` added by commit `fa5d9fd`) | project settings; plugin keys honoured only when the project is trusted [V2L b1/b2] | P |
| `.claude/agents/` (60 files, 19 categories: analysis architecture browser consensus core custom data development devops documentation github optimization sona sparc specialized swarm templates testing v3) | U (catalog from `d965c51`) | project agents, unprefixed names, loaded even when untrusted [T2.L Q2, Q5; V1 #21-24] | P |
| `.claude/skills/` (33 dirs, 32 with `SKILL.md`; `dual-mode` has none) | U | project skills, unprefixed [V2P §3c] | P |
| `.claude/commands/` (108 files, 16 subdirs + 3 top-level .md) | U | project commands, namespaced by subdir (`swarm:swarm-init`) [V2P §3c] | P |
| `.claude/helpers/` (~45 scripts; `helpers.manifest.json` version 3.85.0) | RG (ruflo init) | not discovered; invoked by `settings.json` hooks and statusLine | P |
| `.claude/statusline*.{sh,mjs}`, `statusline-command.sh`, `proven-config.json`, `.proven-config-version` | RG/U | statusLine uses `.claude/helpers/statusline.cjs` only | P |
| `.mcp.json` → server `claude-flow` = `bash scripts/ruflo-bun.sh mcp start` | U/IA | project MCP file; enabled via `enabledMcpjsonServers: ["claude-flow"]` | P |
| `.plugins/.claude-plugin/marketplace.json` (name `ruflo-local`, 27 entries, `source: ./<name>`) | IA | via `extraKnownMarketplaces.ruflo-local` = `{"source":"directory","path":"./.plugins"}` when trusted, or ignored and children loaded by `--plugin-dir ./.plugins` [T2.L Q2-Q3; T4V] | P |
| `.plugins/<27 plugins>/` (816 files) | UV | read in place, no cache copy [T2.L Q4; V2L d] | P |
| `.claude-flow/` (`config.yaml`, `install-manifest.json`, `harness-active-policy.json`, `memory-package.json`, `neural/`, `security/` tracked; `agents/ swarm/ data/ logs/ sessions/ metrics/ policy/ daemon*` untracked or ignored) | RG | not discovered by Claude Code; read by ruflo CLI, MCP server, helpers, and plugin hooks (`.claude-flow/<x>-mod/status.json`) [V2P §2] | P |
| `.swarm/` (`agentdb-memory.db*`, `ewc-fisher.json`, `model-router-state.json`, `backups/`) | RG | not discovered; ruflo memory backend. Only the two JSON files are tracked (`.gitignore`) | P |
| `.harness/mcp-policy.json` | U (copied from ruflo main, policyVersion 2) | not discovered; read by the ruflo MCP server when `RUFLO_MCP_ENFORCE_POLICY=1` | P |
| `scripts/session-bootstrap.sh` (draft v0.1) | IA | not discovered; run by the environment setup (UNVERIFIED wiring) | P |
| `scripts/ruflo-bun.sh` (`exec bunx ruflo@latest "$@"`, fresh cache each run) | IA | invoked by `.mcp.json` and the SessionStart hook | P |
| `scripts/session-context.sh`, `scripts/memory-sync.sh` | IA | session-context prints context (not wired in `settings.json` at this commit) | P |
| `docs/ruflo-integration/run-20261207/` | IA | not discovered | P |
| `config/`, `src/`, `tests/` (placeholders + `tests/config-check.sh`) | U | not discovered | P |
| `~/.claude.json` `projects{}` (currently **empty**) | Claude Code | trust store; key `projects["<abs root>"].hasTrustDialogAccepted` | U |
| `~/.claude/plugins/{installed_plugins.json, known_marketplaces.json, cache/, marketplaces/}` | Claude Code | plugin registry; `installed_plugins.json` currently `[]`, no `known_marketplaces.json` | U |

Observed now (read-only, this task): `~/.claude.json` has no `projects` and no user `mcpServers`; `~/.claude/settings.json` is `{}`. So in this container the project is **not trusted** and `session-bootstrap.sh` has not registered anything.

### 2a. `.plugins/` with each plugin's actual immediate children (`find .plugins/<p> -maxdepth 1`)

```
.plugins/
├── .claude-plugin/marketplace.json
├── agentic-qe-fleet/      .claude-plugin .gitignore .mcp.json CHANGELOG.md README.md agents commands docs hooks scripts skills tests tsconfig.json
├── ruflo-core/            .claude-plugin .mcp.json CHANGELOG.md README.md agents commands docs hooks scripts skills
├── ruflo-protector/       .claude-plugin .codex-plugin CHANGELOG.md README.md hooks scripts tests tsconfig.json
├── ruflo-plugin-creator/  .claude-plugin .codex-plugin CHANGELOG.md README.md agents commands docs hooks scripts skills templates tests tsconfig.json
├── ruflo-swarm/           .claude-plugin .codex-plugin .gitignore CHANGELOG.md README.md agents commands docs hooks scripts skills tests tsconfig.json
├── ruflo-adr/ ruflo-ddd/ ruflo-iot-cognitum/
│                          .claude-plugin .codex-plugin CHANGELOG.md README.md REFERENCE.md agents commands docs hooks scripts skills tests tsconfig.json
└── ruflo-agent/ ruflo-agentdb/ ruflo-aidefence/ ruflo-autopilot/ ruflo-browser/ ruflo-docs/ ruflo-federation/
    ruflo-goals/ ruflo-intelligence/ ruflo-knowledge-graph/ ruflo-loop-workers/ ruflo-migrations/
    ruflo-observability/ ruflo-ruvector/ ruflo-ruvllm/ ruflo-security-audit/ ruflo-sparc/ ruflo-testgen/ ruflo-workflows/
                           .claude-plugin .codex-plugin CHANGELOG.md README.md agents commands docs hooks scripts skills tests tsconfig.json
```

Discovery inside a plugin: `agents/*.md`, `commands/**/*.md`, `skills/*/SKILL.md`, `hooks/hooks.json` (ruflo-core: command-hook event map; the other 26: `{"modules":["./register.ts"]}` function hooks), and `.mcp.json` (ruflo-core, agentic-qe-fleet only) [V2P §1]. `.codex-plugin/`, `tests/`, `docs/`, `tsconfig.json` are not used by Claude Code (Codex host only / dev only, DERIVED from V2P §1 notes). Totals: 56 agents, 48 commands, 94 skills [V2P §3].

---

## 3. Discovery and load sequence (fresh session)

1. **Start directory.** Claude Code must start at the repo root `/home/user/SOKKARY-Engine`. A subdirectory cwd did not load directory-marketplace plugins, even when trusted [T2.L Q2 subdir runs].
2. **Settings merge.** User `~/.claude/settings.json` + project `.claude/settings.json` (+ `settings.local.json` if present).
3. **Trust gate.** Claude Code checks `~/.claude.json` → `projects["/home/user/SOKKARY-Engine"].hasTrustDialogAccepted == true`. The key must be the **exact absolute project-root path**; trusting a parent directory did not count in `-p` mode [V2L b3, refinement 1]. There is no CLI flag that grants trust [V2L "Non-interactive trust method"].
   - **Interactive:** the trust dialog appears; accepting it presumably writes the same key (UNVERIFIED; T2.L Q2 last paragraph).
   - **Headless `-p`:** the dialog is skipped. If untrusted, `extraKnownMarketplaces` and `enabledPlugins` are ignored **silently**, exit 0, `plugins: []`, `mcp_servers: []` [V2L b1; T2.L Q2].
4. **Always loaded, trusted or not:** project `.claude/agents`, `.claude/skills`, `.claude/commands` [T2.L Q2 "project-level .claude/agents are loaded even when untrusted"], and CLAUDE.md. Project `.mcp.json` servers and project hooks under an untrusted `-p` run: UNVERIFIED (not tested by T2.L/V2L).
5. **Marketplace resolution (trusted).** `ruflo-local` → `./.plugins` resolved to an absolute path and recorded in `~/.claude/plugins/known_marketplaces.json`; `installed_plugins.json` stays empty; nothing is copied [V2L b2; T2.L Q2]. The github marketplace `ruflo` (`ruvnet/ruflo`) is cloned only by an interactive trusted start; a headless start on a fresh config loads nothing from it (upstream `SRC:plugins/ruflo-mods/README.md` "What loads"; not run here, UNVERIFIED in this env).
6. **Plugin load.** For each `enabledPlugins` key `<name>@ruflo-local: true`: read `.plugins/<name>/` in place; register agents/skills/commands as `<plugin>:<item>`; start `.mcp.json` servers as `plugin:<plugin>:<server>` (status `pending` at init); register `hooks/hooks.json` [V2L b2, e].
7. **Function hooks.** `register.ts` modules execute on the function-hook engine; this is active in 2.1.339 (V2L e: `/adr-mod` registered at runtime by `ruflo-adr/hooks/register.ts:35`, present when trusted, absent when untrusted). Their `session.start` handlers then run.
8. **Project hooks fire:** `SessionStart` → `hook-handler.cjs session-restore`, `auto-memory-hook.mjs import`, `bash scripts/ruflo-bun.sh daemon start` (`.claude/settings.json`).
9. **MCP connect.** `claude-flow` from `.mcp.json` (`bunx ruflo@latest mcp start`, fresh download each time per `scripts/ruflo-bun.sh:L27-32`) and, when trusted, `plugin:ruflo-core:ruflo` (`node ${CLAUDE_PLUGIN_ROOT}/scripts/mcp-launch.cjs`) [V2P §1].
10. **Edits** under `.plugins/<name>` take effect at the next session or `/reload-plugins`; no reinstall [T2.L Q4; V2L d].

**Untrusted checkout fallback.** `claude --plugin-dir ./.plugins` loads every child plugin as `<name>@inline`, ignores `marketplace.json` and `enabledPlugins`, needs no trust, applies to that session only [V2L c; T2.L Q3]. It loads **all 27**, so it does not honour a selective `enabledPlugins` list; for a subset, repeat `--plugin-dir ./.plugins/<name>` [T2.L Q3].

---

## 4. Project agents vs plugin agents; the `mcp__plugin_ruflo-core_ruflo__` prefix

- **Naming.** Project agents are unprefixed (`coder`, `pr-manager`); plugin agents are `<plugin>:<name>` (`ruflo-core:coder`, `ruflo-testgen:tester`). Same base names coexist with no error or shadowing [T2.L Q5]. Which one a bare "coder" prompt selects is UNVERIFIED [T2.L Q5]. No same-type collision between the 56 plugin agents and the project's agents [V2P §3c].
- **The 21 project agents** that reference `mcp__plugin_ruflo-core_ruflo__*` (280 references) [V1 #25; agent-catalog L136]: `github/{code-review-swarm,github-modes,issue-tracker,pr-manager,release-manager,repo-architect,sync-coordinator}`, `swarm/{adaptive,hierarchical,mesh}-coordinator`, `v3/{aidefence-guardian,claims-authorizer,collective-intelligence-coordinator,ddd-domain-expert,performance-engineer,pii-detector,reasoningbank-learner,security-architect-aidefence,security-architect,swarm-memory-manager,v3-integration-architect}`. Only `github/github-modes.md:L4` puts them in a frontmatter `tools:` allow-list; the other 20 use them in body text or tool lists described in prose [this task: `grep '^tools:.*mcp__plugin_ruflo-core'` = 1 file; agent-catalog L149].
- **Does the prefix match?** Vendored `.plugins/ruflo-core/.mcp.json` declares server **`ruflo`**; Claude Code registers it as **`plugin:ruflo-core:ruflo`** [V2L b2, e]. Claude Code's tool names are `mcp__<server>__<tool>` with `:` normalised to `_`, giving `mcp__plugin_ruflo-core_ruflo__<tool>`. **Match: yes (DERIVED).** Corroboration: the vendored plugins themselves use exactly this prefix 965 times, and agentic-qe-fleet uses `mcp__plugin_agentic-qe-fleet_agentic-qe__` for its documented server `plugin:agentic-qe-fleet:agentic-qe` [this task grep over `.plugins`; V2P §2 agentic-qe README:L20]. The literal tool list was never observed at runtime (the server was `pending` in every probe), so the final string is UNVERIFIED by execution.
- **Consequences.**
  - When ruflo-core is not loaded (untrusted, or `-p` without `--plugin-dir`), these 21 agents name tools that do not exist; `github-modes` is reduced to `Bash, TodoWrite, Read, Write`.
  - The project's `permissions.allow` lists `mcp__claude-flow__*`, `mcp__ruv-swarm__*`, `mcp__flow-nexus__*` but **not** `mcp__plugin_ruflo-core_ruflo__*`, so plugin-server calls will prompt (DERIVED from `.claude/settings.json`).
  - CLAUDE.md and `.harness/mcp-policy.json` talk about `mcp__claude-flow__*`; the agents and plugins talk about `mcp__plugin_ruflo-core_ruflo__*`. Two names for one tool surface (see §6).
  - 2 stray references `mcp__plugin_ruflo_core_ruflo__` (underscore form) exist in the vendored plugins; they cannot match the server name (DERIVED; this task grep). Upstream content, left unchanged.

---

## 5. External dependencies not inside the copied plugins

Environment facts (this task, read-only): `node` = `/opt/node22/bin/node` **v22.23.5**; `npx` = `/opt/node22/bin/npx`; `bun` = `/root/.bun/bin/bun` **1.4.4**; `claude` 2.1.339; **`ruflo` not on PATH; `claude-flow` not on PATH**. Package registries are reachable by default in cloud environments (environment default; individual hosts below not probed: UNVERIFIED).

| Plugin | Needs (outside the plugin dir) | Satisfied here? |
|---|---|---|
| ruflo-core | `node` (MCP launcher + hook shim). MCP: a built `@claude-flow/cli` (`bin/cli.js` + `dist/src/index.js`) found via `~/.claude/plugins/marketplaces/ruflo/bin/cli.js`, ancestor `node_modules`, or `<PATH dir>/../lib/node_modules`; else **`npx -y @claude-flow/cli@latest mcp start`** (unpinned). Hooks: `ruflo` or `claude-flow` on PATH, else `npx --prefer-offline --yes ruflo@latest`. Env: `RUFLO_MCP_CLI_OVERRIDE`, `RUFLO_MCP_SKIP_NPX`, `CLAUDE_FLOW_CWD`, `RUFLO_HOOK_SKIP_NPX`, `RUFLO_DISABLE_HOOK_DEDUP`, `RUFLO_HOOK_DEDUP_DIR`, `CLAUDE_PROJECT_DIR`; witness `RUFLO_WITNESS_SEED`, `WITNESS_ED25519_ROOT`, `RUFLO_WITNESS_PUBLIC_KEY`. Host: registry.npmjs.org [V2P §2 ruflo-core] | node yes. No local CLI: every MCP start and hook call falls back to **npx @latest** (network, slow). A bun global install of ruflo puts the CLI under `~/.bun/install/global/node_modules`, which the launcher's `<bin>/../lib/node_modules` probe does not cover (DERIVED from `.plugins/ruflo-core/scripts/mcp-launch.cjs:L104-143`); the hook shim would find `ruflo` on PATH if `~/.bun/bin` is on Claude Code's PATH (UNVERIFIED) |
| agentic-qe-fleet | Node **>= 22.13.0** + `npx`; `npx -y agentic-qe@3.15.17 mcp`; userConfig → `AQE_LLM_PROVIDER`, `AQE_MAX_BUDGET_USD`, `AQE_MEMORY_BACKEND`; network on first start; writes `.agentic-qe/memory.db` [V2P §2] | Node 22.23.5 satisfies. How `${user_config.*}` is filled for a directory-marketplace plugin that was never `install`ed: UNVERIFIED |
| ruflo-browser | Playwright (via ruflo-core `browser_*` tools), `agent-browser` CLI or `npx --yes agent-browser`, `npx -y ruvector@0.3.12`, `npx -y @claude-flow/cli@latest memory`, `page-agent` (declared nowhere); 10 live sites in `scripts/SITES.txt` [V2P §2] | No Playwright or agent-browser installed (UNVERIFIED; not probed) |
| ruflo-ruvector | `npx -y ruvector@0.3.13`; optional `@ruvector/pi-brain`, `@ruvector/ruvllm` [T2.P1 L20] | npx yes; version split with browser (0.3.12) [V2P §2] |
| ruflo-agent | `@claude-flow/cli@latest`; managed agents: `ANTHROPIC_API_KEY` or `CLAUDE_API_KEY`, host `api.anthropic.com`, `RUFLO_MANAGED_*`, `CLAUDE_FLOW_STRICT_NESTING` [V2P §2] | no API key in this env (UNVERIFIED) |
| ruflo-iot-cognitum | `npx -y -p @claude-flow/plugin-iot-cognitum@1.0.0 cognitum-iot`; hardware; hosts `cognitum.one`, `169.254.42.1`; `COGNITUM_IOT_CONFIRM` [V2P §2] | no hardware; guard regex misses documented `cognitum-iot remove <id>` [V2P §2 additional fact] |
| ruflo-goals | `@claude-flow/cli@latest` via `scripts/lib/ruflo-cli.mjs` (local → PATH → npx); `RUFLO_PLUGIN_SKIP_LOCAL_CLI`, `RUFLO_PLUGIN_SKIP_PATH_CLI`; web access [V2P §2] | npx fallback |
| ruflo-workflows | ruflo-core MCP; `gaia-bench`; HF / Anthropic / Google AI keys; HAL leaderboard [T2.P1 L18] | keys absent (UNVERIFIED) |
| ruflo-intelligence | ruflo-core MCP; Pinata/IPFS keys for publish [T2.P1 L22] | keys absent (UNVERIFIED) |
| ruflo-agentdb, -knowledge-graph, -autopilot, -loop-workers, -swarm, -adr, -ddd, -sparc, -security-audit, -aidefence, -testgen, -docs, -ruvllm, -plugin-creator, -migrations, -observability, -federation, -protector | ruflo-core MCP tools (`mcp__plugin_ruflo-core_ruflo__*`) and/or `@claude-flow/cli` via npx; function-hook engine; write `.claude-flow/<x>-mod/status.json` [T2.P1-P3; V2P §1, §4] | function hooks active in 2.1.339 [V2L e]; others need ruflo-core loaded |
| project (not a plugin) | `bun` + network for `bunx ruflo@latest` on **every** MCP start and SessionStart, cache wiped each run (`scripts/ruflo-bun.sh`) | bun yes; ruflo download each session |

Every one of the 25 plugins without its own server depends on ruflo-core's server [V2P §4].

---

## 6. Conflicts and duplicate registrations

### 6.1 MCP servers (same engine, up to four registrations)

| # | Registration | Name seen by Claude Code | Launch | Scope | State here |
|---|---|---|---|---|---|
| a | `.plugins/ruflo-core/.mcp.json` | `plugin:ruflo-core:ruflo` → tools `mcp__plugin_ruflo-core_ruflo__*` | `node mcp-launch.cjs` → local CLI or `npx -y @claude-flow/cli@latest` | plugin (P, trusted only) | active once trusted |
| b | `.mcp.json` | `claude-flow` → `mcp__claude-flow__*` | `bash scripts/ruflo-bun.sh mcp start` → `bunx ruflo@latest` | P | active (approved by `enabledMcpjsonServers`) |
| c | `.claude/settings.json` `mcpServers.claude-flow` | — | same as b | settings file | ADR-018 (c) form, labelled UNDOCUMENTED [V2a §1]; whether Claude Code reads it: UNVERIFIED (likely ignored) |
| d | `session-bootstrap.sh` phase 2: `claude mcp add claude-flow --scope user -e CLAUDE_FLOW_MCP_TRANSPORT=stdio -e CLAUDE_FLOW_CWD=<proj> -- <ruflo> mcp start` | `claude-flow` | global `ruflo` | U | not registered yet (`~/.claude.json` has no `mcpServers`) |

All four run the same `@claude-flow/cli` 3.85.0 code (§7.1), each exposing the full tool catalogue (about 400 tools per the task brief; count UNVERIFIED). Effects: (a)+(b) both live means two server processes writing the same `.swarm/` and `.claude-flow/` state concurrently (V2a §1 "Pick one route"); double tool-listing context; two names for one tool. (b) and (d) share the name `claude-flow` in project and user scope; which wins is Claude Code's scope precedence (UNVERIFIED here), but (d) points at a different binary and env than (b).

### 6.2 Plugin marketplaces and enabled entries

- `extraKnownMarketplaces.ruflo` = github `ruvnet/ruflo` stays alongside `ruflo-local`. `enabledPlugins` still has `ruflo-mods@ruflo` and `ruflo-console@ruflo` (`.claude/settings.json`). These are not vendored, unpinned (tracks github default branch), need an interactive trusted start to clone, and load nothing headless on a fresh config (`SRC:plugins/ruflo-mods/README.md`). ruflo-console is 811 files with 379 hook files [coverage-manifest L228].
- The vendored mods do **not** need ruflo-mods: `ruflo-adr` registered `/adr-mod` with only ruflo-core + ruflo-adr loaded [V2L e].
- `session-bootstrap.sh:L48` installs `ruflo-console ruflo-mods ruflo-swarm ruflo-protector` from the github `ruflo` marketplace at **user** scope. `ruflo-swarm@ruflo` and `ruflo-protector@ruflo` would duplicate `ruflo-swarm@ruflo-local` and `ruflo-protector@ruflo-local` (same plugin name, different source and version). Same risk if anyone runs `ruflo init upgrade --mods` / `ruflo mods install`, which enable `ruflo-swarm@ruflo` (`SRC:plugins/ruflo-mods/README.md`). Behaviour of two enabled plugins with the same name: UNVERIFIED.

### 6.3 Same-name commands and skills

- Inside one plugin, command + skill share a name: `ruflo-core:ruflo-status`, `ruflo-core:witness`, `ruflo-agent:managed-agent`, `ruflo-plugin-creator:create-plugin` [V2P §3b].
- Plugin item vs project item (cross-type, bare name): `api-docs` (ruflo-docs skill / project agent), `swarm-init` (ruflo-swarm skill / project agent + `swarm:swarm-init` + `coordination:swarm-init` commands), `neural-train` (ruflo-intelligence skill / `training:neural-train`), `workflow-create` (ruflo-workflows skill / `workflows:workflow-create`) [V2P §3c]. Low risk: different namespaces.
- **Unprefixed runtime commands** registered by `register.ts` (e.g. `/adr-mod`) are not namespaced and can collide with project or other plugin commands [V2L refinement 2]. The full list for the 26 mods is UNVERIFIED.
- Generic plugin agent names (`ruflo-core:coder/researcher/reviewer`, `ruflo-testgen:tester`, `ruflo-swarm:architect/coordinator`) overlap the subagent type words used in CLAUDE.md [V2P §3c note].

### 6.4 Hooks: ruflo-core `hooks/hooks.json` vs project `.claude/settings.json`

| Event | ruflo-core (via `scripts/ruflo-hook.cjs`) | Project (via `.claude/helpers/*`) | Overlap |
|---|---|---|---|
| PreToolUse | `Bash` → modify-bash; `Write\|Edit\|MultiEdit` → modify-file | `Bash` → `hook-handler.cjs pre-bash`, `onFailure: block` | **Bash** |
| PostToolUse | `Bash` → post-command; `Write\|Edit\|MultiEdit` → post-edit | `Write\|Edit\|MultiEdit` → `hook-handler.cjs post-edit` | **Write\|Edit\|MultiEdit** |
| PostToolUseFailure | `Bash`, `Write\|Edit\|MultiEdit` | — | no |
| PreCompact | `manual`, `auto` | `manual`, `auto` (compact-* + session-end) | **both matchers** |
| Stop | yes | `auto-memory-hook.mjs sync` | **yes** |
| SessionStart, SessionEnd, UserPromptSubmit, SubagentStart, SubagentStop | — | yes | no (but 26 function-hook `session.start` handlers + the daemon start all run at SessionStart) |

Sources: `.plugins/ruflo-core/hooks/hooks.json` (parsed in this task), `.claude/settings.json`; V2P §1. The two shims differ (`cmp` of `.claude/helpers/ruflo-hook.cjs` vs `.plugins/ruflo-core/scripts/ruflo-hook.cjs`: differ at line 3). Both paths call the ruflo CLI, so edit/command learning is likely recorded twice (UNVERIFIED; ruflo-core has a dedup switch `RUFLO_DISABLE_HOOK_DEDUP`, whether it spans the project path is UNVERIFIED).

**Timeout units.** Claude Code hook `timeout` is in **seconds** (Claude Code CHANGELOG via Context7: "a `timeout` under 1 second now counts as 1 second"; "tool hook execution timeout from 60 seconds to 10 minutes"). The project values 5000–90000 are therefore 83 minutes to 25 hours, not 5–90 s [confirms V2d R2]. `onFailure` is not a key confirmed by any evidence here (UNVERIFIED).

---

## 7. Source contradictions, resolved in favour of shipped code

| # | Contradiction (evidence) | What ships at 097b09ae | Resolution |
|---|---|---|---|
| 7.1 | Package / bin: `claude-flow@v3alpha`, `@claude-flow/cli@latest`, `ruflo@latest`, `claude-flow@alpha`, `@anthropic/claude-flow`, `agentic-flow@alpha` [V2a §3; V2b #3; V2c #3; V2d R1] | Three npm packages, all 3.85.0: `claude-flow` (root, bin `claude-flow`), `ruflo` (`ruflo/package.json`, bin `ruflo`, thin wrapper that imports `@claude-flow/cli`: `SRC:ruflo/bin/ruflo.js` "thin wrapper around @claude-flow/cli"), `@claude-flow/cli` (bins `cli`, `claude-flow`, `claude-flow-mcp`). ruflo-core MCP resolves `@claude-flow/cli`; ruflo-core hooks call `ruflo`/`claude-flow`, else `npx ruflo@latest`. | One engine: `@claude-flow/cli`. User-facing bin: `ruflo`. Pin to **3.85.0** to match the vendored plugins (the project pulls `@latest` every session today). `@anthropic/claude-flow` and `agentic-flow@alpha` are not install targets. |
| 7.2 | Config location: `.claude/config.json`, `.claude-flow/config.json`, `.claude-flow/config.yaml`, `claude-flow.config.json`, `claude-flow.config.js`, `~/.claude-flow/config.json` [V2c #1; V2d R5] | `SRC:v3/@claude-flow/cli/src/commands/init.ts:L751-759` ("Check .claude-flow/config.yaml — ruflo-specific, always reliable"); `doctor.ts:L126` ("v3 init writes only `.claude-flow/config.yaml`"); `claude-flow.config.json` appears only in cleanup/doctor legacy lists | **`.claude-flow/config.yaml`** (project; present and tracked here). Others are legacy. Separately, `.claude/settings.json` `claudeFlow.version = "3.6.11"` is stale against helpers manifest 3.85.0 (`.claude/helpers/helpers.manifest.json`). |
| 7.3 | Hook schema: ADR-018 string array vs ADR-014/072 objects; user vs project scope [V2a §2-3; V2b #3] | `plugins/ruflo-core/hooks/hooks.json` object form `{matcher, hooks:[{type:"command",command}]}`; 26 plugins use `{"modules":["./register.ts"]}` function hooks [V2a §2; V2P §1] | Object form, in plugin `hooks/hooks.json` or project `.claude/settings.json`. User-scope hook writes (ADR-018) and `.claude/config.json` command arrays are obsolete. Timeout is seconds (§6.4). |
| 7.4 | MCP registration: init `.mcp.json` `claude-flow`; `claude mcp add`; `settings.json mcpServers` [V2a §1; V2b F6] | Plugin-root `.mcp.json` server `ruflo`, launched by `node mcp-launch.cjs` → `plugin:ruflo-core:ruflo` [V2a §1; V2L b2] | The shipped mechanism is the plugin `.mcp.json`. The other three are alternatives this project currently uses in parallel (§6.1); choose one (§8 D1). |
| 7.5 | Function hooks "early access / need `CLAUDE_CODE_ENABLE_FUNCTION_HOOKS=1`" [T2.P1 L109; T2.P3 L265] | On by default from 2.1.287 (`SRC:plugins/ruflo-mods/README.md` L3); observed working on 2.1.339 [V2L e] | The env var in `settings.json` is harmless and redundant on 2.1.339. |
| 7.6 | Max agents 8 vs 15; topology hierarchical vs hierarchical-mesh [V2c #5; V2d R9] | Not install-relevant; `.claude/settings.json` sets `swarm.maxAgents: 8`, `topology: hierarchical-mesh` | Leave as configured; no installer action. |
| 7.7 | Attribution trailer in ported git hook [V2d R10] | `settings.json` `attribution` already set | Do not port the upstream commit hook as-is. |

---

## 8. Placement decisions for the user

| ID | Decision | Recommendation | Risk of the recommendation |
|---|---|---|---|
| D1 | Which ruflo MCP route survives (§6.1) | Keep **(a) plugin `ruflo`** (matches 280 agent refs and 965 plugin refs). Remove (c) `settings.json mcpServers`; drop bootstrap phase 2 (d); keep (b) `.mcp.json claude-flow` only as the untrusted fallback, or remove it. Add `mcp__plugin_ruflo-core_ruflo__*` to `permissions.allow`. | Untrusted sessions without `--plugin-dir` lose all ruflo tools if (b) is removed. CLAUDE.md and `.harness/mcp-policy.json` docs name `mcp__claude-flow__*` and would need a follow-up edit. If both (a) and (b) stay, two writers share `.swarm/` state. |
| D2 | Make ruflo-core's launcher find a local CLI instead of `npx @latest` | Install `@claude-flow/cli@3.85.0` (or `ruflo@3.85.0`) where the launcher probes (a project `node_modules`, or npm global `<bin>/../lib/node_modules`), or set `RUFLO_MCP_CLI_OVERRIDE` to the built `bin/cli.js` | `RUFLO_MCP_CLI_OVERRIDE` fails closed if the path disappears [V2P §2]. A project `node_modules` adds a lockfile owned by the integration owner. Bun global layout is not probed (§5). |
| D3 | Pin vs `@latest` for the ruflo runtime (`scripts/ruflo-bun.sh`) | Pin `ruflo@3.85.0` (= vendored SHA) and stop wiping the bun cache | Misses upstream fixes until the vendor pin is bumped deliberately. |
| D4 | Enabled set: all 27 vs selective | Enable a core set by default (ruflo-core plus plugins that need only ruflo-core); default **off**: ruflo-iot-cognitum (hardware; broken guard), ruflo-browser (Playwright absent), agentic-qe-fleet (second MCP + npx + userConfig), ruflo-workflows GAIA, ruflo-federation, ruflo-agent managed (API key). T2.L Q6 #4 also advises selective. | Users may think a disabled plugin is broken. `--plugin-dir ./.plugins` fallback ignores the list and loads all 27. |
| D5 | GitHub `ruflo` marketplace + `ruflo-mods@ruflo`, `ruflo-console@ruflo` (§6.2) | Remove both entries and the `ruflo` marketplace from project settings; vendor ruflo-mods into `.plugins/` later only if `/ruflo-mods` is wanted | Loses the console TUI pane and `/ruflo-mods` diagnostics; `ruflo init upgrade --mods` would re-add them. |
| D6 | Overlapping hooks (§6.4) | Keep both until T5 measures double-recording; then drop the duplicate handler per event. Immediately convert project timeouts to seconds (e.g. 5000 → 5). | Until T5, possible double learning writes and extra latency per tool call. |
| D7 | Trust in cloud sessions | Bootstrap writes `projects["<exact root>"].hasTrustDialogAccepted=true`, gated by an explicit opt-in variable | Trusting enables all project hooks, MCP and plugin code (including npx `@latest` fetches) without a human prompt. |
| D8 | Runtime writes inside vendored trees | Add ignore rules for `.plugins/*/.claude-plugin/types/` (Claude Code writes it, per agentic-qe `.gitignore:L2`) and `.plugins/ruflo-browser/scripts/spike-results/`; never edit vendored files, re-copy by `copy-manifest.tsv` on upgrade | Ignored files hide accidental edits; T4V-style hash diff is the guard. |
| D9 | agentic-qe-fleet `userConfig` | Leave disabled until T5 shows how `${user_config.*}` resolves without `claude plugin install` | If enabled now, its MCP may start with empty env values (UNVERIFIED). |

---

## 9. `scripts/session-bootstrap.sh` change specification (spec only; script not edited)

Goal: the script reads the project's own declarations instead of the fixed `RUFLO_PLUGINS` list and github marketplace.

1. **Read the project.** Parse `$PROJECT_DIR/.claude/settings.json` with `node -e` (jq is optional): collect `extraKnownMarketplaces` and every `enabledPlugins` key whose value is `true`, split into `<plugin>@<marketplace>`.
2. **Directory marketplaces (`source.source == "directory"`).** Resolve `path` relative to `$PROJECT_DIR`; require `<path>/.claude-plugin/marketplace.json`; run `claude plugin validate <path>` (must exit 0 [T4V]). For each enabled `<p>@<mkt>`: require a marketplace entry with that name and `<path>/<p>/.claude-plugin/plugin.json`; report missing ones. **Do not** run `claude plugin marketplace add` (it writes an absolute path [T2.L Q1]) or `claude plugin install` (directory plugins are read in place; install only makes an unused cache copy [T2.L Q4]).
3. **Remote marketplaces (`github`, `git`).** Skip by default and list the enabled plugins that will not load headless; act only when `BOOTSTRAP_ALLOW_REMOTE_MARKETPLACES=1`. Never install a plugin whose name is already enabled from a directory marketplace (prevents `ruflo-swarm@ruflo` vs `@ruflo-local`).
4. **Remove the fixed list.** Delete the `RUFLO_PLUGINS` default (`L48`), `RUFLO_MARKETPLACE`/`_NAME`, and the user-scope install loop (`L280-313`). Keep `RUFLO_PLUGINS` only as an optional filter that must be a subset of `enabledPlugins`.
5. **Trust (new phase, before plugins).** When `BOOTSTRAP_TRUST_PROJECT=1`: compute the exact project root (`git rev-parse --show-toplevel`, then `realpath`); merge `{"projects":{"<root>":{"hasTrustDialogAccepted":true}}}` into `$HOME/.claude.json` with `node`, preserving all existing keys, writing to a temp file and renaming atomically, after a backup. Never trust a parent directory [V2L b3]. Behaviour with `CLAUDE_CONFIG_DIR` set is UNVERIFIED: log a warning. Without opt-in, print the `--plugin-dir ./.plugins` fallback command.
6. **MCP phase.** Read server names from `$PROJECT_DIR/.mcp.json` and from each enabled directory plugin's `.mcp.json`. Skip `claude mcp add` when any enabled source already provides a ruflo server (`ruflo` in ruflo-core or `claude-flow` in `.mcp.json`); report a pre-existing user-scope `claude-flow` as a duplicate, remove only with `BOOTSTRAP_FIX_DUPLICATES=1`.
7. **Runtime phase.** Default `RUFLO_VERSION` to the vendored pin (3.85.0, recorded in the marketplace `metadata.description` / `LEDGER.md`), not `latest`; report whether ruflo-core's launcher will find a local CLI (§5, D2) and warn when it will fall back to `npx @latest`.
8. **Verify phase.** Report the counts read from settings (enabled, found, missing, remote-skipped), trust state of the exact root, and MCP sources. Optional `BOOTSTRAP_PROBE=1`: run `claude -p --model haiku --max-turns 1 --output-format stream-json --verbose "reply OK"` from `$PROJECT_DIR` and compare the `system/init` `plugins` list with the enabled set (the V2L method; costs one model call).
9. **Unchanged.** Phase 4 still skips `ruflo init` when `.claude-flow/config.yaml` exists; `--dry-run`, `--only`, `--skip` keep working; the script never edits `.claude/settings.json`.
