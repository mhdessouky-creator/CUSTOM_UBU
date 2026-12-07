# V2b Validation: extraction reports T2.05, T2.06, T2.07, T2.08

## Header

- Validator: V2b (independent; did not write any of the reports under review)
- Source: `/tmp/claude-0/s/793831093468/scratchpad/ruflo-run/src`, `git rev-parse HEAD` = `097b09ae850a71b8fda938f49469e35b9c1f8d91` (matches the pin). `git status --porcelain` is empty, so the working tree is clean.
- Method: every in-scope blob was read with `git show HEAD:<path>` into scratch copies and line-numbered with `cat -n`. Each cited line range was opened and the quote and the label were compared against it. Ledgers were checked with `git ls-tree -r --name-only HEAD v3/implementation/<scope>` and `wc -l`.
- Labels checked against each report's own legend: OBSERVED, DOCUMENTED-INSTRUCTION, DESIGN-PROPOSAL.
- Result codes: CONFIRMED; MISCITED (correct lines given); WRONG; MISLABELLED.
- Nothing was executed from the source. The reports were not edited. No git add or commit was run.

## Summary

| Report | Ledger | Command/placement claims checked | Other findings checked | Issues | Verdict |
|---|---|---|---|---|---|
| T2.05 hooks | 4/4 exact, line counts match | all (R1-R10, F5-F8, F10) | 14 | 2 MISCITED, 1 wording error | PASS-WITH-NOTES |
| T2.06 init | 5/5 exact, line counts match | all (F1-F7, F12-F27, F30-F33) | 12 | 1 WRONG (placement), 1 MISCITED, 1 missed contradiction | PASS-WITH-NOTES (F24 must be corrected before use) |
| T2.07 integration | 2/2 exact, line counts match | all (F-03 to F-06, F-13, F-15 to F-18) | 13 | 2 MISCITED, 5 MISLABELLED | PASS-WITH-NOTES |
| T2.08 migration | 2/2 exact, line counts match | all (F2-F7, F11-F12) | 12 | none material; process note | PASS |

No report FAILS. One item needs worker resolution: T2.06 F24 and Q14 state that no user-scope write is documented, but the source documents user-scope config storage (details below).

---

## T2.05 `v3/implementation/hooks/`

### Ledger reconciliation

`git ls-tree` gives 4 files: CLI-REFERENCE.md (1117 lines), MCP-TOOLS.md (592), README.md (589), STATUSLINE-DAEMONS.md (525). The report has the same 4 rows with the same line counts. No file is missing and no file is extra. **MATCH.**

### Command and placement claims

| ID | Citation | Result | Note |
|---|---|---|---|
| R1 | CLI-REFERENCE.md:L28, L31 | CONFIRMED | `npm install -g @claude-flow/cli`; `npx claude-flow hooks --help`. DOCUMENTED-INSTRUCTION is correct. |
| R2 | README.md:L104-122; CLI-REFERENCE.md:L43-471; README.md:L201-344 | CONFIRMED | `npx @claude-flow/hooks swarm-*` is at L201 and L344. |
| R3 | STATUSLINE-DAEMONS.md:L250, L254-292 | CONFIRMED | Events SessionStart, SessionEnd, and PreToolUse; timeouts 5000, 3000, and 100; commands and statusLine are verbatim (L260-261, L271-272, L282-283, L289-292). |
| R3 prereq | STATUSLINE-DAEMONS.md:L222-227 (jq), L467 (sqlite3) | CONFIRMED | |
| R4 | L48, L57, L54, L51, L455-457, L61-66, L68-75 | CONFIRMED | The PID tree is at L62-65 and the log tree at L70-74. The ranges include the fences, which is acceptable. |
| R5 | L83-92, L145-151, L179-185, L477-483, L95-137, L521-524 | CONFIRMED | |
| R5 | `.claude-flow/metrics.db` (L307) | MISCITED | The path is at L309 (`"database": ".claude-flow/metrics.db"`). It also appears at L27 and L509. |
| R6 | L212, L498-500, L210-237, L25-29, L241-246 | CONFIRMED | |
| R7 | STATUSLINE-DAEMONS.md:L296, L298-323; CLI-REFERENCE.md:L1090 | CONFIRMED | |
| R8 | CLI-REFERENCE.md:L246-260, L266-278, L285-296, L469-471, L515-530 | CONFIRMED | |
| R8 | "README.md:L508-511 names `.claude-flow/hooks.db`" | MISCITED | README.md:L508-511 lists the implementation docs, and README.md never mentions `hooks.db`. The correct citations are STATUSLINE-DAEMONS.md:L510 (`hooks.db # ReasoningBank storage`), and also L28, L314, and L339. |
| R9 | README.md:L576-579, L582, L496-502 | CONFIRMED | The test files are under `@claude-flow/hooks/src/__tests__/` (L474, L496-498). |
| R10 | README.md:L82-96 | CONFIRMED | |
| F5 | STATUSLINE-DAEMONS.md:L498-524 | CONFIRMED | |
| F6 | L261, L272, L291, L283 | CONFIRMED (quote) / wording error | The cited paths are correct. The sentence "Both forms resolve against the session working directory" is wrong for the absolute `/workspaces/...` paths, which do not depend on cwd. Only the relative L283 form does. The conclusion that the two styles behave differently still holds. |
| F7 | CLI-REFERENCE.md:L955-966 | CONFIRMED | Port 3847 is at L963 and `.claude-flow/daemon.pid` at L964. |
| F8 | STATUSLINE-DAEMONS.md:L254-287, L356-359, L19-23 | CONFIRMED | |
| F10 | L260, L271, L282; CLI-REFERENCE.md:L1094 | CONFIRMED | Correctly labelled as inference. |

