# T3.S: `scripts/session-bootstrap.sh` v0.2.0 test evidence

- Script: `/home/user/SOKKARY-Engine/scripts/session-bootstrap.sh`, 524 lines. The spec is ARCHITECTURE.md §9 and the trust method is V2L.
- Scratch: `T=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/t3s`. The project was copied with `cp -a` to `$T/proj` and `HOME=$T/home`. Full logs are `$T/run*.log`, `$T/edge*.log` and `$T/*.detail.log`.
- Tools: claude 2.1.339, node v22.23.5, bun 1.4.4, ShellCheck 0.11.0.

## What changed

- The script now reads `.claude/settings.json` (`extraKnownMarketplaces`, `enabledPlugins`), `.mcp.json`, each marketplace's `.claude-plugin/marketplace.json`, each plugin's `plugin.json` and `.mcp.json`, and the `mcpServers` in `$HOME/.claude.json`. The fixed plugin list and github marketplace are gone. `RUFLO_PLUGINS` is now an extra explicit list of plugins to check.
- Phases: preflight, runtime (`RUFLO_VERSION` defaults to 3.85.0), mcp, plugins, trust (new), context, verify.
- Directory marketplaces are checked only with `claude plugin validate`. The script never runs `marketplace add` or `plugin install` for them. Remote marketplaces are reported, and are installed only when `BOOTSTRAP_INSTALL_REMOTE=1`. A remote plugin whose name is also enabled locally is never installed.
- MCP: the script adds no user-scope server when a project or enabled plugin already provides a ruflo or claude-flow server.
- Trust: opt-in with `BOOTSTRAP_TRUST_PROJECT=1`. The script merges `projects["<exact root>"].hasTrustDialogAccepted=true` through a temp file and `mv`, after writing a `.bootstrap-backup`. The root is the git top level, resolved with `pwd -P`. If `CLAUDE_CONFIG_DIR` is set, the script prints a warning.

## 1. Dry run

`HOME=$T/home bash proj/scripts/session-bootstrap.sh --dry-run --project $T/proj` → exit 0 (`$T/run0-dryrun.log`)

```
[0] ✓ read: 2 marketplaces, 29 plugins, 3 MCP servers
[1] · dry-run: bun add --global --no-cache ruflo@3.85.0
[2] · ruflo server from plugin ruflo-core: ruflo
    · ruflo server from project .mcp.json: claude-flow
    ✓ no user-scope server added (project already provides one; avoids a duplicate tool set)
[3] ! marketplace 'ruflo' is remote (github ruvnet/ruflo): not installed (set BOOTSTRAP_INSTALL_REMOTE=1)
    ✓ marketplace 'ruflo-local' (directory $T/proj/.plugins) validates; loaded in place
    · ruflo-mods@ruflo: remote   · ruflo-console@ruflo: remote
    ✓ 27 plugins found in directory marketplaces
[4] ! $T/proj is not trusted: project plugins and settings are ignored
[6] Fallback without trust:  cd $T/proj && claude --plugin-dir ./.plugins
    – trust  untrusted (opt-in not set)
```

## 2. Real run with trust opt-in

`HOME=$T/home BOOTSTRAP_SKIP_REINSTALL=1 BOOTSTRAP_TRUST_PROJECT=1 bash proj/scripts/session-bootstrap.sh --project $T/proj --skip context` → exit 0 (`$T/run1.log`)

```
[1] · installing ruflo@3.85.0 with bun (fresh download)
    ✓ ruflo ruflo v3.85.0
[2] ✓ no user-scope server added (project already provides one; avoids a duplicate tool set)
[3] ✓ 27 plugins found in directory marketplaces
[4] ✓ trusted $T/proj in $T/home/.claude.json
    MCP:   not registered: provided by plugin ruflo-core:ruflo, project .mcp.json:claude-flow
    Trust: $T/proj -> trusted (granted by bootstrap)
    ✓ plugins 27 found, 2 remote   ✓ trust trust granted   – context skipped
```

- Existing keys: before the run, `$T/home/.claude.json` held 9 keys written by the claude CLI. After the run all 9 were still there, and the only addition was `projects: {"$T/proj": {"hasTrustDialogAccepted": true}}`. The file mode is still 600, and `.claude.json.bootstrap-backup` was written.
- ruflo was not yet on PATH, so the runtime phase installed it even though `BOOTSTRAP_SKIP_REINSTALL` was set. Because `BUN_INSTALL=/root/.bun` is set in this environment, the global install went to the real `/root/.bun/bin/ruflo` (3.85.0), not to the scratch HOME.

## 3. Second run (idempotency)

The command was the same as in run 2 (`$T/run2.log`). It was repeated with the final script as `$T/run3-final-script.log`. Both exited 0.

```
[1] ✓ ruflo 3.85.0 already installed
[4] ✓ $T/proj already trusted
    ✓ trust  trusted
```

