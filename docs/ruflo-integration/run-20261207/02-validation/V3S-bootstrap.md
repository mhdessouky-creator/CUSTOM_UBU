# V3S: independent validation of T3.S (`scripts/session-bootstrap.sh` v0.2.0)

- Validator: V3S. I did not write T3.S. I did not edit the script, and I did not reuse T3.S scratch dirs.
- Inputs: `scripts/session-bootstrap.sh` (524 lines), `03-architecture/T3S-bootstrap-test.md`, and `03-architecture/ARCHITECTURE.md` §9.
- Scratch: `D=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/v3s`. The project copies are `$D/proj`, `$D/proj "c" x` (a path with a space and quotes), `$D/proj-d` and `$D/proj-e`. Each case used its own HOME (`$D/home`, `home-c`, `home-d`, `home-e`), with `BUN_INSTALL=$D/bun`, `NO_COLOR=1` and `BOOTSTRAP_SKIP_REINSTALL=1`. The logs are `$D/*.log`, `$D/*.detail.log`, `$D/probe*.jsonl` and `$D/probe3.debug.txt`.
- Tools: claude 2.1.339, node v22.23.5, bun 1.4.4, ShellCheck 0.11.0.
- Isolation: a hash of the `find /root/.bun -maxdepth 3` listing was identical before and after every test (`ROOT-BUN-UNCHANGED`).

## Results

