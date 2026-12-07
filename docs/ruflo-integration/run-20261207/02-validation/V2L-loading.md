# V2L: independent validation of T2.L (plugin loading from `.plugins/`)

- Validator: V2L. I did not write T2.L. I re-ran every experiment from scratch and did not reuse T2.L's HOMEs, fixture or scripts.
- CLI: `claude --version` returned `2.1.339 (Claude Code)`. The source is `SRC=.../ruflo-run/src` at SHA `097b09ae850a71b8fda938f49469e35b9c1f8d91`.
- Scratch root: `V=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/v2l`. The fixture is `$V/proj`. Each claim ran under its own fresh HOME (`$V/h-val`, `h-b`, `h-b3`, `h-b4`, `h-c`, `h-c2`). I did not touch the real `~/.claude`, the real `~/.claude.json` or the repo, apart from this file.
- Test pair: `ruflo-core` (0.3.0) and `ruflo-adr` (0.5.8). Both were copied with `git -C $SRC archive HEAD plugins/<name> | tar -x`.
- Raw evidence is in `$V/out/*.jsonl` and `*.err`. The helpers are `$V/bin/run.sh` (`HOME=<iso> claude -p --model haiku --max-turns 1 --output-format stream-json --verbose [extra] "reply OK"`) and `$V/bin/summ.py`, which prints the ruflo/adr entries of the `system/init` event.

Fixture:

```
$V/proj/.plugins/.claude-plugin/marketplace.json
  {"name":"v2l-local","owner":{"name":"v2l"},"plugins":[{"name":"ruflo-core","source":"./ruflo-core"},{"name":"ruflo-adr","source":"./ruflo-adr"}]}
$V/proj/.claude/settings.json
  {"extraKnownMarketplaces":{"v2l-local":{"source":{"source":"directory","path":"./.plugins"}}},
   "enabledPlugins":{"ruflo-core@v2l-local":true,"ruflo-adr@v2l-local":true}}
```

## Results

