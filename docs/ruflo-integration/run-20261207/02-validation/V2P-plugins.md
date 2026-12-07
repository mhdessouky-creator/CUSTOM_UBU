# V2P - Independent validation of plugin facts (T2.P1, T2.P2, T2.P3)

- Validator: V2P (did not write T2.P1/T2.P2/T2.P3). Reports were not edited.
- SRC: `/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src` at `097b09ae850a71b8fda938f49469e35b9c1f8d91` (verified `git rev-parse HEAD`, clean `git status`).
- External: `/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/ext/agentic-qe` at `b177b2315521376b83f2eed40e4994fd7581d067` (verified). Marketplace entry `SRC:.claude-plugin/marketplace.json:L54-L64` pins the same sha and `ref` `v3.15.17`.
- Method: every value below was produced by script over all 27 plugins (no sampling). Reads used `git ls-tree -r` and `git show HEAD:<path>` only; nothing in SRC or the clone was modified.
  - files = line count of `git ls-tree -r --name-only HEAD plugins/<p>` (bytes, hidden and exec were also recomputed from `ls-tree -r -l`).
  - name/version = parsed `.claude-plugin/plugin.json`.
  - agents = `agents/*.md`; commands = `commands/**/*.md`; skills = `skills/*/SKILL.md`. Frontmatter `name:` was compared with the file/dir stem for every command and skill: no differences.
  - hooks = parsed `hooks/hooks.json` (event map keys vs `modules`), plus every `on('<event>'` in `hooks/register.ts`; `hooks/codex-hooks.json` event keys.
  - MCP = `.mcp.json` printed verbatim.
- Scripts and raw output (scratch, not deliverables): `/tmp/claude-0/s/793831093468/scratchpad/v2p/scan.py`, `/tmp/claude-0/s/793831093468/scratchpad/v2p/scan.json`, `/tmp/claude-0/s/793831093468/scratchpad/v2p/coll.py`, `/tmp/claude-0/s/793831093468/scratchpad/v2p/names.json`.

## 1. Per-plugin table (reported vs reproduced)

All 27 reported values for files, plugin.json name, version, and agent/command/skill counts equal the reproduced values. The "files" column shows reported / reproduced. Name, version and the three counts are shown once because the reported and reproduced values are identical in every row. Bytes, hidden and exec counts were also recomputed and match every figure the reports give (for example P3 batch total 229 files / 706,331 bytes; agentic-qe-fleet 95 files / 807,925 bytes / 3 hidden / 2 exec).