### Other findings (sample of 14)

| ID | Citation | Result |
|---|---|---|
| F1 | ls-tree; README.md:L506-510 | CONFIRMED |
| F2 | STATUSLINE-DAEMONS.md:L14-17, L43-58, L498-506 | CONFIRMED |
| F3 | CLI-REFERENCE.md:L1086-1097, L365-379 | CONFIRMED. L365-379 also defines `CLAUDE_FLOW_HOOKS_NAMESPACE` and `CLAUDE_FLOW_HOOKS_LOG_LEVEL`, which F3 omits. This is a minor omission. |
| F9 | README.md:L129-140 | CONFIRMED |
| F11 | L215-219, L226, L235, L204 | CONFIRMED (`require` of `.mjs` at L217; `%d%%` at L235; "89%" at L204) |
| F12 | L9-35, L326-405 | CONFIRMED; DESIGN-PROPOSAL is the correct label |
| F13 | README.md:L465; CLI-REFERENCE.md:L479, L507, L1106, L1108 | CONFIRMED. STATUSLINE-DAEMONS.md:L201 also carries "2.49x-7.47x" and is not cited. |
| C1 | L250 vs L501 | CONFIRMED |
| C3 | L62-66 vs CLI-REFERENCE.md:L964 | CONFIRMED |
| C4 | L54 vs L490 | CONFIRMED. L457 (`start` with no args) and L493 (`--no-hooks-daemon`) are further argument forms. |
| C6 | README.md:L576-579 vs L496-502 | CONFIRMED |
| C9 | README.md:L27 vs L499 | CONFIRMED |
| MCP-TOOLS ledger note | `"npm test"` at L223, L493 | CONFIRMED |
| C8 | MCP-TOOLS.md:L9 `### hooks/pre-edit`; CLI-REFERENCE.md:L1090, L1092 | CONFIRMED |

### Verdict T2.05: PASS-WITH-NOTES

The two miscitations (R5, R8) and the F6 wording error are not material. Every command and placement fact is present in the source with the stated label.

---

## T2.06 `v3/implementation/init/`

### Ledger reconciliation

`git ls-tree` gives 5 files: API.md (374 lines), COMPONENTS.md (239), CONFIGURATION.md (301), HOOKS.md (232), README.md (121). The report has 5 rows with the same counts. **MATCH.**

### Command and placement claims