| # | Check | Result | Evidence |
|---|---|---|---|
| 1 | No hard-coded plugin list. `RUFLO_PLUGINS` only adds to it. | PASS | `grep` finds no plugin names. `RUFLO_PLUGINS` defaults to an empty string (L57). Extras are reported as `[extra, not enabled]`, and `settings.json` is never edited. A hash of `settings.json`, `.mcp.json` and `marketplace.json` was unchanged after a real run. With `RUFLO_PLUGINS="ruflo-goals extra-x"` (`d2.log`), the output was `ruflo-goals@ruflo-local found` and `extra-x@? missing … [extra, not enabled]`. |
| 2 | The script reads the current directory, not a fixed list. | PASS | `[0] read: 2 marketplaces, 29 plugins, 3 MCP servers` comes from the copy's own `settings.json`. In case d, adding 2 entries changed the count to 31. |
| 3 | Directory marketplaces are validated but not installed. | PASS | Only `claude plugin validate "$loc"` runs, and `$loc` is an absolute `path.resolve` result. There is no `marketplace add` or `plugin install` on the directory path. Every `*.detail.log` has 0 executed `+` lines. |
| 4 | Remote marketplaces are opt-in. | PASS (script) / NOTE | Output: `marketplace 'ruflo' is remote … not installed (set BOOTSTRAP_INSTALL_REMOTE=1)`. **Note:** Claude Code's own headless reconcile still clones `ruvnet/ruflo` and loads `ruflo-mods@ruflo` and `ruflo-console@ruflo` (see `probe3.debug.txt` L539 and `probe4`), so the opt-in governs only the script. The spec name is `BOOTSTRAP_ALLOW_REMOTE_MARKETPLACES`; the script uses `BOOTSTRAP_INSTALL_REMOTE`. |
| 5 | No duplicate user-scope ruflo MCP | PASS | Output: `ruflo server from plugin ruflo-core: ruflo` and `… project .mcp.json: claude-flow`, then `no user-scope server added`. `jq .mcpServers home/.claude.json` returns `null`, and `claude mcp list` shows only the project `claude-flow`. `BOOTSTRAP_FIX_DUPLICATES` (spec §9.6) is not implemented; the script only reports. |
| 6 | Trust is opt-in. | PASS | In the dry run and in runs without `BOOTSTRAP_TRUST_PROJECT=1`, the script printed `… is not trusted`, wrote no `projects` key, and printed the fallback `claude --plugin-dir ./.plugins`. |
| 7 | The trust merge is atomic and keeps other keys. | PASS | `mktemp "$USER_CONFIG.XXXXXX"`, then node `writeFileSync`, then `chmod 600` and `mv -f`. In case c, the result equals the pre-merge backup with only the new project key added (`FINAL == BACKUP except new project key`). The 14 keys are kept, including `/some/other/project` with `allowedTools`, `"/weird \"quoted\" path/x"`, `mcpServers.other-server`, the unicode value and the null value. The mode is 600. |
| 8 | JSON quoting of a root that has spaces and quotes | PASS | The root `…/proj "c" x` is passed as argv to node and serialized by `JSON.stringify`. `jq .projects` shows the key `"…/proj \"c\" x"`. The result is valid JSON, and a rerun leaves it unchanged (`sha256sum -c` OK). |
| 9 | `set -Eeuo pipefail` and an ERR trap | PASS | L48 and L121-122. `main … \|\| exit $?` avoids a double report. |
| 10 | No `eval` of untrusted JSON | PASS | `grep -cw eval` returns 0. The JSON is parsed only by node with `JSON.parse`, and the values reach commands as quoted single arguments. |
| 11 | `shellcheck` and `bash -n` | PASS | `shellcheck` exits 0. `bash -n` exits 0. `-o all` gives only style or info findings (SC2250 braces, SC2310/SC2312 set -e inside conditions, SC2249). |
| 12 | (a) `--dry-run` | PASS (minor) | Exit 0, and `a.detail.log` has 0 `+` lines. No `projects` key or `mcpServers` were written. **Minor:** phase 5 prints `✓ daemon running` after `dry-run: ruflo daemon start`. |
| 13 | (b) Real run with trust and `--skip context`, run twice | PASS | Both runs exit 0. Run 1: `trusted … in …/home/.claude.json`, and a `.bootstrap-backup` was written. Run 2: `already trusted`. The `.claude.json` hash is identical across runs (`HASH-SAME`). `claude mcp list` lists the same single server (`claude-flow: bash scripts/ruflo-bun.sh mcp start`); only its connection-error text changed, because the launcher downloads `ruflo@latest` on each start. |
| 14 | (c) An existing `~/.claude.json` with other keys | PASS (note) | See rows 7 and 8. **Note:** `.bootstrap-backup` is not the original file. `claude plugin validate`, which runs in phase 3 before trust, already rewrote the file: the CLI's own first-start migration dropped `"theme"` and added 7 keys. I reproduced this with `claude plugin validate` alone on a copy. |
| 15 | (d) An enabled plugin that is missing from `.plugins` | PASS | Exit 1. Output: `✗ ruflo-ghost@ruflo-local: missing (not in marketplace.json)`, `✗ nope@undeclared-mkt: missing (marketplace not declared)` and `✗ plugins 27 found, 2 missing, 2 remote`. With a plugin's `plugin.json` removed, the output is `✗ ruflo-adr@ruflo-local: missing (no plugin.json)`. |
| 16 | (e) `--help` | **FAIL** | Exit 0, but the output is 1 line: ` SOKKARY Engine — Claude Code session bootstrap (v0.2)`. In `usage()`, the range `sed -n '3,/^# ====/p'` ends at L4, which is the `# ====` rule right under the title, so the phases, usage and settings text is never printed. The same 1-line usage is printed for an unknown option, which exits 2. `--only` with no value exits 1, not 2. |
| 17 | Injection risk from `settings.json` and `marketplace.json` values | **DEFECT (spoofing, no code execution)** | The node to bash channel is tab/newline-separated with no escaping. In case e, an `enabledPlugins` key `"x@ruflo-local\nPLUG\tforged@evil\tenabled\tfound\nMCP\tproject .mcp.json\truflo\t{}"` produced `forged@evil found` and `ruflo server from project .mcp.json: ruflo`. That suppressed the user-scope MCP registration (`e.log`). See the list below. |
| 18 | Live load: fresh `claude -p … "reply OK"` from the trusted `$D/proj` | **0 / 27 @ruflo-local** (first 3 sessions) | `probe.jsonl`, `probe2.jsonl` and `probe3.jsonl`: `init.plugins` has 11 entries (synced and builtin only) and 0 `@ruflo-local`. The debug log shows `Skipping orphaned enabledPlugins entry …@ruflo-local: marketplace not registered` (×29). `installPluginsForHeadless` starts only after the project SessionStart hook 3 finishes (26.7 s), clones github `ruflo` first, and the 1-turn session exits before that completes. This is the T5 §2a first-start caveat. |
| 19 | Load after a warm-up (supplementary) | 27 / 27 @ruflo-local | A longer session (`sleep 60`, 3 turns) completed registration: `known_marketplaces.json` holds `ruflo` (github) and `ruflo-local` (directory, absolute path). A fresh probe (`probe4.jsonl`) then showed 40 plugins: **27 @ruflo-local**, plus `ruflo-mods@ruflo` and `ruflo-console@ruflo`, and 129 agents. |