| # | batch | plugin | files rep/repro | name | version | agents | commands | skills | hooks.json | function-hook events (register.ts) | .mcp.json | verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | P1 | ruflo-core | 41 / 41 | ruflo-core | 0.3.0 | 4 | 2 | 5 | event map: PostToolUse, PostToolUseFailure, PreCompact, PreToolUse, Stop | none (no register.ts) | server `ruflo` | PASS |
| 2 | P1 | ruflo-swarm | 50 / 50 | ruflo-swarm | 0.3.8 | 2 | 2 | 2 | modules: ./register.ts | *, agent.spawn, command.run, session.start, tool.call, turn.complete, turn.start, ui.close, ui.render | none | PASS |
| 3 | P1 | ruflo-autopilot | 21 / 21 | ruflo-autopilot | 0.3.4 | 1 | 2 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 4 | P1 | ruflo-loop-workers | 20 / 20 | ruflo-loop-workers | 0.3.7 | 1 | 2 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 5 | P1 | ruflo-workflows | 47 / 47 | ruflo-workflows | 0.7.3 | 3 | 8 | 5 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 6 | P1 | ruflo-agentdb | 33 / 33 | ruflo-agentdb | 0.4.14 | 1 | 2 | 2 | modules: ./register.ts | command.run, prompt.submit, session.start, tool.call | none | PASS |
| 7 | P1 | ruflo-ruvector | 24 / 24 | ruflo-ruvector | 0.4.2 | 1 | 1 | 4 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 8 | P1 | ruflo-knowledge-graph | 19 / 19 | ruflo-knowledge-graph | 0.3.7 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 9 | P1 | ruflo-intelligence | 24 / 24 | ruflo-intelligence | 0.6.2 | 1 | 2 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 10 | P2 | ruflo-adr | 43 / 43 | ruflo-adr | 0.5.8 | 1 | 1 | 5 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 11 | P2 | ruflo-ddd | 24 / 24 | ruflo-ddd | 0.3.6 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 12 | P2 | ruflo-sparc | 25 / 25 | ruflo-sparc | 0.3.7 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 13 | P2 | ruflo-security-audit | 21 / 21 | ruflo-security-audit | 0.3.6 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 14 | P2 | ruflo-aidefence | 20 / 20 | ruflo-aidefence | 0.3.5 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 15 | P2 | ruflo-protector | 27 / 27 | ruflo-protector | 0.1.4 | 0 | 0 | 0 | modules: ./register.ts | agent.spawn, command.run, session.end, session.receive, session.start, tool.check, turn.complete, turn.start | none | PASS |
| 16 | P2 | ruflo-testgen | 23 / 23 | ruflo-testgen | 0.3.5 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 17 | P2 | ruflo-browser | 30 / 30 | ruflo-browser | 0.3.9 | 1 | 1 | 10 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 18 | P2 | agentic-qe-fleet | 95 / 95 | agentic-qe-fleet | 3.15.17 | 11 | 9 | 9 | modules: ./register.ts | command.run, session.start, tool.call, turn.complete | server `agentic-qe` | PASS |
| 19 | P3 | ruflo-docs | 20 / 20 | ruflo-docs | 0.3.5 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 20 | P3 | ruflo-ruvllm | 23 / 23 | ruflo-ruvllm | 0.4.1 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 21 | P3 | ruflo-agent | 35 / 35 | ruflo-agent | 0.4.4 | 9 | 2 | 5 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 22 | P3 | ruflo-plugin-creator | 29 / 29 | ruflo-plugin-creator | 0.4.6 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start | none | PASS |
| 23 | P3 | ruflo-migrations | 20 / 20 | ruflo-migrations | 0.3.6 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 24 | P3 | ruflo-observability | 20 / 20 | ruflo-observability | 0.3.7 | 1 | 1 | 2 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 25 | P3 | ruflo-goals | 32 / 32 | ruflo-goals | 0.4.7 | 4 | 1 | 5 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 26 | P3 | ruflo-federation | 22 / 22 | ruflo-federation | 0.4.1 | 1 | 1 | 3 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |
| 27 | P3 | ruflo-iot-cognitum | 28 / 28 | ruflo-iot-cognitum | 0.3.5 | 4 | 1 | 5 | modules: ./register.ts | command.run, session.start, tool.call | none | PASS |

Hook facts reproduced:
- `hooks.json` with a real event map (command hooks): ruflo-core only (`PreToolUse`, `PostToolUse`, `PostToolUseFailure`, `PreCompact`, `Stop`). It has no `register.ts`.
- The other 26 plugins have `hooks.json` = `{"modules": ["./register.ts"]}` (function hooks) and no event map.
- `hooks/codex-hooks.json` with entries: ruflo-adr, ruflo-ddd, ruflo-sparc (`SessionStart`, `PreToolUse`). The other 23 ruflo plugins have `"hooks": {}`. ruflo-core and agentic-qe-fleet have no `.codex-plugin/`.
- Event lists equal the reports in every case, including ruflo-swarm (9 events incl. `*`), ruflo-agentdb (`prompt.submit`), ruflo-protector (8 events), agentic-qe-fleet (`turn.complete`), and ruflo-plugin-creator (no `tool.call`).

`.mcp.json` servers, verbatim (only two of the 27 plugins ship one):

`plugins/ruflo-core/.mcp.json` (SRC):
```json
{
  "mcpServers": {
    "ruflo": {
      "command": "node",
      "args": ["${CLAUDE_PLUGIN_ROOT}/scripts/mcp-launch.cjs"],
      "env": {
        "CLAUDE_FLOW_MCP_TRANSPORT": "stdio"
      }
    }
  }
}
```

