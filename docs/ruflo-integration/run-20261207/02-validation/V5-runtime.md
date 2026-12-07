# V5: Independent runtime validation of T5

- Task: V5. It validates T5 (`05-runtime/T5-runtime.md`). V5 did not reuse T5's scratch HOME or project.
- Scratch root: `R=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/v5`
  - `$R/proj` is a fresh `cp -a /home/user/SOKKARY-Engine`, used unmodified.
  - `$R/projV` is a second `cp -a`. The variant changes only `.claude/settings.json`: it removes `extraKnownMarketplaces.ruflo` (github `ruvnet/ruflo`) and the two `@ruflo` enabledPlugins (`ruflo-mods`, `ruflo-console`). After the change it has 1 marketplace (`ruflo-local`) and 27 enabledPlugins.
  - The four HOMEs are all fresh and each holds only `.claude/.credentials.json` (mode 600, never printed) plus a hand-written `.claude.json` of the form `{"hasCompletedOnboarding":true,"projects":{"<copy>":{"hasTrustDialogAccepted":true,"allowedTools":[]}}}`.
    - `home`: original copy `proj`, sessions s1 and s2.
    - `home3`: original copy `proj`, debug session d1.
    - `home2`: variant `projV`, sessions v1, v2, v3 and f1.
    - `home4`: variant `projV`, sessions w1, w2 and f2.
- Every session ran with `cd <copy>`, `HOME=<home>`, stdin `</dev/null` and `claude -p --output-format stream-json --verbose --model haiku`. The raw output is in `$R/*.jsonl`, `$R/*.err` and `$R/w2-init.json`, and the counter is `$R/bin/c.py`.
- No changes from V5 reached the real repo or the real `~/.claude*`. Files under the real repo's `.claude-flow/` and `.swarm/` did change during the run, but none of them mention `ruflo-run/v5`. They come from the parent session's daemon.

## 1. First start and the GitHub marketplace

Command for each session: `cd $R/proj && HOME=$R/home claude -p ... --max-turns 1 "reply OK"`

| Session | HOME | Exit / time | `@ruflo-local` plugins in init | Other |
|---|---|---|---|---|
| s1 (first) | home | 0, 35 s, "OK" | **0/27** | agents 72; mcp: claude-flow connected |
| s2 (second, consecutive) | home | 0, 25 s, "OK" | **0/27** | agents 73; claude-flow pending |
| d1 (first, `--debug`) | home3 | 0, "OK" | **0/27** | claude-flow failed |

After s1 and s2, `$R/home/.claude/plugins/marketplaces/` is empty and `known_marketplaces.json` does not exist. Registration never finished.

Trimmed log from d1 (`$R/home3/.claude/debug/380b9149-….txt`):
```
23:02:13.978 Skipping orphaned enabledPlugins entry <p>@ruflo-local: marketplace not registered   (87 lines in total, incl. ruflo-mods@ruflo, ruflo-console@ruflo)
23:02:45.114 SessionStart:startup [command hook 3] finished with status 0 (30925ms)
23:02:45.126 installPluginsForHeadless: starting
23:02:45.129 [reconcile] 2 marketplace(s): ruflo(install), ruflo-local(install)
23:02:45.163 git clone: url=https://github.com/ruvnet/ruflo.git ref=default timeout=120000ms
23:02:47.886 (last line: .claude.json written; process exits; no "clone succeeded", no "installed marketplace")
```

Variant `projV` with the GitHub marketplace removed, fresh `home2`:

| Session | Exit / time | `@ruflo-local` in init | `known_marketplaces.json` |
|---|---|---|---|
| v1 (**first ever start**) | 0, 38 s, "OK" | **27/27** (agents 128) | `["ruflo-local"]` |
| v2 | 0, 43 s | 27/27 (agents 129) | same |
| v3 | 0 | 27/27 | same |
| w1 (first start, fresh home4) | 0 | **27/27** | — |
| w2 | 0 | 27/27 | — |

## 2. MCP servers: `plugin:ruflo-core:ruflo` and `claude-flow`

Results from session w2 (`$R/w2-init.json`):
```
mcp_servers: plugin:ruflo-core:ruflo connected · plugin:agentic-qe-fleet:agentic-qe connected · claude-flow connected
tools total 947: mcp__plugin_ruflo-core_ruflo__* = 400 · mcp__claude-flow__* = 400 · intersection of suffixes = 400 (0 unique to either)
                 mcp__plugin_agentic-qe-fleet_agentic-qe__* = 91
```

Both servers connect only when their packages are already cached:
- In home2, `plugin:ruflo-core:ruflo` failed in v1, v2, v3 and f1. Its log shows `CONNECT_TIMEOUT … 30000ms` while stderr shows `npm warn deprecated …`, meaning a cold `npx -y @claude-flow/cli@latest` was running. Later sessions then hit the cached "recent failure … retries automatically in 15 min".
- A manual `HOME=$R/home4 npx -y @claude-flow/cli@latest --version` took 48 s, which is longer than the 30 s connect limit.
- After that pre-warm, both servers connected in w1 and w2 (w1 had `claude-flow` and `ruflo` connected and `agentic-qe` pending).
- In v3, `claude-flow` also failed. Its stderr shows `error: moving "ruvector-onnx-embeddings-wasm" to cache dir failed: ENOENT`. `scripts/ruflo-bun.sh` empties a shared `${TMPDIR}/ruflo-bun-cache/mcp` on every launch, so concurrent launches can race on that directory.

