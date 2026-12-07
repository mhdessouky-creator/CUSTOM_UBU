# T4.V — Independent copy validation of `.plugins/`

- Date: 2026-12-07. Validator did not perform the copy.
- Destination: `/home/user/SOKKARY-Engine/.plugins/`
- Upstream ruflo: `ruflo-run/src` at `097b09ae850a71b8fda938f49469e35b9c1f8d91` (`git rev-parse HEAD` confirmed), `plugins/<name>` for 26 plugins.
- Upstream agentic-qe: `ruflo-run/ext/agentic-qe` at `b177b2315521376b83f2eed40e4994fd7581d067` (confirmed), `plugins/agentic-qe-fleet`.

## Verdict: PASS

The 27 destination plugin trees are byte-for-byte and mode-for-mode identical to upstream. No files are missing, extra, or changed, and no modes differ. The only entry outside the 27 is `.claude-plugin/marketplace.json`, which is expected. The marketplace is consistent, `claude plugin validate` passes, and the writer's copy manifest agrees with these results.

## Method

1. Upstream: `git ls-tree -r HEAD plugins/<p>` for each plugin gives the path, mode, and blob sha. Every upstream entry is `100644` or `100755`. There are no `120000` (symlink) or `160000` (submodule) entries.
2. Destination: `find .plugins/<p> -type f` for each plugin. For each file, `git hash-object --no-filters` gives the blob sha. The mode is `100755` if the user-exec bit is set, else `100644`.
3. Both inventories were written as sorted `plugin, relpath, mode, blob` rows and compared with `diff`. Result: identical, 816 rows each.
4. Also checked: `find .plugins -type l` found 0 symlinks. `find .plugins -type d -empty` found 0 empty directories. `find .plugins -not -type f -not -type d` found 0 other special files.

## Per-plugin results

| Plugin | Source | Upstream files | Dest files | Missing | Extra | Hash mismatch | Mode mismatch | 100755 files (matched) |
|---|---|---|---|---|---|---|---|---|
| agentic-qe-fleet | agentic-qe@b177b231 | 95 | 95 | 0 | 0 | 0 | 0 | 2 |
| ruflo-adr | ruflo@097b09ae | 43 | 43 | 0 | 0 | 0 | 0 | 4 |
| ruflo-agent | ruflo@097b09ae | 35 | 35 | 0 | 0 | 0 | 0 | 1 |
| ruflo-agentdb | ruflo@097b09ae | 33 | 33 | 0 | 0 | 0 | 0 | 1 |
| ruflo-aidefence | ruflo@097b09ae | 20 | 20 | 0 | 0 | 0 | 0 | 1 |
| ruflo-autopilot | ruflo@097b09ae | 21 | 21 | 0 | 0 | 0 | 0 | 1 |
| ruflo-browser | ruflo@097b09ae | 30 | 30 | 0 | 0 | 0 | 0 | 2 |
| ruflo-core | ruflo@097b09ae | 41 | 41 | 0 | 0 | 0 | 0 | 6 |
| ruflo-ddd | ruflo@097b09ae | 24 | 24 | 0 | 0 | 0 | 0 | 1 |
| ruflo-docs | ruflo@097b09ae | 20 | 20 | 0 | 0 | 0 | 0 | 1 |
| ruflo-federation | ruflo@097b09ae | 22 | 22 | 0 | 0 | 0 | 0 | 1 |
| ruflo-goals | ruflo@097b09ae | 32 | 32 | 0 | 0 | 0 | 0 | 1 |
| ruflo-intelligence | ruflo@097b09ae | 24 | 24 | 0 | 0 | 0 | 0 | 1 |
| ruflo-iot-cognitum | ruflo@097b09ae | 28 | 28 | 0 | 0 | 0 | 0 | 1 |
| ruflo-knowledge-graph | ruflo@097b09ae | 19 | 19 | 0 | 0 | 0 | 0 | 1 |
| ruflo-loop-workers | ruflo@097b09ae | 20 | 20 | 0 | 0 | 0 | 0 | 1 |
| ruflo-migrations | ruflo@097b09ae | 20 | 20 | 0 | 0 | 0 | 0 | 1 |
| ruflo-observability | ruflo@097b09ae | 20 | 20 | 0 | 0 | 0 | 0 | 1 |
| ruflo-plugin-creator | ruflo@097b09ae | 29 | 29 | 0 | 0 | 0 | 0 | 1 |
| ruflo-protector | ruflo@097b09ae | 27 | 27 | 0 | 0 | 0 | 0 | 1 |
| ruflo-ruvector | ruflo@097b09ae | 24 | 24 | 0 | 0 | 0 | 0 | 1 |
| ruflo-ruvllm | ruflo@097b09ae | 23 | 23 | 0 | 0 | 0 | 0 | 1 |
| ruflo-security-audit | ruflo@097b09ae | 21 | 21 | 0 | 0 | 0 | 0 | 1 |
| ruflo-sparc | ruflo@097b09ae | 25 | 25 | 0 | 0 | 0 | 0 | 1 |
| ruflo-swarm | ruflo@097b09ae | 50 | 50 | 0 | 0 | 0 | 0 | 2 |
| ruflo-testgen | ruflo@097b09ae | 23 | 23 | 0 | 0 | 0 | 0 | 1 |
| ruflo-workflows | ruflo@097b09ae | 47 | 47 | 0 | 0 | 0 | 0 | 2 |
| **Total (27)** | | **816** | **816** | **0** | **0** | **0** | **0** | **39** |

## Entries in `.plugins/` outside the 27 plugins

- `.claude-plugin/marketplace.json` is the only one. It was written by the integrator, is expected, and is not an upstream copy. `.claude-plugin/` contains nothing else.
- There are no other top-level files or directories: `ls -A` lists 28 entries, which are the 27 plugins plus `.claude-plugin`.

## marketplace.json checks

- Top-level keys are `name` (`ruflo-local`), `owner`, `metadata`, and `plugins`.
- `plugins` has 27 entries with 27 unique names. The set of names equals the set of plugin directories.
- For every entry, `source == "./<name>"`, the directory exists, and `name` equals `<name>/.claude-plugin/plugin.json` `.name`. Mismatches: none.

## `claude plugin validate /home/user/SOKKARY-Engine/.plugins`

- Claude Code version: 2.1.339.
- Result: `√ Validation passed`, exit code 0.
- The command validated the marketplace manifest and the `hooks/hooks.json` and `register.ts` of 26 plugins. Its per-hook lines are informational, for example "gating hook without .catch".
- It printed 9 advisories, marked "does not change the verdict". Each says the plugin's README lacks a `/plugin install ... --marketplace` line. The plugins are ruflo-ruvector, ruflo-knowledge-graph, ruflo-adr, ruflo-ddd, ruflo-sparc, ruflo-protector, ruflo-migrations, ruflo-observability, and ruflo-iot-cognitum. These advisories describe the upstream README content, which was copied unchanged. They are not copy defects.

## Copy manifest cross-check

The manifest is `docs/ruflo-integration/run-20261207/04-install/copy-manifest.tsv`. It has a header plus 816 rows.

- The `(plugin, relpath) -> (mode, blob_sha)` mapping in the manifest is exactly equal to the upstream `ls-tree` mapping: same 816 keys, same modes, same blobs.
- The manifest's `sha256` and `bytes` columns were recomputed against the destination files. Mismatches: 0.
- Conclusion: the manifest agrees with this independent validation.

## Differences found

None.