| ID | Citation | Result | Note |
|---|---|---|---|
| F1 / F6 CLI | README.md:L19, L22, L25, L28, L31 | CONFIRMED | Verbatim. |
| F2 | README.md:L34-47; API.md:L7-28, L40-45 | CONFIRMED | |
| F3 | CONFIGURATION.md:L199, L11; README.md:L41, L89; COMPONENTS.md:L8 | CONFIRMED | |
| F4 | CONFIGURATION.md:L12; API.md:L267, L81, L122 | CONFIRMED | |
| F5 | README.md:L18-31, L39-43; API.md:L171 | CONFIRMED | |
| F6 MCP add | API.md:L171 | CONFIRMED | `claude mcp add claude-flow -- npx -y ruflo@latest mcp start` (inside a code comment, as a `generateMCPCommands` return example). |
| F6 hook templates | HOOKS.md:L26, L35, L44, L53, L77, L86, L95, L113, L130, L162 | CONFIRMED | All 10 are verbatim. |
| F7 | CONFIGURATION.md:L199-201; API.md:L215 | CONFIRMED | |
| F12 / Sec.4 tree | README.md:L88-104; COMPONENTS.md:L7-27 | CONFIRMED | |
| F13 | README.md:L91; COMPONENTS.md:L10; HOOKS.md:L7-195 | CONFIRMED | |
| F16 | COMPONENTS.md:L82-96; CONFIGURATION.md:L112-121 | CONFIRMED | |
| F17 | COMPONENTS.md:L123-144; API.md:L174-197 | CONFIRMED | |
| F18 | README.md:L96-97; COMPONENTS.md:L15-16, L129; CONFIGURATION.md:L49, L208 | CONFIRMED | |
| F19 | README.md:L98-102; COMPONENTS.md:L17-25; API.md:L101-103 | CONFIRMED | |
| F20 | COMPONENTS.md:L171-186, L177-183; CONFIGURATION.md:L140-146, L151-157 | CONFIRMED | |
| F21 | COMPONENTS.md:L175-176 vs API.md:L171 | CONFIRMED | |
| F22 | COMPONENTS.md:L193-219 vs CONFIGURATION.md:L161-169 | CONFIRMED | The list of extra keys is partial. `version`, `neural.enabled`, `hooks.enabled`, and `hooks.autoExecute` are also not in `RuntimeConfig`. |
| F23 | COMPONENTS.md:L137-138; API.md:L178-180 | CONFIRMED | |
| **F24** | API.md:L119-126; COMPONENTS.md:L229, L234, L238 | **WRONG** + MISCITED | The source says "Config stored in `%APPDATA%`" (COMPONENTS.md:L229), "Config stored in `~/Library/Application Support`" (L234), and "Config stored in `~/.config`" (**L239**, not L238; L238 is "XDG-compliant config paths"). README.md:L116 and L121 repeat this ("Library/Application Support paths", "~/.config directory support"). That is a documented user-scope placement. The report's statements "Nothing in scope documents a write to any of these paths" and "every documented write is project-scope" are therefore wrong. Q14 ("Docs say project only") carries the same error. |
| F25 | HOOKS.md:L11-195 and sub-ranges; CONFIGURATION.md:L57-69, L73-84 | CONFIRMED | |
| F26 | HOOKS.md:L23, L32, L41, L50, L54 | CONFIRMED | |
| F27 | HOOKS.md:L170-195, L178, L186; CONFIGURATION.md:L80 | CONFIRMED | |
| F30 | HOOKS.md:L27-28, L54-55, L131-132, L163-164 | CONFIRMED | |
| F31 | HOOKS.md:L229-232 | CONFIRMED | The quotes are shortened ("Modify hook commands or add new matchers", "Adjust timeouts as needed", "Add custom hooks for project-specific needs"). The meaning is preserved. |
| F32 | CONFIGURATION.md:L13, L200; API.md:L44, L268; README.md:L27-28 | CONFIRMED | |
| F33 | API.md:L362-368 | CONFIRMED | |

### Other findings (sample of 12)