## 3. Functional test

```
cd $R/projV && HOME=$R/home4 claude -p --output-format stream-json --verbose --model haiku --max-turns 3 \
  --allowedTools "mcp__plugin_ruflo-core_ruflo__memory_stats" -- "Call the tool ... once with no arguments, then reply with its raw JSON result verbatim."
→ exit 0, result success, num_turns 3
tool_use ToolSearch select:mcp__plugin_ruflo-core_ruflo__memory_stats → tool_reference found
tool_use mcp__plugin_ruflo-core_ruflo__memory_stats {}
tool_result: {"initialized": true, "totalEntries": 3, "entriesWithEmbeddings": 3, "embeddingCoverage": "100.0%",
  "namespaces": {"session": 3}, "backend": "sqlite (bridge, brute-force cosine)", "version": "3.0.0", "features": {...all true}}
```

The DB is `$R/projV/.swarm/agentdb-memory.db`. Its 3 session entries were written by the copy's own hooks, which explains why the count differs from T5's 0.

The same call failed in home2 (f1, `error_max_turns`): `plugin:ruflo-core:ruflo: "Skipping connection (recent failure cached …)"`. That failure is the cold-cache problem described in section 2.

## 4. Spot check of 5 random plugins

The 5 plugins were drawn with `random.seed(20261207)` from the 27 in w2. Each contribution was found in init and on disk under `$R/proj/.plugins`.

| Plugin | Init contribution | On disk |
|---|---|---|
| ruflo-aidefence | agent `ruflo-aidefence:safety-specialist` | `agents/safety-specialist.md` ✔ |
| ruflo-testgen | skill `ruflo-testgen:tdd-repair` | `skills/tdd-repair/SKILL.md` ✔ |
| ruflo-agentdb | command `ruflo-agentdb:agentdb` | `commands/agentdb.md` ✔ |
| ruflo-security-audit | agent `ruflo-security-audit:security-auditor` | `agents/security-auditor.md` ✔ |
| ruflo-ruvector | skill `ruflo-ruvector:vector-cluster` | `skills/vector-cluster/SKILL.md` ✔ |

The agent names match T5's per-plugin table rows 14, 16, 6, 13 and 7.

## Claim table

| Claim | T5 | V5 | Status |
|---|---|---|---|
| A first start in a fresh HOME loads 0/27 | 0/27 (A0) | 0/27 (s1), 0/27 (d1) | **CONFIRMED** |
| Cause: headless reconcile runs after an approximately 30 s SessionStart hook and clones GitHub `ruflo` first, then the 1-turn process exits | yes (debug) | identical sequence in d1: hook 30.9 s, reconcile `ruflo(install), ruflo-local(install)`, `git clone ruvnet/ruflo`, exit 2.7 s later | **CONFIRMED** |
| Registration completes "in a later session" | implied | **two consecutive** short sessions (s1, s2) both 0/27; marketplaces dir is still empty. Only a session that outlives the reconcile (T5's 170 s warm-up) registers | **REFUTED in part**: a later short session does not fix it |
| Removing the GitHub marketplace and the `@ruflo` plugins fixes the first start | not tested | 27/27 on the very first session in two fresh HOMEs (v1, w1) | new, **CONFIRMED fix** |
| Both `plugin:ruflo-core:ruflo` and `claude-flow` connected | connected in A and B | connected in w1 and w2; failed when caches were cold (v1–v3, f1) | **CONFIRMED**, but depends on a warm cache |
| Both expose the same 400 tools | 400/400 identical | 400 + 400, intersection 400 | **CONFIRMED** |
| agentic-qe exposes 91 tools | 91 | 91 | **CONFIRMED** |
| `memory_stats` functional call works | PASS (0 entries) | PASS (3 entries, live JSON) | **CONFIRMED** |
| Plugin contributions present (5 random) | all 27 listed | 5/5 present in init and on disk | **CONFIRMED** |

## Verdict

**T5 is CONFIRMED except for one point.**
- **Confirmed:** 0/27 load on the first start, and the cause is that the GitHub `ruvnet/ruflo` marketplace is reconciled first and its clone does not finish before a 1-turn `-p` session exits after the ~30 s SessionStart hook. The duplicate `ruflo`/`claude-flow` servers, with 400 identical tools each, the functional call and the plugin contributions all reproduced.
- **Refuted in part:** T5 implies that a later short session will pick the plugins up. It does not: the second consecutive short session also loaded 0/27. Only a session that lives long enough for the reconcile to finish registers the marketplace.
- **Fix:** removing the GitHub `ruflo` entry from `extraKnownMarketplaces` and the two `@ruflo` enabledPlugins makes the very first session load 27/27.
- **Additional risk:** the plugin and project MCP servers only connect when their package caches are warm. A cold `npx` start took 48 s, which is over the 30 s connect timeout. `scripts/ruflo-bun.sh` empties a shared bun cache directory on every launch, which can cause ENOENT races.