`plugins/agentic-qe-fleet/.mcp.json` (external clone):
```json
{
  "mcpServers": {
    "agentic-qe": {
      "command": "npx",
      "args": [
        "-y",
        "agentic-qe@3.15.17",
        "mcp"
      ],
      "env": {
        "AQE_LLM_PROVIDER": "${user_config.llm_provider}",
        "AQE_MAX_BUDGET_USD": "${user_config.max_budget_usd}",
        "AQE_MEMORY_BACKEND": "${user_config.memory_backend}"
      }
    }
  }
}
```
Both match the reports (T2.P1 ruflo-core section 3; T2.P2 "MCP server" section).

### Report-text mismatches (counts in prose, not in tables)

| # | report | claim | reproduced | severity |
|---|---|---|---|---|
| M1 | T2.P1 "Consolidated collision check" | "Commands (27 files)" | 22 command files across the 9 P1 plugins (2+2+2+2+8+2+1+1+2); the 22 names listed there are correct | low (label only) |
| M2 | T2.P1 "Consolidated collision check" | "Skills (29 dirs)" | 27 skill dirs (5+2+2+2+5+2+4+2+3); the 27 names listed there are correct | low (label only) |

No mismatch in any per-plugin table row of T2.P1, T2.P2 or T2.P3.

## 2. External dependency claims (six plugins)

Each claim was checked against the cited file and line at HEAD. "PASS" = the cited line says what the report says. "PASS*" = the fact is true but the line number is off or the attribution is loose.

### ruflo-core (T2.P1)

| claim | citation | result |
|---|---|---|
| MCP launcher falls back to `npx -y @claude-flow/cli@latest mcp start` | `scripts/mcp-launch.cjs:L157-L160` | PASS*: L157-L158 is the `RUFLO_MCP_SKIP_NPX` refusal and L160 picks `npx`; the args `['-y', '@claude-flow/cli@latest', ...MCP_ARGS]` are at L165-L167 (header text at L9, L212) |
| looks for built CLI in `node_modules` | `:L116-L123` | PASS (L115-L124; L115 also probes `~/.claude/plugins/marketplaces/ruflo/bin/cli.js`, and L123 probes `<dir>/v3/@claude-flow/cli/bin/cli.js`, both unreported) |
| PATH-derived global roots | `:L128-L138` | PASS |
| `RUFLO_MCP_CLI_OVERRIDE` | `:L107-L110` | PASS (fails closed) |
| `isRunnableCli()` needs `dist/src/index.js` | `:L18-L23`, `:L192` | PASS* (both are comments; function at L95) |
| env `RUFLO_MCP_SKIP_NPX` | `:L25-L27`, `:L157` | PASS |
| env `CLAUDE_FLOW_CWD`, `RUFLO_LAUNCH_SURFACE`, `RUFLO_MCP_SPAWN` | `:L179`, `:L260`, `:L272` | PASS |
| `~/.claude-flow` warning | `:L84` | PASS |
| hook shim probes `ruflo` then `claude-flow` on PATH | `scripts/ruflo-hook.cjs:L415-L427` | PASS (L415 is `RUFLO_HOOK_CLI_OVERRIDE`, L421/L425 the probes) |
| fallback `npx --prefer-offline --yes --prefix ... ruflo@latest` (unpinned) | `:L435-L436`, doc `:L29-L30` | PASS |
| env `RUFLO_HOOK_SKIP_NPX`, `RUFLO_DISABLE_HOOK_DEDUP`, `RUFLO_HOOK_DEDUP_DIR`, `CLAUDE_PROJECT_DIR` | `:L435`, `:L477`, `:L489`, `:L485`, `:L650` | PASS |
| `.claude-flow/` project state | `:L73` | PASS |
| witness env `RUFLO_WITNESS_SEED`, `WITNESS_ED25519_ROOT`, `RUFLO_WITNESS_PUBLIC_KEY` | `scripts/witness/lib.mjs:L65`, `:L124`; `verify.mjs:L208` | PASS (order swapped: L65 = `WITNESS_ED25519_ROOT`, L124 = `RUFLO_WITNESS_SEED`) |
| every hook runs `node -e ... CLAUDE_PLUGIN_ROOT||PLUGIN_ROOT ... ruflo-hook.cjs` | `hooks/hooks.json:L10` | PASS |
| `.mcp.json` `node` + `mcp-launch.cjs` + `CLAUDE_FLOW_MCP_TRANSPORT=stdio` | `.mcp.json:L1-L10` | PASS |
| install `/plugin marketplace add ruvnet/ruflo`, `/plugin install ruflo-core@ruflo` | `README.md:L7-L9` | PASS |
| MCP starts automatically when active | `README.md:L31` | PASS |
| `init-project` skill allows `Bash(npx *)` | `skills/init-project/SKILL.md` | PASS (L4) |