| ID | Citation | Result |
|---|---|---|
| F8 | API.md:L213-244; CONFIGURATION.md:L193-301 | CONFIRMED with a gap. The report says the two docs "agree on MINIMAL ... core agents only". But CONFIGURATION.md:L270 sets `components.agents: false`, while L277 sets `agents: { core: true }`. That internal MINIMAL contradiction was missed. |
| F9 / C5 | API.md:L231; CONFIGURATION.md:L259-286, L73-84 | CONFIRMED. Caveat: the MINIMAL block opens with `// ... base options` (L265), so inheriting the default hooks is an inference. It is not explicit. |
| F10 | CONFIGURATION.md:L278-284; COMPONENTS.md:L177-183 | CONFIRMED |
| F11 | API.md:L236-244; CONFIGURATION.md:L288-301, L95 | CONFIRMED |
| F14 / C2 | README.md:L63, L92; CONFIGURATION.md:L101-107; COMPONENTS.md:L33-76 | CONFIRMED (8+7+5+3+9 = 32; COMPONENTS enumerates 29 rows, with no flowNexus) |
| F15 | README.md:L65; COMPONENTS.md:L102-117 | CONFIRMED |
| F28 | HOOKS.md:L144-150; CONFIGURATION.md:L78 | CONFIRMED |
| F29 | HOOKS.md:L197-207 | CONFIRMED |
| F34 | CONFIGURATION.md:L14, L201; API.md:L253-256 | CONFIRMED |
| F35 | CONFIGURATION.md:L35, L49, L182-188 | CONFIRMED |
| F36 | README.md:L108-121; COMPONENTS.md:L221-239 | CONFIRMED |
| F37 / F38 | HOOKS.md:L35, L86, L113, L50-55, L77 | CONFIRMED (correctly framed as conditional on runner behaviour) |

Label check: the header states that every finding is DOCUMENTED-INSTRUCTION. That is consistent, because the scope is documentation-only and describes generator output. No mislabels were found.

### Verdict T2.06: PASS-WITH-NOTES

Required worker resolution: correct F24, Q14, and the Section 4 note "Documented outside the project tree (detected, not documented as written)" so that they say COMPONENTS.md:L229, L234, and L239 document per-OS user-scope config storage. Also fix the L238 citation to L239. Optional: add the MINIMAL `components.agents: false` vs `agents.core: true` contradiction to F8 or C5.

---

## T2.07 `v3/implementation/integration/`

### Ledger reconciliation

`git ls-tree` gives 2 files: AGENTS-SKILLS-COMMANDS-HOOKS.md (866 lines, 21885 B) and HOOKS-LEARNING-INTEGRATION.md (368 lines, 13343 B). The report has 2 rows with the same counts and byte sizes. **MATCH.**

### Command and placement claims

| ID | Citation | Result | Note |
|---|---|---|---|
| F-03 | AGENTS:L15, L42-115, L120-159 | CONFIRMED (text) / **MISLABELLED** | `.claude/agents/` (L15) is the current-state location. The "v3 target ... 7 category directories" and the frontmatter template (L38-159, "v3 Optimized Structure", "Template Enhancement (v3)") are DESIGN-PROPOSAL. The doc does not instruct a reader to do these things. |
| F-04 | AGENTS:L238, L278-321, L323-358 | CONFIRMED / **MISLABELLED** | Same issue. The nested `<domain>/<skill>/SKILL.md` layout is a v3 target ("v3 Optimized Structure", L273-275), so it is DESIGN-PROPOSAL. |
| F-05 | AGENTS:L392, L420-491, L496-541 | CONFIRMED / **MISLABELLED** | The five-group target is DESIGN-PROPOSAL. `/swarm-init` usage (L530-541) appears inside a proposed template. |
| F-06 | AGENTS:L568-582 | CONFIRMED / **MISLABELLED** | The heading label is DOCUMENTED-INSTRUCTION, but the body itself says "This is DESIGN-PROPOSAL". The v2 locations (L570-573) are a current-state description, and `.claude/config.json` (L580-582) is a proposal. The label is internally inconsistent. |
| F-13 | AGENTS:L582, L592-631; HOOKS:L143-182, L301-320, L313 | CONFIRMED | |
| F-15 | HOOKS:L299-304 | CONFIRMED | Verbatim (L302-303). DOCUMENTED-INSTRUCTION is correct. |
| F-16 | HOOKS:L306-320 | CONFIRMED | Verbatim (L309-320). The `>>` append to `~/.claude/settings.json` at L313 is correct. |
| F-17 | AGENTS:L210, L278-315, L420-491, L582, L760-766, L754-755, L642; HOOKS:L277, L313 | CONFIRMED / **MISLABELLED (partial)** | The citations are correct. Most of the items are v3 proposal artifacts (DESIGN-PROPOSAL). Only the HOOKS:L277 and L313 items are documented instructions. |
| F-18 | AGENTS:L213, L224, L227, L212-222, L757-769, L761 | CONFIRMED | DESIGN-PROPOSAL is the correct label. The self-`mv` at L213 is verbatim. |

