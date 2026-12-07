# V2d Validation: T2.13, T2.14, T2.15, T2.16 against the pinned source

- **Validator:** V2d (independent; did not write the reports)
- **Source:** `SRC=/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`, `git rev-parse HEAD` = `097b09ae850a71b8fda938f49469e35b9c1f8d91` (confirmed; read-only)
- **Method:** `git -C $SRC ls-tree -r [-l] --name-only HEAD v3/implementation/<scope>`; `git -C $SRC show HEAD:<path> | nl -ba | sed -n 'A,Bp'` for each cited range; all bash code blocks in the security files were extracted mechanically to check the command inventory for completeness. Out-of-scope existence checks used `git cat-file -e HEAD:<path>`, and manifests were read with `git show HEAD:<pkg>/package.json`.
- **Status labels:** CONFIRMED = the quote and the label match the cited lines. MISCITED = the substance is right but the line, file or quote is off. WRONG = the claim does not hold in the source. MISLABELLED = the content is right but the classification or naming is wrong.
- Reports were not edited. No git add or commit.

---

## T2.13: `v3/implementation/research/`

### Ledger
`ls-tree` returns 4 files: `better-sqlite3-usage-inventory.md` (611), `sqljs-implementation-guide.md` (1270), `windows-sqlite-sqljs-migration.md` (837), `windows-support-summary.md` (274). The report's ledger has the same 4 rows with the same line counts. **MATCH.**

### Command and placement claims (all checked)
| finding | citation | status |
|---|---|---|
| F3 `npm install sql.js@^1.13.0 --save` | guide:L78-81 (cmd L80) | CONFIRMED |
| F3 variant `npm install sql.js --save` | summary:L196 | CONFIRMED |
| F3 pin "1.13.0" | migration:L590 | CONFIRMED |
| F4 `...Install with: npm install better-sqlite3` | inventory:L111 | CONFIRMED |
| F4 `Install better-sqlite3 for persistence: npm install better-sqlite3` | inventory:L334 | CONFIRMED |
| F5 postinstall `QUERIES_FILE=` / `if grep -q` / two `sed -i` | inventory:L402-409 | CONFIRMED. Note: the report says the `if` header is "reconstructed", but L405 quotes it verbatim. That is a harmless self-contradiction. |
| F6 `npm install claude-flow@alpha` | summary:L143; migration:L492,L500 | CONFIRMED |
| F6 warning text "Use pnpm on Windows" | migration:L86, L493 | MISCITED. That exact string is at summary:L144. migration:L86 says "Recommends pnpm on Windows" and L493 says "On Windows, use pnpm to avoid native dependency issues". |
| F7 `scripts/install-arm64.js` `:memory:` probe, "Test and rebuild" | inventory:L466-484 | CONFIRMED |
| F8 dependencies / optionalDependencies block | guide:L65-76; migration:L466-474 | CONFIRMED |
| F8 better-sqlite3 "already done" | migration:L254 | CONFIRMED |
| F8 `agentic-flow@^1.9.4` optional | inventory:L433-434 | CONFIRMED |
| F9 `files` entries pointing into `node_modules/` | guide:L965-971 | CONFIRMED |
| F24 `.swcrc` at `/.swcrc` | guide:L930 | CONFIRMED |
| F25 `claude-flow.config.js` provider config | migration:L305-318 | CONFIRMED |