### ruflo-browser (T2.P2)

| claim | citation | result |
|---|---|---|
| Playwright named as driver; no package declared | `agents/browser-agent.md:L3` | PASS |
| doctor probes Playwright via `browser_open`, plus `agentdb_health`, `aidefence_stats` | `commands/ruflo-browser.md:L55-L57` | PASS |
| `agent-browser` CLI (or `npx --yes agent-browser`) | `README.md:L91`, `:L116`; `scripts/replay-spike.sh:L55-L56`, `:L80`; `agents/browser-agent.md:L53` | PASS |
| `ruvector@0.3.12` via `npx -y` | `agents/browser-agent.md:L15-L31`; `commands/ruflo-browser.md:L25,26,36,42`; `skills/browser-record/SKILL.md:L23-L36`; `skills/browser-screenshot-diff/SKILL.md:L22`; `skills/browser-replay/SKILL.md:L25`; `scripts/replay-spike.sh:L11,L48-L75` | PASS |
| `@claude-flow/cli@latest memory` via `npx -y` | `agents/browser-agent.md:L67,L70,L102`; `commands/ruflo-browser.md:L16,L18`; `skills/browser-extract/SKILL.md:L29,L45`; `browser-form-fill:L29`; `browser-login:L27`; `browser-record:L40`; `browser-replay:L36` | PASS (L102 is `hooks post-task`, not `memory`) |
| `page-agent` `optionalDependencies` with no `package.json` | `skills/browser-intent/SKILL.md:L3`, `:L45` | PASS (no `package.json` tracked) |
| browser tools come from ruflo-core | `README.md:L79-L89` | PASS |
| 10 live sites | `scripts/SITES.txt:L9-L18` | PASS (all 10 URLs match) |
| `spike-results/<ts>/` under plugin root | `scripts/replay-spike.sh:L24` | PASS |
| status `.claude-flow/browser-mod/status.json` | `hooks/status.ts:L14` | PASS |
| related plugins ruvector, agentdb, aidefence, federation | `README.md:L124-L127` | PASS |
| discrepancy "pinned to 0.2.27" vs `ruvector@0.3.12` | `commands/ruflo-browser.md:L58` | PASS |
| env vars: none read | grep | PASS |

Additional fact (not in report): `docs/adrs/0001-browser-skills-architecture.md:L172` says to pin `ruvector@0.2.25`. Three ruvector versions are now named across plugins: 0.3.12 (ruflo-browser runtime), 0.3.13 (ruflo-ruvector runtime), and 0.2.25 / 0.2.27 / 0.3.3 in stale ADR or doc text. npx will fetch two different ruvector versions at run time.

### ruflo-agent (T2.P3)