### Other findings (sample of 13)

| ID | Citation | Result |
|---|---|---|
| F-01 | whole files | CONFIRMED |
| F-02 | AGENTS:L820-846, L865-866; HOOKS:L367-368 | CONFIRMED. The date is at AGENTS:L866 and the version at L865. All checklist items are `- [ ]`. |
| F-07 | AGENTS:L778-814 | CONFIRMED |
| F-08 / C-1 | AGENTS:L8, L239, L275, L859, L241-270, L280-315 | CONFIRMED (the v2 list has 27 entries; 4+8+5+8+2 = 27) |
| F-09 / C-2 | AGENTS:L393-412, L423-479 | CONFIRMED (sum is 73; v3 groups are 18+22+25+18+10 = 93) |
| F-10 / C-3 | AGENTS:L62, L64-77 | CONFIRMED (6 + 3 + "6 more" + 2 = 17; category totals = 76) |
| F-11 / C-4 | AGENTS:L584-634; HOOKS:L135-186, L315-319 | CONFIRMED |
| F-12 / C-5 | HOOKS:L124-131, L137-186; AGENTS:L588-634 | CONFIRMED |
| F-14 / C-9 | HOOKS:L33-58; AGENTS:L355-357 | CONFIRMED (the `task_orchestrate` tool is absent from this session's tool list; `coordination_orchestrate` exists) |
| F-19 | AGENTS:L592-615, L594-596; HOOKS:L246-251 | CONFIRMED |
| F-20 | HOOKS:L302, L309, L275-277; AGENTS:L163, L643, L355-356, L711 | CONFIRMED |
| F-21 | AGENTS:L130, L131, L546; HOOKS:L332, L333, L355 | CONFIRMED |
| F-21 | "300x faster with HNSW (HOOKS L662)" | MISCITED. HOOKS has only 368 lines. The quote is at **AGENTS-SKILLS-COMMANDS-HOOKS.md:L662**. |
| F-22 | HOOKS:L9-16; "L318-L337" in text vs "L327-L337" in Cite | MISCITED (minor). The checked-box summary is at L327-337. L318 is inside the heredoc. |
| F-24 | AGENTS:L859-861, L210-227, L760-766 | CONFIRMED |

### Verdict T2.07: PASS-WITH-NOTES

All commands and placement facts exist in the source. Two citations are wrong in file or line. More materially for downstream consumers, F-03, F-04, F-05, and F-06 (and F-17 in part) label v3-target layouts as DOCUMENTED-INSTRUCTION. Treat them as DESIGN-PROPOSAL: they are an unexecuted optimization plan with an unticked checklist, not install instructions. The worker should relabel them. They do not change any command fact.

---

## T2.08 `v3/implementation/migration/`

### Ledger reconciliation

`git ls-tree` gives 2 files: MIGRATION-GUIDE.md (361 lines) and v3-migration-roadmap.md (1265). The report has the same 2 rows and counts. **MATCH.** `grep -ci ruflo` returns 0 for both files, which confirms F1.

### Command and placement claims

| ID | Citation | Result | Note |
|---|---|---|---|
| F2 | GUIDE:L9-11; ROAD:L1213-1216, L490; CLAUDE.md:L753 | CONFIRMED | Node 18 at GUIDE:L9 vs Node 20 at ROAD:L1214 and L490. |
| F3 quick | GUIDE:L19, L22, L28, L41, L44 | CONFIRMED | Verbatim. |
| F3 manual | GUIDE:L91, L98-101, L207, L241-245 | CONFIRMED | |
| F3 rollback | GUIDE:L309-317 (L311, L314, L317) | CONFIRMED | |
| F3 troubleshooting | GUIDE:L325, L332 | CONFIRMED | |
| F3 roadmap script | ROAD:L1184-1204 (L1189, L1193, L1197, L1201) | CONFIRMED | |
| F4 | GUIDE:L28; ROAD:L584, L1232-1253; CLAUDE.md:L292 | CONFIRMED | |
| F5 | GUIDE:L31-35, L98-101, L317; ROAD:L1221-1223 | CONFIRMED | |
| F6 | GUIDE:L55-60, L63-70, L76-85, L115-131; ROAD:L288-296 | CONFIRMED | The hook-shape claim is correctly marked UNVERIFIED. |
| F7 | GUIDE:L91, L108, L98-101, L106-131, L233-259, L136-166, L153, L161, L164 | CONFIRMED | There are 14 named v2 dirs (L139-152). The unmapped set is accurate as "not explicitly mapped". `orchestration/ # All coordinators consolidated` (L160) may implicitly absorb `swarm` and `hive-mind`. |
| F11 | GUIDE:L210, L225-231, L7-11 | CONFIRMED | |
| F12 | GUIDE:L41, L44 | CONFIRMED | |

### Other findings (sample of 12)

| ID | Citation | Result |
|---|---|---|
| F1 | GUIDE:L19; ROAD:L1227; CLAUDE.md:L3, L301, L764-775 | CONFIRMED (the CLAUDE.md lines match the project file) |
| F8 | GUIDE:L5, L342; ROAD:L572-573, L1059 | CONFIRMED |
| F9 | ROAD:L6-7, L1260, L79-84, L195-201, L308-312, L456-460, L592-596, L980-986, L598, L613, L992, L998, L1004 | CONFIRMED (no `- [x]` exists anywhere in ROAD) |
| F10 | GUIDE:L198, L278, L288, L301; CLAUDE.md:L680, L719, L724 | CONFIRMED |
| F13 | derived | Correctly labelled DESIGN-PROPOSAL under the report's own legend. The report redefines DESIGN-PROPOSAL as "my proposal", which differs from the T2.05 and T2.07 usage ("proposal in the source"). Consumers should read F13 as worker recommendation, not source content. |
| Contradictions 1-7 | as cited | CONFIRMED (all 7 re-checked) |

Process note: the report discloses that a repo-wide `git grep` triggered background auto-gc in the SRC object store. The validator confirmed that HEAD is still `097b09ae…` and that `git status --porcelain` is empty. The working tree and the pin are intact. Repacking objects does not change content.

### Verdict T2.08: PASS

---

## Material contradictions needing worker resolution

1. **T2.06 F24, Q14, and Section 4 (WRONG placement claim).** These say the docs document no user-scope write. COMPONENTS.md:L229, L234, and L239 (and README.md:L116, L121) state "Config stored in" `%APPDATA%`, `~/Library/Application Support`, and `~/.config`. Owner: T2.06 worker.
2. **T2.07 label errors (F-03, F-04, F-05, F-06, F-17 partial).** These label v3-target layouts as DOCUMENTED-INSTRUCTION when they are DESIGN-PROPOSAL. Downstream architecture work must not treat the nested skill and command layouts or `.claude/config.json` as documented install placement. Owner: T2.07 worker.
3. **Cross-report (for the T3 architecture phase, not a report error).** The four scopes give mutually incompatible hook placements: user `~/.claude/settings.json` (T2.05 R3, T2.07 F-16); project `.claude/settings.json` (T2.05 C1, T2.06 F13); project `.claude/config.json` with a `commands` array shape (T2.07 F-11, T2.08 F6). They also give four CLI entry points: `claude-flow`, `@claude-flow/cli`, `@claude-flow/hooks`, `agentic-flow@alpha`, plus `ruflo` from CLAUDE.md. Each report flags its local part correctly. Resolution needs code outside these scopes.

Minor miscitations to fix at the worker's convenience: T2.05 R5 (L307→L309); T2.05 R8 (README.md:L508-511→STATUSLINE-DAEMONS.md:L510); T2.06 F24 (L238→L239); T2.07 F-21 (HOOKS L662→AGENTS L662); T2.07 F-22 (L318→L327).
