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

1. **Plugins** load from the `ruflo` marketplace: `ruflo-core`, `ruflo-swarm`, `ruflo-mods`, `ruflo-agentdb`, `ruflo-console`.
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

`.harness/mcp-policy.json` is Ruflo's own policy (policyVersion 2), with `approvedServers: ["ruflo"]`. `RUFLO_MCP_ENFORCE_POLICY=1` in `.claude/settings.json` turns it on: MCP tools that run shell, network or file writes (`terminal_execute`, `http_fetch`, `hooks_fast-apply`, `hooks_codemod`, `github_*`, `browser_*`) are denied. Memory, swarm, hooks and agent tools are not affected. Claude Code's own Bash, Edit and Write tools follow `.claude/settings.json`, not this policy.

## Model routing

`ruflo hooks model-route --task "..."` returns a tier: `haiku`, `sonnet` or `opus`. Pass the alias to the Agent tool; Claude Code maps it to the current model. Do not use full model IDs from Ruflo: 3.84.1 hardcodes older ones for its direct-API path (`agent_execute`), which needs `ANTHROPIC_API_KEY`.

## Not included

- **ONNX embeddings**: removed. They did not change the MetaHarness score, are not part of Ruflo's standard install, and memory does not survive a cloud session.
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