### Other findings (sample of 15)
| finding | citation | status |
|---|---|---|
| F1 "Approval: Pending project maintainer review" | summary:L268 | CONFIRMED |
| F1 "unchecked boxes" | guide:L1257-1264 | MISCITED. guide L1257-1264 is a numbered "Next Steps" list, not checkboxes. The migration:L545-564 checkboxes are confirmed. |
| F10 node-gyp, NODE_MODULE_VERSION, npx cache | migration:L79-83 | CONFIRMED |
| F11 platform matrix (Win10/11 sql.js primary, macOS Intel, Alpine fallback) | migration:L523-529 | MISCITED. The matrix is in inventory:L523-529 (also guide:L1184-1186). migration:L523-529 is pkg/webpack config. |
| F12 `isNpmCacheError` matches any `better-sqlite3` string | "(L33)" | MISCITED. L33 is the upstream source line quoted in a comment. In the inventory the line is L383. Substance confirmed. |
| F13 DatabaseManager falls back to sql.js only on a NativeModuleError/version error | guide:L834-850 | CONFIRMED (verified logic) |
| F14 `SqlJsProvider` never `initialize()`d; constructor does no I/O | guide:L841, L862-876 | CONFIRMED |
| F15 `sqlJsAvailable=false`; `!== null` short-circuit | guide:L602, L626-628 | CONFIRMED |
| F16 wrapper uses `process.cwd()` only | guide:L683-688 | CONFIRMED |
| F17 `__dirname` / `require('fs')` in an ESM-style TypeScript file | guide:L95-101, L146-148, L153, L1231 | CONFIRMED. The "guide L656" cite is MISCITED; `__dirname` at 656 is in migration:L656, which the report also cites. |
| F18 pragma no-op, `{changes:1}`, WAL pragmas in callers | guide:L738, L763-766; inventory:L71-75 | CONFIRMED |
| F19 header says 17 files; 18 numbered entries in §§1-5,7 | inventory:L10-13 + headings | CONFIRMED (4+2+8+1+2+1=18) |
| F20 `fs.writeFile` / `writeFileSync` with no atomic rename | guide:L279, L723 | CONFIRMED |
| F21 save interval 30000 vs 5000 | guide:L131, L715; migration:L437; summary:L113 | CONFIRMED |
| F22 benchmark checklist unchecked | migration:L601-605; guide:L1189-1193 | MISCITED for migration. migration L601-605 is the "Advantages" list. The guide cite is confirmed. |
| F23 bulk-insert ratios 3x / 3-5x / 5x | summary:L107; migration:L117, L409 | CONFIRMED |
| F24 file lists differ | guide:L41-55; migration:L266-278 | CONFIRMED |
| F27 feature matrix | migration:L365-368, L381-385 | CONFIRMED |
| F28 date 2026-01-03 | summary:L3; guide:L3; inventory:L3 | CONFIRMED |
| §4 item 7: "the quoted variable name differs between uses" | inventory:L402-409 | WRONG. `$QUERIES_FILE` is used the same way in all 3 places. |

### Verdict: **PASS-WITH-NOTES**
The ledger matches and every command quote is confirmed. There are 5 line or file miscitations (F1, F6, F11, F12, F22) and 1 wrong open-question claim (§4.7). None of them changes the findings.

---

## T2.14: `v3/implementation/security/`

### Ledger
`ls-tree` returns 3 files: `SECURITY_AUDIT_REPORT.md` (717, 19200 B), `SECURITY_FIXES_CHECKLIST.md` (695, 17958 B), `SECURITY_SUMMARY.md` (149, 3659 B). The report has the same 3 rows with the same lines and bytes. **MATCH.**

### Command claims (all checked against every `bash` block in the 3 files)
| finding | citation | status |
|---|---|---|
| SUMMARY: `npm update @anthropic-ai/claude-code@^2.0.31`, `npm update @modelcontextprotocol/sdk@^1.24.0`, `npm audit fix --force`, `npm install bcrypt @types/bcrypt`, `npm test` | SUMMARY:75,76,77,80,83 | CONFIRMED |
| SUMMARY fix note `npm update && npm audit fix` | SUMMARY:27 | CONFIRMED |
| CHECKLIST items 1-8 (`npm update ...` x3, `npm audit fix --force`, `npm audit`, `npm audit \| grep -E ...`, `npm install bcrypt`, `npm install --save-dev @types/bcrypt`) | CHECKLIST:13,14,15,18,21,26,38,39 | CONFIRMED |
| CHECKLIST 9 `npm run test -- auth-service.test` | :76 | CONFIRMED |
| CHECKLIST 10 hook reject/accept commands | :234-235, :238 | CONFIRMED |
| CHECKLIST 11 `task workflow` reject/accept | :342-344, :347-348 | CONFIRMED |
| CHECKLIST 12 `npm install zod` | :359 | CONFIRMED |
| CHECKLIST 13 `config set` reject/accept | :439-441, :444-445 | CONFIRMED |
| CHECKLIST 14 `npm test`, `test:security`, `audit`, `lint`, `typecheck` | :668-680 | CONFIRMED |
| AUDIT dependency commands | :36-38, :482-484 | CONFIRMED |
| AUDIT tool suite (`npm audit`, `npm audit fix`, `npm run lint`, `eslint --plugin security src/`, `git-secrets --scan`, `truffleHog ...`, `trivy image claude-flow:latest`, `npm run test:security`) | :640-655 | CONFIRMED |
| Completeness of F1 ("verbatim, in order of appearance") | AUDIT:170, 249-250, 339-342 | NOTE. Four attack-vector commands in AUDIT `bash` blocks are omitted, for example `claude-flow hook pre-task --description "test; whoami; echo"`. They are examples, not instructions, so this is only a completeness note. |