- `sha256sum -c` of `$T/home/.claude.json` against its hash after run 2 returned `OK`, so the file is unchanged.
- The detail logs record 0 `+` (executed-command) lines, so no mutating command ran.
- Compared with run 1, the only differences are the install line, which became "already installed", and the trust lines, which became "already trusted".

## 4. Edge cases

- Fresh HOME with no `.claude.json`, run with `--only trust` (`$T/edge1-fresh-home-trust.log`): the script created the file containing only `{"projects":{"$T/proj":{"hasTrustDialogAccepted":true}}}`. Exit 0.
- Fixture project with no `.mcp.json`, one plugin enabled that does not exist, and `RUFLO_PLUGINS="p1 other"`, run with `--dry-run --only mcp,plugins` (`$T/edge2-fixture.log`): exit 1. Output:
  - MCP: `dry-run: claude mcp add claude-flow --scope user ... -- /root/.bun/bin/ruflo mcp start`, reported as "would register (dry-run)".
  - Plugins: `✗ ghost@fx: missing (not in marketplace.json)` and `✗ other@?: missing (marketplace not declared) [extra, not enabled]`.
  - Fallback command: `claude --plugin-dir ./mk`.

## 5. ShellCheck

```
$ /tmp/claude-0/s/793831093468/scratchpad/tools/bin/shellcheck scripts/session-bootstrap.sh
shellcheck exit=0   (no findings; 2 SC2016 suppressions on the embedded JavaScript strings)
```

## Not tested

- The `context` phase in a real run. It was skipped as instructed and only exercised in the dry run.
- `BOOTSTRAP_INSTALL_REMOTE=1`.
- A `claude -p` probe to confirm that the 27 plugins load in the trusted copy. Load-after-trust is V2L's evidence, not re-run here.

## Revision R1 (fixes V3S D1 and D2)

Scratch: `R=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/t3s-r1`, with `HOME=$R/home`, `BUN_INSTALL=$R/bun` and `BOOTSTRAP_SKIP_REINSTALL=1`. The project was copied again after the integrator's change, so there is now 1 directory marketplace and 29 plugins, all `@ruflo-local`. Logs are in `$R/*.log`. The script is 538 lines; the help text is most of the growth.

### Changes

- **D1:** `usage()` now uses `awk`. It prints the title and the whole block between the 2nd and 3rd `# ====` rules.
- **D2, name validation:** this is done in the discovery node program, with values passed through `process.argv`.
  - Marketplace keys, MCP server names (from project, plugin and user scope) and bare `RUFLO_PLUGINS` entries must match `^[A-Za-z0-9][A-Za-z0-9._-]*$`.
  - `enabledPlugins` keys must split into exactly two such parts at `@`.
  - A marketplace location must have no control characters and must not start with `-`.
- **D2, rejections:** invalid names produce `REJECT` rows. They are counted, listed in the summary, and fail the plugins phase.
- **D2, defence in depth:** `row()` replaces control characters in every field.
- **Other hardening:**
  - `install_remote` matches with `grep -qF --`.
  - The fallback command is quoted with `printf %q`.
  - The script runs no jq or python, and no value is interpolated into code.

### Results

| Check | Result |
|---|---|
| `shellcheck` 0.11.0 | exit 0, no findings (`$R/lint.log`) |
| `bash -n` | exit 0 |
| `--help` | exit 0, 42 lines covering phases, usage, all env vars including `BOOTSTRAP_TRUST_PROJECT`, and exit codes (`$R/help.log`). An unknown option exits 2. |
| `--dry-run --project $R/proj` | exit 0. Output: `read: 1 marketplaces, 29 plugins, 3 MCP servers`, `ruflo-local validates`, `29 plugins found`, `0 remote`, MCP `provided by plugin ruflo-core:ruflo, project .mcp.json:claude-flow`, untrusted. Fallback: `claude --plugin-dir ./.plugins` (`$R/dryrun.log`) |
| Crafted keys (`$R/crafted`, `--dry-run --only mcp,plugins`) | exit 1, 5 rejections, nothing forged (`$R/crafted.log`) |

The crafted-key run rejected these five names:

```
! rejected invalid name: marketplace name "evil\nMKT\tfake\tdirectory\t/\tok"
! rejected invalid name: marketplace remote-x location "--malicious-option"
! rejected invalid name: enabledPlugins key "x@fx\nPLUG\tforged@evil\tenabled\tfound\nMCP\tproject .mcp.json\truflo\t{}"
! rejected invalid name: enabledPlugins key "a@b@c"
! rejected invalid name: MCP server name (project .mcp.json) "ruflo\nMCP\tplugin x\truflo"
· no project or plugin ruflo server found          <- forged MCP rows no longer suppress registration
✗ plugins    1 found, 0 missing, 0 remote, 5 rejected
```

`forged@evil` and the fake `fake` marketplace appear only inside the quoted rejection text. They are not listed as plugins or marketplaces.