## Injection review: values from `settings.json` and `marketplace.json` used in commands

1. **Row forging (demonstrated).** Marketplace names, plugin keys, `source.path`, `source.repo` and `source.url`, and server names can contain `\t` or `\n`. These are emitted raw into the TSV rows (`DISCOVER_JS` `row()`), so a repository's settings can forge `PLUG …found`, `MKT` or `MCP` rows. The effect is a false status report, or a skipped `claude mcp add`. Fix: reject control characters in node, or emit NUL-separated or JSON-escaped fields.
2. `install_remote` (only with `BOOTSTRAP_INSTALL_REMOTE=1`):
   - `claude plugin marketplace add "$loc"`: `loc` is `src.repo||src.url||src.path` taken verbatim. It is quoted, so there is no shell injection, but a value that starts with `-` is read as an option.
   - `grep -q "\"$mkt\""`: the marketplace name is used as a regex and a substring, so a crafted or overlapping name could false-match "present" and skip the add.
   - `claude plugin install --scope user "$key"`: quoted; same option-like caveat.
3. `claude plugin validate "$loc"`: safe. `loc` is always absolute (`path.resolve`).
4. Display only: names and paths are printed raw, so ANSI escape sequences in names reach the terminal. The fallback line `cd $PROJECT_ROOT && claude$dirs` is not shell-quoted; in case c it printed `cd …/proj "c" x && …`, which breaks on copy and paste.
5. Not from JSON: `RUFLO_VERSION`, `RUFLO_MCP_NAME` and `RUFLO_MCP_TOOLS` come from the operator's environment and are passed as quoted single arguments.

## Other notes

- **Trust write:** read, modify, then rename, with no lock. A concurrent `claude` write between the read and the `mv` would be lost. If `~/.claude.json` is a symlink, `mv -f` replaces the link with a regular file. Each write overwrites `.bootstrap-backup`.
- **Spec gaps:** §9.3 env name differs (row 4). §9.5 puts trust before plugins; the script runs it after, which does no harm. §9.6 `BOOTSTRAP_FIX_DUPLICATES` is missing. §9.7 has no warning about ruflo-core's `npx @latest` fallback. §9.8 `BOOTSTRAP_PROBE` is not implemented. §9.4 says `RUFLO_PLUGINS` should be a subset filter; the script makes it additive, which matches the user's instruction and so is acceptable.
- **The summary overstates readiness.** It says `validates; loaded in place` and `trust granted`, yet the next short headless session loads 0/27 (row 18). Readiness needs either a warm-up session or a check like `BOOTSTRAP_PROBE`, and the script provides neither.

## Verdict: **PASS-WITH-NOTES**

The core requirement is met. The script reads the project's own `settings.json`, marketplaces and `.mcp.json`, and has no predefined list. Directory marketplaces are only validated, remote ones are opt-in, no duplicate MCP server is added, and trust is opt-in, exact-root, atomic, key-preserving and quote-safe. Runs are idempotent and nothing touched `/root/.bun`.

Defects to fix:
- (1) `--help` prints only the title.
- (2) The unescaped TSV channel lets project JSON forge status rows; this was demonstrated, but it does not execute code.
- (3) The script gives no probe or warm-up, and the first headless sessions after the bootstrap load 0/27 @ruflo-local. After registration the count is 27/27.