### Placement claims (all checked)
| finding | citation | status |
|---|---|---|
| F17 new files `src/utils/path-validator.ts`, `src/audit/audit-logger.ts`, `src/secrets/secret-manager.ts` | CHECKLIST:245/249, 503/506, 581/584 | CONFIRMED |
| F17 `init.ts` in the modified set | CHECKLIST:83 | CONFIRMED |
| F9 audit log default `./logs/audit.jsonl`, no mkdir | CHECKLIST:531, 547 | CONFIRMED |
| Scope note: cited `src/...` paths absent at the SHA | `git ls-tree` on 5 paths | CONFIRMED (all 0) |
| F16 `v3/@claude-flow/security/package.json` exists | ls-tree | CONFIRMED |
| F16 SUMMARY links to `/docs/...` | SUMMARY:131-134 | CONFIRMED |

### Other findings (sample of 13)
| finding | citation | status |
|---|---|---|
| F2 `bcryptRounds` field / default 12 / AUDIT minimum 12 | CHECKLIST:68, :53; AUDIT:490 | CONFIRMED |
| F2 PROTECTED_KEYS + `startsWith` | CHECKLIST:380-386, :396 | CONFIRMED |
| F3 default credentials `admin123` / `service123` | AUDIT:127-128; SUMMARY:33-35; CHECKLIST:92 | CONFIRMED |
| F3 env-var alternative "conflicts" with console print (Q2) | AUDIT:137-139 | CONFIRMED with note. AUDIT:137 also recommends "display once during installation", so AUDIT lists both options, not just the env-var one. |
| F4 `requirePasswordChange` is advisory only | CHECKLIST:157-163 | CONFIRMED |
| F5 charset 70, 256 mod 70 = 46, bias of about 33% | CHECKLIST:139, :144 | CONFIRMED (arithmetic checked) |
| F6 hook regex patterns | CHECKLIST:205-211 | CONFIRMED |
| F7 `spawn('npx', ['ruv-swarm','hook',...])` vs `claude-flow hook` | CHECKLIST:189, :234 | CONFIRMED |
| F8 `startsWith` with no separator; `~` not expanded; `defaultPathValidator` seeds | CHECKLIST:281, :287, :312-316 | CONFIRMED |
| F10 `scryptSync(...,'salt',32)`; `storeSecret` discards the ciphertext | CHECKLIST:593, :634-637 | CONFIRMED |
| F12 `createSecureToken` vs `generateToken` in the test | CHECKLIST:474, :488 | CONFIRMED |
| F13 theme enum `light/dark/auto` vs `light/dark` | CHECKLIST:370; AUDIT:349 | CONFIRMED |
| F15 §1.1 "(CRITICAL)" with Severity HIGH; §2.3 MEDIUM with Priority HIGH | AUDIT:20, 23, 229, 273 | CONFIRMED |
| F20 parameterised SQL in `src/memory/backends/sqlite.ts` | AUDIT:464-467 | MISCITED. L464-467 does not name the path; it is named at AUDIT:193 (§2.2). |

### Verdict: **PASS-WITH-NOTES**
The ledger matches and every listed command and placement is confirmed. There is 1 miscitation (F20), a completeness gap in F1's command list (attack-vector examples), and Q2 slightly overstates the conflict.

---

## T2.15: `v3/implementation/swarm-plans/`

### Ledger
`ls-tree` returns 7 files: `AGENT-SPECIFICATIONS.md` (996), `BENCHMARK-OPTIMIZATION.md` (802), `DEPLOYMENT-PLAN.md` (630), `GITHUB-ISSUE-TRACKING.md` (732), `SWARM-OVERVIEW.md` (302), `TDD-LONDON-SCHOOL-PLAN.md` (694), `hooks/STATUSLINE-DAEMON.md` (271). The report has the same 7 rows with the same counts. **MATCH.**

