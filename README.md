# Claude Code Workshop

Claude Code project with the full Ruflo CLI install (`ruflo@3.84.1`, pinned).

## Layout

| Path | What |
|---|---|
| `src/` | Source code |
| `tests/` | Tests |
| `docs/` | Documentation |
| `config/` | Configuration |
| `scripts/` | Scripts (`session-start.sh` runs at every session start) |
| `CLAUDE.md` | Instructions Claude follows in this repo |
| `.claude/` | Settings, hooks, 89 agents, 40 skills, 21 commands, helpers |
| `.claude-flow/` | Ruflo runtime config (`config.yaml`); data, logs and sessions are gitignored |
| `.mcp.json` | Ruflo MCP server (`claude-flow`), approved in `.claude/settings.json` |

## Starting a session

Nothing to run. Everything Ruflo needs is committed:

1. The `claude-flow` MCP server starts from `.mcp.json`.
2. The hooks in `.claude/settings.json` run from `.claude/helpers/`.
3. `scripts/session-start.sh` checks the install and tells Claude what to run.

Optional cloud environment setup script, to make the first MCP start faster:

```bash
#!/usr/bin/env bash
npx -y ruflo@3.84.1 --version >/dev/null 2>&1 || true
```

Do not run `ruflo init` in the setup script: it runs outside the repo and writes files there.

## Not included

- **Plugins** (`ruflo-mods`, `ruflo-swarm`, `ruflo-console`, `ruflo-protector`): left out on purpose. Add later with `npx -y ruflo@3.84.1 init --force --mods`, or enable them in `.claude/settings.json`.
- **Daemon**: off. It runs workers that spend tokens. Start on request: `npx -y ruflo@3.84.1 daemon start`.
- **ONNX embeddings model**: download on first use: `npx -y ruflo@3.84.1 embeddings init`.

## Upgrading Ruflo

```bash
npx -y ruflo@<version> init upgrade
```

Then update the pinned version in `.mcp.json`, `scripts/session-start.sh`, `CLAUDE.md` and this file.