| Claim | T2.L verdict | My command | My trimmed output | Verdict |
|---|---|---|---|---|
| (a) `claude plugin validate` accepts a `.plugins/` marketplace with `"source":"./<name>"` | VERIFIED | `cd $V/proj && HOME=$V/h-val claude plugin validate ./.plugins` (also `./.plugins/ruflo-adr`) | `Validating marketplace manifest: .../v2l/proj/.plugins/.claude-plugin/marketplace.json` / `‼ 1 warning: description: No marketplace description provided` / `√ Validation passed with warnings` exit=0. Plugin: `Provides: skills: ruflo-adr:adr-create … commands: ruflo-adr:adr, agents: ruflo-adr:adr-architect` / `√ Validation passed with warnings` exit=0. The warnings are TS type errors in `hooks/codex.ts` and ICON_MISSING. Neither is blocking. | **CONFIRMED** |
| (b1) Untrusted project: the settings are silently ignored | VERIFIED (plugins: [] when untrusted) | `run.sh b-untrusted $V/h-b $V/proj` (fresh HOME) | exit=0, `result: success OK`, no ruflo plugins, `agents: []`, `mcp_servers: []`. `h-b/.claude.json` has `projects: {}`. No error was printed. | **CONFIRMED** |
| (b2) Relative `./.plugins` with `enabledPlugins` auto-loads at the project root once trusted | VERIFIED | Python sets `projects["$V/proj"]={"hasTrustDialogAccepted":true}` in `$V/h-b/.claude.json`, then `run.sh b-trusted $V/h-b $V/proj` | `plugins: ruflo-core@v2l-local path=.../v2l/proj/.plugins/ruflo-core v0.3.0; ruflo-adr@v2l-local path=.../proj/.plugins/ruflo-adr v0.5.8`. `agents: [ruflo-adr:adr-architect, ruflo-core:coder, ruflo-core:researcher, ruflo-core:reviewer, ruflo-core:witness-curator]`. `mcp_servers: [plugin:ruflo-core:ruflo pending]`. `known_marketplaces.json` then holds the path resolved to an absolute one, `.../v2l/proj/.plugins`. `installed_plugins.json` is `{"version":2,"plugins":{}}`. | **CONFIRMED** |
| (b3) Trust requirement and a non-interactive grant | Flag in `~/.claude.json` `projects.<path>.hasTrustDialogAccepted` | (i) A brand-new HOME `h-b3` whose only file is `.claude.json` = `{"projects":{"$V/proj":{"hasTrustDialogAccepted":true}}}`, run `b3-preseed`. (ii) HOME `h-b4` with the same flag set on the parent dir `$V` only, run `b4-parenttrust`. | (i) exit=0, both plugins loaded with all 5 agents. The CLI merged its own keys into the file and kept the project entry. (ii) exit=0, `agents: []`, so no plugins loaded. | **CONFIRMED**, with a refinement: the key must be the exact absolute project-root path. Trusting a parent directory did not count in `-p` mode. |
| (c) `--plugin-dir` loads from a hidden directory | VERIFIED | `run.sh c-single $V/h-c $V/noproj --plugin-dir $V/proj/.plugins/ruflo-adr`; `run.sh c-folder $V/h-c2 $V/proj --plugin-dir ./.plugins` (both HOMEs untrusted) | c-single: `[('ruflo-adr','ruflo-adr@inline')]`, `agents: ['ruflo-adr:adr-architect']`. c-folder: `[('ruflo-adr','ruflo-adr@inline'),('ruflo-core','ruflo-core@inline')]`, all 5 agents. No trust was needed. The marketplace and settings were not used: the source is `@inline`, not `@v2l-local`. | **CONFIRMED** |
| (d) Read in place: an edit under `.plugins/<name>` shows up in the next session without a reinstall | VERIFIED | Added `$V/proj/.plugins/ruflo-adr/agents/v2l-probe.md` and edited `ruflo-core/agents/coder.md`, then `run.sh d-after-edit $V/h-b $V/proj` with no install or update step. The probe was removed afterwards. | `agents: ['ruflo-adr:adr-architect','ruflo-adr:v2l-probe',…]`. The plugin path is still `.../proj/.plugins/ruflo-adr`. `installed_plugins.json` is still empty and there is no `cache/` dir for these plugins. | **CONFIRMED** for the auto-load route. I did not re-run T2.L's `plugin install` cache-copy sub-claim. |
| (e) Name prefix `<plugin>:<name>` for agents, skills and commands | VERIFIED | Taken from the `system/init` of `b-trusted`, plus the `validate` "Provides" list | agents `ruflo-core:coder`, `ruflo-adr:adr-architect`; skills `ruflo-adr:adr-create`, `ruflo-core:ruflo-status`; slash_commands `ruflo-core:witness`, `ruflo-adr:adr`; MCP `plugin:ruflo-core:ruflo`. **Exception:** slash command `adr-mod` is unprefixed. It is registered at runtime by `ruflo-adr/hooks/register.ts:35` (`$.command.register({ name: 'adr-mod' })`). It appears in `b-trusted` and `c-single` and is absent in `b-untrusted`. | **CONFIRMED** for file-based components. Hook-module-registered commands are not prefixed, which T2.L did not observe. |

## Overall verdict

**T2.L CONFIRMED.** All five claims reproduced independently with a different second plugin (`ruflo-adr` in place of T2.L's synthetic probe). There are two refinements:

1. Trust is keyed on the exact project-root path. Trusting a parent directory did not enable the plugins in `-p` mode.
2. Runtime commands registered by a plugin's hooks module (`/adr-mod` from ruflo-adr) are not namespaced, so they could collide with project or other-plugin commands.

## Non-interactive trust method (verified)

Before the first `claude -p` session, write the project's exact absolute root path into the user config `$HOME/.claude.json`:

```json
{"projects": {"/abs/path/to/project-root": {"hasTrustDialogAccepted": true}}}
```

Merge it into an existing file. A fresh HOME whose `.claude.json` holds only this key works, because the CLI fills in the rest on first start (run `b3-preseed`). There is no CLI flag that grants trust. `claude --help` only notes that `-p` skips the trust dialog: untrusted project plugin settings are then ignored silently. Fallback without trust: `--plugin-dir ./.plugins`.