### Settings, hook events, helper paths, statusline (all checked)
| finding | citation | status |
|---|---|---|
| F1 target file `.claude/settings.json` | STATUSLINE:L172 | CONFIRMED |
| F1 SessionStart, `type: command`, `timeout: 3000`, `.claude/helpers/daemon-manager.sh start 3 30` | L177-186 | CONFIRMED |
| F1 SessionEnd, `timeout: 2000`, `.claude/helpers/daemon-manager.sh stop` | L188-198 | CONFIRMED |
| F1 `statusLine` `{type: command, command: /workspaces/claude-flow/.claude/statusline.sh}` | L200-203 | CONFIRMED |
| F1 runtime files `.claude-flow/metrics.db`, `metrics/*.json`, `pids/*.pid`, `logs/*.log` | L216-219 | CONFIRMED |
| F1 "30s default" sync; sql.js with no native compile | L167; L50, L164 | CONFIRMED |
| F2 daemon-manager start/stop/restart/status | L34-46 | CONFIRMED |
| F2 metrics-db sync/export/status/daemon | L107-120 | CONFIRMED |
| F2 swarm-monitor check/monitor/status | L126-135 | CONFIRMED |
| F3 log `cat`s, restart, force sync, `rm .claude-flow/metrics.db` | L250-251, 254, 260, 263, 268-270 | CONFIRMED |
| F4 helper file table, including deprecated `sync-v3-metrics.sh` | L211-215 | CONFIRMED |
| F5 absolute vs relative statusline path | L202 vs L215, L183, L194 | CONFIRMED |
| F6 timeouts 3000/2000; diagram intervals 3s/30s | L182, L193, L15-16 | CONFIRMED (see contradiction R2 on units) |
| F7 sample `2.49x-7.47x`, `CVE 3/3` | L143-149 (L145, L146) | CONFIRMED |
| F7 cross-file repeats | DEPLOYMENT:L86, L591; BENCHMARK:L19; AGENT:L588, L862; OVERVIEW:L264 | CONFIRMED |
| F20 process-count columns | L77-78, L235-236 | CONFIRMED |

### Other command claims (all checked)
| finding | citation | status |
|---|---|---|
| F8 the 15 `npx claude-flow agent spawn ...` commands with flags | AGENT:L62-65 … L940-942 (each range) | CONFIRMED (all 15 match verbatim) |
| F8 "Definitions are YAML blocks…schema at L5-L18" | AGENT:L5-18 | MISLABELLED (minor). The schema at L5-18 is a TypeScript `interface AgentSpec`, not YAML. The agent blocks are YAML-like. |
| F8 `tools:` names `mcp__claude-flow__swarm_init/agent_spawn`; `swarm_*` | AGENT:L44-45, L454 | CONFIRMED |
| F9 bootstrap script commands | AGENT:L949-995 | CONFIRMED |
| F9 phase numbering ("Phase 2: security+core … Phase 5: quality") | AGENT:L953, 973, 980, 987 | MISLABELLED. The doc labels these Phase 1 (init, queen, security, core), Phase 2 (specialists), Phase 3 (integration) and Phase 4 (quality). The commands and their order are correct. |
| F10 dependency citations (`claude-code@^2.0.31`, `agentic-flow/*` imports, `jest-mock-extended`, `p-limit`, `commander`, `@octokit/rest`, `gh`, engines `>=20.0.0`, Node 20/22) | AGENT:L155, L403, L611, L764, L48, L903; BENCH:L413, L604-606, L615, L678; TDD:L673; DEPLOY:L67-69, L148-149, L368; GH:L436, L512 | CONFIRMED |
| F11 `npm install -g @anthropic/claude-flow@...` (x3), health-check commands, `claude-flow migrate --from v2` | DEPLOY:L254, L558, L562, L567, L571, L610-611 | CONFIRMED |
| F12 release/staging/rollback commands, `NODE_AUTH_TOKEN`, default `2.7.47` | DEPLOY:L124-127, L137-142, L158-160, L169, L188-189, L215-225, L286-292, L307-322, L463, L474, L479 | CONFIRMED |
| F13 `claude-flow-migrate`, flags, `.ts` shebang, `migrateConfig` stub | DEPLOY:L366-376, L435-444 | CONFIRMED |
| F14 hard-coded `owner:'anthropic', repo:'claude-flow'`; `GITHUB_TOKEN`; hourly cron; `swarm status --json`; `swarm summary --daily` | GH:L438, L449-450, L465-466, L527-546, L590, L603, L630 | CONFIRMED |
| F15 daily `if` never matches hourly cron; undefined `env.TRACKING_ISSUE`; `JSON.parse('${{…}}')`; `agent-N` assignees | GH:L625 vs L590, L642, L610, L492, L501 | CONFIRMED |
| F16 benchmark workflow commands; `spawn('npx',['claude-flow','--version'])` | BENCH:L714, L717, L721-724, L177 | CONFIRMED |
| F17 ownership overlaps (`hooks/`, `__tests__/security`, `core/auth-service.ts`, "Shared with" lines) | OVERVIEW:L65-67, L72-77, L83, L90, L110, L119-120, L126, L128; AGENT:L137, L633 | CONFIRMED |
| F18 `__tests__/` tree; `create-mock.ts` with `mockDeep` | TDD:L538-629, L671-677 | CONFIRMED |
| F19 coverage 90/80/70; security 95 | AGENT:L780-783; TDD:L635-641; OVERVIEW:L262 | CONFIRMED |
| C7 topology names | OVERVIEW:L9; AGENT:L955; BENCH:L524-526 | CONFIRMED |

