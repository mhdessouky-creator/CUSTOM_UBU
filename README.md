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
| `.mcp.json` | Ruflo MCP server (`claude-flow`), approved in `.claude/settings.json` |

## Starting a session

Everything Ruflo needs is committed and starts on its own:

1. The `claude-flow` MCP server starts from `.mcp.json`.
2. The hooks in `.claude/settings.json` run from `.claude/helpers/`.
3. The console plugin (`ruflo-console@ruflo`) loads from the `ruflo` marketplace.
4. The daemon starts the first time the Ruflo CLI runs (`claudeFlow.daemon.autoStart`). AI workers are off by default, so it does not spend tokens. It stops itself after 30 minutes idle or 12 hours.

**ONNX embeddings need `npm ci` once per session.** `ruflo` and `@claude-flow/embeddings` are pinned in `package.json` and must be installed side by side in `node_modules` (~1.7 GB, not committed). The cloud environment setup script does this:

```bash
#!/usr/bin/env bash
if [ -f CUSTOM_UBU/package.json ]; then (cd CUSTOM_UBU && npm ci --no-audit --no-fund); fi
```

Without it everything else works, but semantic search falls back to hash vectors. The model (`Xenova/all-MiniLM-L6-v2`) downloads on first use.

Do not run `ruflo init` in the setup script: it runs outside the repo and writes files there.

## Plugins

Only `ruflo-console` is enabled. The others (`ruflo-mods`, `ruflo-swarm`, `ruflo-protector`) can be added to `enabledPlugins` in `.claude/settings.json`.

## Upgrading Ruflo

```bash
npx -y ruflo@<version> init upgrade
```

Then update the pinned version in `package.json`, `.mcp.json`, `CLAUDE.md` and this file.
