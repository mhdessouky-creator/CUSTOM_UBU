# V1: Independent validation of T1a / T1b baseline

Validator: V1 (did not author T1a/T1b). Files checked (not edited):
- `docs/ruflo-integration/run-20261207/00-baseline/coverage-manifest.md`
- `docs/ruflo-integration/run-20261207/00-baseline/agent-catalog.md`

`$SRC=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`; `$AG=/home/user/SOKKARY-Engine/.claude/agents`. JSON parsed with `python3 -I`.

| # | Claim | Manifest value | Reproduced value | Command | Result |
|---:|---|---|---|---|---|
| 1 | Source SHA | 097b09ae850a71b8fda938f49469e35b9c1f8d91 | 097b09ae850a71b8fda938f49469e35b9c1f8d91 | `git -C $SRC rev-parse HEAD` | PASS |
| 2 | v3/implementation immediate entries | 16 (2 blob, 14 tree) | 16 (2 blob, 14 tree) | `git -C $SRC ls-tree HEAD v3/implementation/ \| awk '{print $2}' \| sort \| uniq -c` | PASS |
| 3 | v3/implementation tracked files | 138 | 138 | `git -C $SRC ls-tree -r -l HEAD v3/implementation \| awk '{n++} END{print n}'` | PASS |
| 4 | v3/implementation total bytes | 2579893 | 2579893 | same, `awk '{b+=$4} END{print b}'` | PASS |
| 5 | Per-entry files/bytes (all 16 rows) | e.g. adrs 91/1720273, v3-migration 9/123832, swarm-plans 7/118420 | all 16 rows identical | `ls-tree -r -l` grouped by 3rd path component | PASS |
| 6 | Hidden paths under v3/implementation | 0 | 0 | `git -C $SRC ls-tree -r --name-only HEAD v3/implementation \| grep -c '/\.'` | PASS |
| 7 | README Directory Structure lists 9 entries; 7 immediate entries unlisted | 9 / 7 | 9 listed (lines 7-18); unlisted: PLUGIN_INTEGRATION.md, README.md, hooks, init, plugins, reports, v3-migration | `git -C $SRC show HEAD:v3/implementation/README.md \| sed -n '5,18p'` | PASS |
| 8 | plugins/ immediate dirs | 48 | 48 (plus 2 blobs: README.md, .gitattributes) | `git -C $SRC ls-tree HEAD plugins/ \| awk '$2=="tree"' \| wc -l` | PASS |
| 9 | Tracked files across plugin dirs | 2379 | 2381 under plugins/ minus 2 top-level blobs = 2379 | `git -C $SRC ls-tree -r --name-only HEAD plugins \| wc -l` | PASS |
| 10 | Per-plugin spot-check (ruflo-console 811/hooks 379; ruflo-core 41/1; ruflo-adr 43/10; ruflo-rure 14/0) | as listed | identical | `git ls-tree -r --name-only HEAD plugins/<d>[/hooks] \| wc -l` | PASS |
| 11 | Every plugin dir has .claude-plugin/plugin.json | yes (48/48) | 48/48 present | `git cat-file -e HEAD:plugins/<d>/.claude-plugin/plugin.json` loop | PASS |
| 12 | plugins/README.md headline count | 32 (lines 3, 92, 142) | 32 on lines 3, 92, 142 | `git show HEAD:plugins/README.md \| sed -n '3p;92p;142p'` | PASS |
| 13 | marketplace.json entries | 49 | 49 | `json.load(...)['plugins']` length | PASS |
| 14 | External (non-string source) entries | 3: agentic-qe-fleet, agentdb, agentic-flow | same 3 (git-subdir) | python filter `not isinstance(source,str)` | PASS |
| 15 | Local entries / `directory/` subfolder sources | 46 / 2 (ruflo-ai-team, ruflo-x-gateway) | 46 / 2, same two | python filter | PASS |
| 16 | Plugin dirs with no marketplace entry | ruflo-chatgpt-federation, ruflo-rure | ruflo-chatgpt-federation, ruflo-rure; no local entry points at a missing dir | set difference dirs vs `source.split('/')[2]` | PASS |
| 17 | Requested-name count | 27 (brief said 30) | 27, all unique | python `len(req)`, `len(set(req))` | PASS |
| 18 | 26 requested names resolve to local `plugins/<name>/` + matching `./plugins/<name>` marketplace source | 26 | 26 | python: name in dirs and source == `./plugins/<name>` | PASS |
| 19 | agentic-qe-fleet: external only, url/path/ref/sha | proffesor-for-testing/agentic-qe.git, plugins/agentic-qe-fleet, v3.15.17, b177b231... | identical; no local dir | python print of entry | PASS |
| 20 | Owner map: 16 entries -> T2.01..T2.16, none unowned | 16 owned, 1:1, alphabetical | 16 entries in manifest table 2a and section 6 map 1:1 to T2.01-T2.16; no gaps or repeats; entry set equals reproduced ls-tree set | read manifest vs row 2 output | PASS |
| 21 | Agent catalog: d965c51 is ancestor of HEAD; empty diff on .claude/agents | ancestor, empty | ancestor; `diff --stat` empty; `git status --porcelain .claude/agents` empty | `git merge-base --is-ancestor d965c51... HEAD`; `git diff --stat d965c51 HEAD -- .claude/agents` | PASS |
| 22 | Agent file count | 60 | 60 | `find $AG -type f \| wc -l` | PASS |
| 23 | Hidden files in agents | none | 0 | `find $AG -name '.*' \| wc -l` (excluding `.`) | PASS |
| 24 | Distinct names / duplicates | 60 / none | 60 distinct / no duplicates | first `^name:` per file, `sort -u \| wc -l`; `uniq -d` empty | PASS |
| 25 | `mcp__plugin_ruflo-core_ruflo__` files / refs | 21 / 280 | 21 / 280 | `grep -rl` / `grep -ro ... \| wc -l` | PASS |
| 26 | `mcp__github__` files / refs | 5 / 51 | 5 / 51 | same | PASS |
| 27 | No other mcp__ prefixes | only those two | only those two | `grep -rhoE 'mcp__[A-Za-z0-9_-]+__' \| sort \| uniq -c` | PASS |
| 28 | Row spot-check sync-coordinator (core 43, gh 14) | 43 / 14 | 43 / 14 | `grep -o <prefix> github/sync-coordinator.md \| wc -l` | PASS |
| 29 | Row spot-check issue-tracker (20 / 11) | 20 / 11 | 20 / 11 | same | PASS |
| 30 | Row spot-check pr-manager (21 / 6) | 21 / 6 | 21 / 6 | same | PASS |
| 31 | Row spot-check github-modes (core 8) | 8 | 8 | same | PASS |
| 32 | Row spot-check collective-intelligence-coordinator (30), hierarchical-coordinator (22), pii-detector (1) | 30 / 22 / 1 | 30 / 22 / 1 | same | PASS |
| 33 | Row 2 name: analysis/code-analyzer.md is `analyst`, type code-analyzer | analyst / code-analyzer | analyst / code-analyzer | `head -5` | PASS |
| 34 | `model` only in browser-agent.yaml (sonnet, under routing) | yes | only match is indented `model: sonnet` at line 19 of browser-agent.yaml; no `^model:` in any .md | `grep -rn 'model:'`; `grep -rl '^model:'` | PASS |
| 35 | Files per category directory (19 dirs) | as table | identical for all 19 | `for d in */; do find $d -type f \| wc -l; done` | PASS |

## Notes (not failures)

- The manifest records that the brief expected 15 immediate entries and 30 requested names; both were reproduced as 16 and 27. The manifest flags these discrepancies honestly; the discrepancy is in the brief, not the manifest.
- `plugins/README.md` says 32 plugins; the tree holds 48 directories and the marketplace holds 49 entries (46 local + 3 external). Stale upstream documentation, correctly recorded.
- Rows not spot-checked: per-plugin agents/commands/skills/scripts columns for the 44 plugins not listed in row 10, and the frontmatter `tools`/`type` columns of the agent catalog beyond rows 28-34.

**Verdict: PASS-WITH-NOTES**