### Verdict: **PASS-WITH-NOTES**
The ledger matches. Every settings, hook-event, helper-path, statusline and command claim is confirmed. There are 2 minor mislabels (F8 schema format and F9 phase numbers).

---

## T2.16: `v3/implementation/v3-migration/`

### Ledger
`ls-tree` returns 9 files: BACKWARD-COMPATIBILITY (436), CAPABILITY-GAP-ANALYSIS (308), CLI-MIGRATION (487), HIVE-MIND-MIGRATION (365), HOOKS-MIGRATION (467), MCP-TOOLS-MIGRATION (626), MEMORY-NEURAL-MIGRATION (471), MIGRATION (1401), README (111). The report has the same 9 rows, and the 4672-line total is correct. **MATCH.**

### Command claims (all checked)
| finding | citation | status |
|---|---|---|
| Step 1 block (uninstall, `rm`, 6 `@claude-flow/*@latest`, 3 pinned peers, vitest dev dependencies) | MIGRATION:243-265 | CONFIRMED (verbatim) |
| Step 2 `npx agentic-flow@3.0.0-alpha.1 init --v3` + 3 `export`s | MIGRATION:272, 279-281 | CONFIRMED |
| `export CLAUDE_FLOW_CONFIG="$HOME/.claude-flow/config.json"` | MIGRATION:303 | CONFIRMED |
| Step 3 memory export/init/import/stats/optimize | MIGRATION:312-325 | CONFIRMED |
| F4 backup block; repeated deletes | MIGRATION:45-51, 1167-1168, 1273-1274 | CONFIRMED |
| F11 Windows `setx` / `$env:APPDATA\claude-flow\config.json`; bashrc/zshrc persistence | MIGRATION:287-292, 305 | CONFIRMED |
| F15 `export CLAUDE_FLOW_SECURITY_STRICT=false` | MIGRATION:1219 | CONFIRMED |
| F16 V2 `agent spawn -t coder --name my-coder` | CLI-MIGRATION:22 | MISCITED (quote). L22 reads `--type coder --name my-coder`. The `--name`→`--id` substance at L28 is confirmed. |
| F16 `agent spawn --type queen-coordinator` | HIVE:256 | CONFIRMED |
| F17 hooks CLI list | HOOKS:396-403; CLI:65-70 | CONFIRMED |
| F19 `npx claude-flow mcp start --port 3000 --transport stdio`; `createMCPServer({transport:'stdio',…})` | CLI:81; BACKWARD:357-364 | CONFIRMED |
| F25 `migrate status / run --target all --backup / verify / rollback --backup-id` | README:98-104; CLI:101-104 | CONFIRMED |
| F27 quick and full rollback commands; keep backup 30 days | MIGRATION:1097-1104, 1119-1134, 1389 | CONFIRMED |
| F28 `npx agentic-flow --version` 3.0.0-alpha.1; `diagnose`; `@claude-flow/security audit` | MIGRATION:1316, 1349-1350 | CONFIRMED |

