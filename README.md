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

## Starting a session

Everything starts on its own:

1. **Plugins** load from the `ruflo` marketplace: `ruflo-core`, `ruflo-swarm`, `ruflo-mods`, `ruflo-agentdb`, `ruflo-rag-memory`, `ruflo-console`, `ruflo-knowledge-graph`, `ruflo-intelligence`. Claude Code installs them under `~/.claude/plugins/` from `enabledPlugins` and `extraKnownMarketplaces` in `.claude/settings.json`; nothing is copied into the repo.
2. **MCP server** `ruflo` comes from `ruflo-core` (tools are named `mcp__plugin_ruflo-core_ruflo__*`). There is no project `.mcp.json`, so the server is not registered twice.
3. **Hooks** in `.claude/settings.json` run from `.claude/helpers/`. `ruflo-core` adds its own hooks; both share one dedupe key, so each side effect runs once.
4. **Daemon** starts the first time the Ruflo CLI runs (`claudeFlow.daemon.autoStart`). AI workers are off by default, so it does not spend tokens. It stops itself after 30 minutes idle or 12 hours.

The cloud environment setup script installs the pinned CLI globally:

```bash
#!/usr/bin/env bash
npm install -g --no-audit --no-fund ruflo@3.84.1
```

`ruflo-core` starts its MCP server from a local or global install when it finds one. Without this script it falls back to `@claude-flow/cli@latest`, so the version can change between sessions.

Do not run `ruflo init` in the setup script: it runs outside the repo and writes files there.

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

## Not included

- **`ruflo-protector`** and other plugins: add them to `enabledPlugins` in `.claude/settings.json`.

## Checks

```bash
ruflo metaharness score --path .
ruflo metaharness mcp-scan --path . --fail-on high
```

## Upgrading Ruflo

```bash
npx -y ruflo@<version> init upgrade
```

Then update the pinned version in the setup script, `CLAUDE.md` and this file.