| claim | citation | result |
|---|---|---|
| `@ruvector/rvagent-wasm`, `@ruvector/ruvllm-wasm` in `@claude-flow/cli` optionalDependencies per ADR-070 | `docs/adrs/0001-wasm-contract.md:L33,L44`; `README.md:L73` | PASS |
| ruflo-ruvector ships `@ruvector/rvagent-wasm` | `README.md:L103` | PASS |
| no npm import; "`managed.ts` uses plain `fetch`" | `README.md:L74` | PASS* (README says the managed runtime uses plain `fetch`; that runtime is `v3/@claude-flow/cli/src/mcp-tools/managed-agent-tools.ts`. The plugin's `hooks/managed.ts` contains no `fetch(`.) |
| `@claude-flow/cli` v3.6 pin claim vs `@latest` | `README.md:L72`; `agents/nested-coordinator.md:L54,L60`; `agents/wasm-specialist.md:L27-L37` | PASS (4 `@latest` lines in L27-L37) |
| out-of-plugin source paths | `README.md:L38`, `:L53`, `:L75`; ADR `:L16`, `:L60` | PASS |
| ADR-115 links | `README.md:L13`, `:L97` | PASS |
| host `https://api.anthropic.com`; `RUFLO_MANAGED_AGENTS_BASE_URL` HTTPS only; redirects blocked | `README.md:L157`, `:L158`, `:L160` | PASS |
| `ANTHROPIC_API_KEY` or `CLAUDE_API_KEY` | `README.md:L11`; `skills/managed-agent/SKILL.md:L21`; `commands/managed-agent.md:L13` | PASS (command L13 names only `ANTHROPIC_API_KEY`) |
| `RUFLO_MANAGED_CONTROL=1`, `_CONTROL_SESSIONS`, `_LEARNING=1`, `_VERIFIER_PUBLIC_KEY` | `README.md:L215-L218`; `SKILL.md:L37,L44,L76` | PASS |
| `CLAUDE_FLOW_STRICT_NESTING` | `agents/nested-coordinator.md:L29` | PASS (also `skills/nested-subagents/SKILL.md:L46`) |
| related plugins agentdb, aidefence, ruvector, cost-tracker; workflows 0.7.0 for dynamic workflows | `README.md:L101-L104`, `:L168` | PASS |
| install marketplace + `ruflo-agent@ruflo` | `README.md:L17`, `:L20-L21` | PASS |

### ruflo-iot-cognitum (T2.P3)

| claim | citation | result |
|---|---|---|
| `@claude-flow/plugin-iot-cognitum@1.0.0`, binary `cognitum-iot` via `npx -y -p` | `REFERENCE.md:L23-L35`; `commands/iot.md:L37-L42`; `skills/iot-register/SKILL.md:L13-L15`; `agents/fleet-manager.md:L40-L49`; `agents/telemetry-analyzer.md:L27-L31`; `agents/witness-auditor.md:L24-L25` | PASS |
| test uses `@latest` (pin mismatch) | `tests/register.test.ts:L84` | PASS |
| `@cognitum-one/sdk/seed`, no import in tracked code | `README.md:L135`, `:L140` | PASS (only those two README lines mention it) |
| `@claude-flow/cli@latest` in agents; README "pinned v3.6" | `device-coordinator.md:L22,L29`; `fleet-manager.md:L65-L66`; `telemetry-analyzer.md:L52`; `witness-auditor.md:L36-L37`; `README.md:L139` | PASS |
| guard regex `cognitum-iot`; confirm `--confirm`/`--yes`/`COGNITUM_IOT_CONFIRM=1` | `hooks/guard.ts:L7`, `:L11`; `README.md:L164` | PASS |
| hosts `https://cognitum.one`, `http://169.254.42.1/`, `https://169.254.42.1:8443` | `README.md:L7`, `:L44`; `REFERENCE.md:L19`; `commands/iot.md:L37`; `skills/iot-register/SKILL.md:L9,L12` | PASS |
| test host `http://x` | `tests/register.test.ts:L98` | PASS |
| `memory_store` allowed / guarded; `memory_list` peek `iot-devices` limit 20 | `skills/iot-register/SKILL.md:L4`; `guard.ts:L17`; `command.ts:L34` | PASS |
| related plugins agentdb, federation, intelligence, observability | `README.md:L191-L194` | PASS |
| install only `claude --plugin-dir plugins/ruflo-iot-cognitum`; hardware required | `README.md:L15-L19`, `:L7` | PASS |
| status `.claude-flow/iot-mod/status.json` | `hooks/status.ts:L11` | PASS |

Additional fact (not in report; affects runtime): `hooks/guard.ts:L9` `DESTRUCTIVE = /\b(?:fleet\s+delete|device\s+(?:delete|remove|revoke|decommission|deregister))\b/`. The documented command form is `cognitum-iot remove <device-id>` (`REFERENCE.md:L26`, `commands/iot.md:L42`), with no `device` word. A regex test confirms the pattern matches `cognitum-iot device remove x` but not `npx -y -p @claude-flow/plugin-iot-cognitum@1.0.0 cognitum-iot remove DEV1`. The confirm guard does not match the documented form, so `confirmDestructive=on` does not stop the documented remove command.

### ruflo-goals (T2.P3)

| claim | citation | result |
|---|---|---|
| `CLI_PKG = '@claude-flow/cli@latest'` | `scripts/lib/ruflo-cli.mjs:L25` | PASS |
| `PLUGIN_ROOT` two levels up | `:L27` | PASS |
| built CLI = package name + `bin/cli.js` + `dist/src/index.js` | `:L35-L40` | PASS |
| candidates `<root>/../..` and `<root>/../../v3/@claude-flow/cli`; then PATH; then npx | `:L102-L105`, `:L110`, header `:L3`, `:L16` | PASS |
| env `RUFLO_PLUGIN_SKIP_LOCAL_CLI`, `RUFLO_PLUGIN_SKIP_PATH_CLI` | `:L102`, `:L110` | PASS |
| `research-list.mjs` prefers installed CLI | `scripts/research-list.mjs:L18`, `:L66` | PASS |
| fixture with `example.com` sources | `scripts/fixtures/research-records.json:L2` | PASS |
| test creates `~/.claude/plugins/cache/ruflo/ruflo-goals/0.0.0-test` in temp home | `scripts/test-cli-resolution-3558.mjs:L19-L25` | PASS (L21) |
| dossier fans out "across web" | `agents/dossier-investigator.md:L3` | PASS |
| `WRITERS` set | `hooks/guard.ts:L10` | PASS |
| `/goals-mod` peeks `memory_list` `horizons` limit 10 | `hooks/command.ts:L34` | PASS |
| status path | `hooks/status.ts:L11` | PASS |
| install; smoke expects "16 passed, 0 failed"; "pinned v3.6" | `README.md:L5-L9`, `:L50-L51`, `:L96` | PASS |

### agentic-qe-fleet (T2.P2; external clone)

| claim | citation | result |
|---|---|---|
| marketplace entry git-subdir, url, path, `ref v3.15.17`, sha `b177b23...` | `SRC:.claude-plugin/marketplace.json:L54-L64` | PASS |
| clone HEAD = pinned sha | `git rev-parse HEAD` | PASS |
| npm `agentic-qe@3.15.17` via `npx -y ... mcp` | `.mcp.json:L4-L9` (L7) | PASS |
| user-config env `AQE_LLM_PROVIDER`, `AQE_MAX_BUDGET_USD`, `AQE_MEMORY_BACKEND` | `.mcp.json:L10-L14` | PASS |
| userConfig defaults `llm_provider ""`, `max_budget_usd 0`, `memory_backend "hybrid"`, `guardMode "enforce"` | `.claude-plugin/plugin.json:L25-L64` | PASS (L31, L38, L46, L57) |
| providers `claude-code`, `claude`, `openrouter`, `ollama`; `llm-config.json` | `plugin.json:L29`, `:L36` | PASS |
| Node >= 22.13.0 with `npx` on PATH; network on first start; no other plugin | `README.md:L80-L82` | PASS |
| MCP server name `plugin:agentic-qe-fleet:agentic-qe` | `README.md:L20` | PASS |
| `.agentic-qe/memory.db`, `*.db/-wal/-shm/*.rvf` | `hooks/find.ts:L53`; `hooks/guard.ts:L40`; `plugin.json:L55` | PASS |
| status `.claude-flow/aqe-mod/status.json`, `MOD_NAME = 'aqe-mod'` | `hooks/status.ts:L13-L15` | PASS |
| `aqe init` hint | `hooks/command.ts:L98` | PASS |
| `.gitignore` excludes `.claude-plugin/types/`; vendored `ruflo-noun.d.ts` | `.gitignore:L2`; `hooks/ruflo-noun.d.ts:L1-L5` | PASS |
| no `fetch`/`child_process`/`spawn` in hooks or scripts | grep | PASS (grep hits are detection regexes in `hooks/scripts.ts:L142` and `scripts/smoke-mod.sh:L52`, not calls) |
| install lines (one-step and two-step); local `--plugin-dir` | `README.md:L5-L20`, `:L103-L107` | PASS |
| 11 agents / 9 commands / 9 skills; `plugin.json:L3` says 11 agents | `plugin.json:L3`; tree | PASS |
| events `session.start` L112, `tool.call` L130, `turn.complete` L163, `command.run` L170 | `hooks/register.ts` | PASS |

Dependency-claim result: 0 false claims. Three PASS* items with an off line number or a loose attribution (ruflo-core npx args line, ruflo-core `isRunnableCli` lines, ruflo-agent `managed.ts` fetch attribution). None changes an install or runtime decision.

## 3. Name collisions

Universe: 27 plugins; 56 agents, 48 commands, 94 skills (198 `<plugin>:<item>` names). Full lists in section 5.

### 3a. Bare-name duplicates across plugins (same type)
- Agents: none (56 names, 56 unique).
- Commands: none (48 names, 48 unique).
- Skills: none (94 names, 94 unique).

### 3b. Same bare name used for two types (all inside one plugin)
| name | plugin | types |
|---|---|---|
| `ruflo-status` | ruflo-core | command + skill |
| `witness` | ruflo-core | command + skill |
| `managed-agent` | ruflo-agent | command + skill |
| `create-plugin` | ruflo-plugin-creator | command + skill |

These match the reports. No cross-plugin cross-type duplicate exists.

### 3c. Collisions with this repository's `.claude/` (`/home/user/SOKKARY-Engine/.claude`)
Local inventory: 59 agent files (agent names from frontmatter `name:`), 33 skill dirs (32 with `SKILL.md`; `dual-mode` has none), 108 command files (89 distinct stems; most sit in namespace subdirectories such as `commands/swarm/`).

Same-type collisions (plugin agent vs local agent, plugin skill vs local skill, plugin command vs local command): none.

Cross-type bare-name matches:
| bare name | plugin item | local item |
|---|---|---|
| `api-docs` | ruflo-docs skill | agent `api-docs` (`.claude/agents/documentation/docs-api-openapi.md`) |
| `swarm-init` | ruflo-swarm skill | agent `swarm-init` (`.claude/agents/templates/coordinator-swarm-init.md`); commands `.claude/commands/swarm/swarm-init.md`, `.claude/commands/coordination/swarm-init.md` |
| `neural-train` | ruflo-intelligence skill | command `.claude/commands/training/neural-train.md` |
| `workflow-create` | ruflo-workflows skill | command `.claude/commands/workflows/workflow-create.md` |

Risk: low. Plugin items are namespaced (`ruflo-swarm:swarm-init`), local commands are namespaced by subdirectory (`swarm:swarm-init`), and agents and skills live in different registries. The risk is human or model confusion when invoking by bare name.

Not collisions but worth noting: local skill `browser` vs plugin `ruflo-browser` (plugin name, not an item name); generic plugin agent names `coder`, `researcher`, `reviewer` (ruflo-core), `tester` (ruflo-testgen), `architect`, `coordinator` (ruflo-swarm) do not exist as local agent names, but the CLAUDE.md agent catalogue uses the same words as subagent types.

## 4. Overall verdict

PASS. All 27 plugins reproduce exactly on file count, plugin.json name and version, agent/command/skill counts, hooks.json shape, function-hook events and `.mcp.json` content. All checked dependency claims for ruflo-core, ruflo-browser, ruflo-agent, ruflo-iot-cognitum, ruflo-goals and agentic-qe-fleet hold at the cited lines (three with minor line or attribution slips). Two prose count labels in T2.P1 are wrong (M1, M2). No bare-name duplicate exists across plugins, and no same-type collision exists with this repository's `.claude/`.

Facts the install and runtime phases should carry forward:
- Own MCP server: ruflo-core (`ruflo`, node launcher, falls back to unpinned `npx -y @claude-flow/cli@latest`) and agentic-qe-fleet (`agentic-qe`, `npx -y agentic-qe@3.15.17`). The other 25 depend on ruflo-core's server for tools.
- Command-hook `hooks.json`: ruflo-core only. The other 26 use function hooks (`modules: ["./register.ts"]`), which need the Claude Code function-hook engine.
- Runtime risk found during validation: the ruflo-iot-cognitum destructive-confirm guard does not match the documented `cognitum-iot remove <id>` form (section 2).
- Version split: ruvector 0.3.12 (browser) vs 0.3.13 (ruvector).

## 5. Appendix: all item names by plugin (reproduced)

| plugin | agents | commands | skills |
|---|---|---|---|
| ruflo-core | coder, researcher, reviewer, witness-curator | ruflo-status, witness | discover-plugins, init-project, ruflo-doctor, ruflo-status, witness |
| ruflo-swarm | architect, coordinator | swarm, watch | monitor-stream, swarm-init |
| ruflo-autopilot | autopilot-coordinator | autopilot-status, autopilot | autopilot-loop, autopilot-predict |
| ruflo-loop-workers | loop-worker-coordinator | ruflo-loop, ruflo-schedule | cron-schedule, loop-worker |
| ruflo-workflows | gaia-benchmark-runner, gaia-submission-coordinator, workflow-specialist | gaia-cost, gaia-history, gaia-leaderboard, gaia-run, gaia-submit, gaia-validate, gaia, workflow | gaia-architecture-comparison, gaia-debugging, gaia-submission, workflow-create, workflow-run |
| ruflo-agentdb | agentdb-specialist | agentdb, embeddings | agentdb-query, vector-search |
| ruflo-ruvector | vector-engineer | vector | vector-cluster, vector-embed, vector-hyperbolic, vector-setup |
| ruflo-knowledge-graph | graph-navigator | kg | kg-extract, kg-traverse |
| ruflo-intelligence | intelligence-specialist | intelligence, neural | intelligence-route, intelligence-transfer, neural-train |
| ruflo-adr | adr-architect | adr | adr-create, adr-index, adr-reindex, adr-review, adr-verify |
| ruflo-ddd | domain-modeler | ddd | ddd-aggregate, ddd-context, ddd-validate |
| ruflo-sparc | sparc-orchestrator | ruflo-sparc | sparc-implement, sparc-refine, sparc-spec |
| ruflo-security-audit | security-auditor | audit | dependency-check, security-scan |
| ruflo-aidefence | safety-specialist | aidefence | pii-detect, safety-scan |
| ruflo-protector | - | - | - |
| ruflo-testgen | tester | testgen | tdd-repair, tdd-workflow, test-gaps |
| ruflo-browser | browser-agent | ruflo-browser | browser-auth-flow, browser-extract, browser-form-fill, browser-intent, browser-login, browser-record, browser-replay, browser-scrape, browser-screenshot-diff, browser-test |
| agentic-qe-fleet | qe-chaos-engineer, qe-coverage-specialist, qe-flaky-hunter, qe-fleet-commander, qe-performance-tester, qe-quality-gate, qe-regression-analyzer, qe-requirements-validator, qe-security-scanner, qe-tdd-specialist, qe-test-architect | aqe-analyze, aqe-benchmark, aqe-chaos, aqe-costs, aqe-execute, aqe-fleet-status, aqe-generate, aqe-optimize, aqe-report | chaos-engineering-resilience, mutation-testing, qe-chaos-resilience, qe-coverage-analysis, qe-quality-assessment, qe-test-execution, qe-test-generation, risk-based-testing, tdd-london-chicago |
| ruflo-docs | docs-writer | ruflo-docs | api-docs, doc-gen |
| ruflo-ruvllm | llm-specialist | ruvllm | chat-format, llm-config, ruvllm-runtime |
| ruflo-agent | nested-coordinator, nested-leaf, nested-queen-leaf, nested-queen-researcher, nested-queen-reviewer, nested-queen, nested-researcher, nested-reviewer, wasm-specialist | managed-agent, wasm | managed-agent, managed-workflow, nested-subagents, wasm-agent, wasm-gallery |
| ruflo-plugin-creator | plugin-developer | create-plugin | create-mod, create-plugin, validate-plugin |
| ruflo-migrations | migration-engineer | migrate | migrate-create, migrate-validate |
| ruflo-observability | observability-engineer | observe | observe-metrics, observe-trace |
| ruflo-goals | deep-researcher, dossier-investigator, goal-planner, horizon-tracker | goals | deep-research, dossier-collect, goal-plan, horizon-track, research-synthesize |
| ruflo-federation | federation-coordinator | federation | federation-audit, federation-init, federation-status |
| ruflo-iot-cognitum | device-coordinator, fleet-manager, telemetry-analyzer, witness-auditor | iot | iot-anomalies, iot-firmware, iot-fleet, iot-register, iot-witness-verify |