### Placement and manifest claims (all checked)
| finding | citation | status |
|---|---|---|
| F7 manifests: cli 3.85.0 with bins `cli`, `claude-flow`, `claude-flow-mcp`; memory 3.4.3, security 3.0.8, swarm 3.0.7, shared 3.0.11, none with a `bin` | `v3/@claude-flow/*/package.json` | CONFIRMED |
| F29 `v3/package.json` = `@claude-flow/v3-monorepo` 3.0.0-alpha.1, private | v3/package.json | CONFIRMED |
| F6 25 package dirs under `v3/@claude-flow/` (names listed) | ls-tree | CONFIRMED |
| F10 present: init/start/status/task/session/hive-mind/workflow/migrate/hooks; absent: sparc/monitor/github/claude/repl/completion | cli/src/commands | CONFIRMED |
| F11 `~/.claude-flow/config.json` | MIGRATION:60, 275, 303 | CONFIRMED |
| F12 `.claude-flow/config.yaml` project level; `./.claude-flow/memory.db`; `mkdir -p ./data/agentdb` | BACKWARD:186-206, 242, 198; MIGRATION:1185 | CONFIRMED with note. The YAML header comment at BACKWARD:188 says `v3/.claude-flow/config.yaml`, while `saveYaml` at L242 uses the cwd-relative path. |
| F13 `v3/config/schema.json` absent | MIGRATION:276 | CONFIRMED |
| F17 `@claude-flow/shared/src/hooks/registry.ts` exists | HOOKS:343 | CONFIRMED |
| F18 both `v3/mcp/tools/hooks-tools.ts` and `cli/src/mcp-tools/hooks-tools.ts` exist | HOOKS:41; MCP:67; CAP:103 | CONFIRMED |
| F23 compat files and schema.json absent | BACKWARD:45, 62, 151 | CONFIRMED |
| F24 neural/workflow/terminal tool files absent; "Need to create/add" | MCP:366, 410, 568 | CONFIRMED |
| F30 `../README.md` resolves to `v3/implementation/README.md`; `../docs/adrs`, `../docs/guides` absent; `/workspaces/claude-flow/...`; `security@example.com` | README:109-111; MIGRATION:1336-1342 | CONFIRMED |
| Q7 `.claude/settings.json`, `v3/@claude-flow/cli/.claude/settings.json`, `v3/@claude-flow/mcp/.claude/settings.json` exist | cat-file | CONFIRMED |
| Q8 `v3/docs/adr/` exists (not `adrs`) | ls-tree | CONFIRMED |

### Other findings (sample of 11)
| finding | citation | status |
|---|---|---|
| F1 Node 20+ | MIGRATION:31, 71-72; BACKWARD:37-38; README:54 | CONFIRMED |
| F2 npm 10.x; ~500MB | MIGRATION:75, 77 | CONFIRMED |
| F9 `init` proposal flags and stubs | CLI:111-137 | CONFIRMED |
| F14 `agentdb` env var vs `hybrid` config | MIGRATION:281, 203; BACKWARD:196 | CONFIRMED |
| F15 `blockedPatterns` with and without `/tmp/`; `allowedCommands` | MIGRATION:553, 725, 730 | CONFIRMED |
| F20 `init` skills subcommand; `plugins` subcommands | CAP:177, 198 | CONFIRMED |
| F21 counts 7/22/13 vs 28/119/20+60 | README:14-16; CLI:3, 13; MCP:3, 28; CAP:12-14, 84, 101, 131, 173 | CONFIRMED |
| F21 task and system tools "0 V3" | MCP:81, :193 | MISCITED. The 0 counts are in the table at MCP:14 and :16. L81 and L193 say "8 missing" and "7 missing". The substance holds. |
| F22 Queen "Missing" vs "Full implementation"/100% | HIVE:54, 59; CAP:17, 49, 301 | CONFIRMED |
| F22 pre-task/post-task/session gaps vs implemented | HOOKS:64-67, 406-413; CAP:92-95 | CONFIRMED |
| F31 co-author trailer in the ported hook | HOOKS:230 | CONFIRMED |
| F32 `k: 10` syntax; `min`/`max` in schemas | MEMORY:187; MCP:162, 587 | CONFIRMED |

### Verdict: **PASS-WITH-NOTES**
The ledger matches. All commands, manifests and placement-existence claims are confirmed. There are 2 minor miscitations (the F16 quote and the F21 line).

---

## Material contradictions needing resolution (across reports)

- **R1. Install package and bin identity.**
  - T2.15 uses `@anthropic/claude-flow` (DEPLOY:L60).
  - T2.16 uses `agentic-flow@3.0.0-alpha.1` and `npx @claude-flow/memory` / `@claude-flow/security`, and those packages have no bin.
  - The manifest at this SHA is `@claude-flow/cli` 3.85.0, with bins `cli`, `claude-flow` and `claude-flow-mcp`. It has no `ruflo` bin.
  - Project CLAUDE.md uses `npx ruflo@latest`.
  - No in-scope install command can be adopted until one authoritative package and bin is chosen.
- **R2. Hook `timeout` unit.** STATUSLINE (T2.15 F1/F6) uses `3000`/`2000`, and the repo's own `.claude/settings.json` uses values from 5000 to 15000. Claude Code's hook `timeout` field is documented in seconds; this validator states that from product knowledge and did not check it in this source. If it is seconds, these values mean 50 or more minutes, not 3 s. This must be resolved before any settings are written.
- **R3. Statusline wiring.** The plan doc has an absolute `/workspaces/claude-flow/.claude/statusline.sh` (T2.15 F5). The repo root's actual `.claude/settings.json` uses `node "${CLAUDE_PROJECT_DIR:-.}/.claude/helpers/statusline.cjs"`; this was found outside scope during the check. The plan doc is stale against the shipped config.
- **R4. Helper provenance.** T2.15 F4 says the helpers are "never created in scope". That holds for the scope, but `.claude/helpers/daemon-manager.sh`, `metrics-db.mjs`, `swarm-monitor.sh`, `sync-v3-metrics.sh` and `.claude/statusline.sh` do exist at the repo root at this SHA (out-of-scope check). An installer should source them from there or from `init`, not treat them as missing.
- **R5. Config file location.** There are four candidates:
  - `claude-flow.config.js` (T2.13 F25)
  - `claude-flow.config.json` via `CLAUDE_FLOW_CONFIG` (CLAUDE.md)
  - `~/.claude-flow/config.json` (T2.16 F11)
  - `.claude-flow/config.yaml`, project level, though the header comment says `v3/.claude-flow` (T2.16 F12/F13)

  Precedence is undocumented.
- **R6. Storage backend.** T2.13 has better-sqlite3 → sql.js → JSON with 2 inconsistent fallback designs. T2.15 has sql.js for the metrics DB. T2.16 has `agentdb` (env) vs `hybrid` (config). It is not clear which backend a Claude Code install gets on each platform.
- **R7. Version and requirements.**
  - The docs pin 3.0.0-alpha.1; the manifests are 3.85.0, 3.4.3 and so on.
  - npm 10.x (T2.16) vs npm 9+ (CLAUDE.md).
  - Node is >=20 everywhere (consistent).
- **R8. Unverified performance claims.** Flash Attention 2.49x-7.47x and 150x-12,500x appear as targets or results in T2.15 and T2.16 scope docs, and CLAUDE.md marks both as not measured or not reproduced. None may be carried into install docs.
- **R9. Max agents and topology.** The values are 15 (plans), 8 vs 15 (CLAUDE.md), and hierarchical / hierarchical-mesh / mesh (T2.15 C7).
- **R10. Attribution.** The ported git-commit hook appends a Claude co-author trailer (T2.16 F31), which conflicts with this session's configured attribution. It must not be ported as-is.

## Summary
| report | ledger | verdict | FAIL items |
|---|---|---|---|
| T2.13 | match (4/4) | PASS-WITH-NOTES | none (1 WRONG open-question claim, 5 miscitations) |
| T2.14 | match (3/3) | PASS-WITH-NOTES | none (1 miscitation, incomplete command list) |
| T2.15 | match (7/7) | PASS-WITH-NOTES | none (2 minor mislabels) |
| T2.16 | match (9/9) | PASS-WITH-NOTES | none (2 minor miscitations) |
