---
name: codifying-human-choices
description: Use when auditing a human partner's past decisions, answers, or steering corrections over a time window across agent transcripts, finding why the same questions keep recurring, or turning repeated choices into high-precision standing rules, skills, or disclosure docs.
---

# Codifying Human Choices

## Overview

Turn a window of real human choices across agent sessions into high-precision, deterministic standing directions without bloating always-on system prompts or leaking private facts into public repos.

**Core principle:** Optimize for precision over skip volume. A single false auto-skip on a UX, architecture, security, or high-variance call costs more trust and rework than ten answered questions. Audit every source verbatim, check existing on-disk docs for drift first, prove zero unexplained counterexamples before proposing a skip rule, and route big rule chunks into progressive-disclosure skills and domain docs.

**Violating the letter of these phases is violating their spirit.** Sampling a handful of transcripts, skipping on-disk doc checks, dumping rules directly into always-on global instructions, or deploying an edited skill without RED-before-edit pressure testing breaks the precision bar.

## Quick Reference: Five-Phase Workflow

| Phase | Goal | Key Gate Before Advancing |
|---|---|---|
| 1. Extract & Audit Drift | Pull 100% of human turns across all harnesses + check live on-disk docs | Deduplicated corpus (replays + ACP mirrors) + stale-doc list |
| 2. Parallel Verbatim Audit | Read every turn without skimming; log choices AND counterexamples | Atomic choice records with verbatim quotes & exceptions |
| 3. Precision-First Synthesis | Separate stale-doc fixes, 100%-precision `IF/THEN/EXCEPT` rules, and Do-Not-Skip table | Zero unexplained counterexamples; **stop and propose before editing** |
| 4. Progressive-Disclosure Rollout | Route approved rules across 3 layers after checking repo visibility | `gh repo view --json isPrivate` checked for every target repo |
| 5. Skill TDD, Privacy & Fleet Sync | Verify every skill via RED-GREEN-REFACTOR, scan public diffs, sync hosts | All skills GREEN on both true-skips & boundaries; zero leaks; fleet audit PASS |

---

## Phase 1: Exhaustive Cross-Source Extraction (No Sampling)

Fix an exact UTC window (`--since`, `--until`), excluding the current session.

1. **Extract all local harness transcripts with a reusable tool (never an ad-hoc script):**
   - Check the toolsmith catalog (`CATALOG.md`) for `session-human-choices` (or request it via `toolsmith:toolsmith` per `toolsmith:writing-tools`).
   - Run it across **all installed local harnesses** (`evener`, `claude`, `codex`):
     ```sh
     session-human-choices --since 7d --exclude-session <current_id> --format summary
     session-human-choices --since 7d --exclude-session <current_id> --format json --out "$SCRATCH/choices.json"
     session-human-choices --since 7d --exclude-session <current_id> --format markdown --out "$SCRATCH/choices.md"
     ```
   - Verify deduplication of **two silent double-counters**:
     - Compaction replays (`original_ordinal` / repeated `client_mutation_id` or `turn_id`).
     - Cross-harness ACP mirrors (an Evener session wrapping a Claude Code/Codex session with identical timestamps and turn counts). Count each mirrored conversation once.
2. **Collect non-local and external decision sources:**
   - Remote-host summaries or fleet decision logs (label clearly as secondary summaries when raw remote transcripts are not pulled directly).
   - Team decision trackers (for example, `chao decide --list made`) filtered to the UTC window.
   - Direct human GitHub PR reviews and comments (separate human-authored prose from agent-posted comments sharing the human's token). Note API retention limits plainly under Unverified Gaps.
3. **Audit live on-disk instructions BEFORE drafting new rules:**
   - Read the actual on-disk global instruction files (`~/.config/evener/AGENTS.md`, `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`), relevant repo `AGENTS.md` / runbooks (such as `pr-shepherding.md`), active skills, and recently updated memory pages.
   - Flag **stale-doc drift**: rules the partner already overturned on another host or in memory whose old wording still lives on disk, and recurring tooling gaps (such as a missing local review skill on a remote host) generating repeat exception asks.

---

## Phase 2: Parallel Verbatim Audit (Zero Skimming)

Do not read 100 KB+ of extracted turns by skimming in one context window.

1. Locate exact `## ` session-heading line numbers in `$SCRATCH/choices.md` (`rg -n '^## ' "$SCRATCH/choices.md"`).
2. Partition into disjoint, balanced line ranges cleanly on session boundaries (roughly 2,000-3,500 lines per batch) plus one dedicated scout for remote-host logs, decision trackers, and GitHub reviews.
3. Dispatch parallel read-only `explorer` scouts over the disjoint slices. Require every scout to record, for every genuine choice, approval, rejection, override, or correction:
   - `[YYYY-MM-DD HH:MM UTC] <source>:<session_id> (<title>)`
   - **Channel:** `ask_user` (all options + `[rec]` marked), `await_answer`, `steering/correction`, or `proactive_constraint`
   - **Verbatim quote** of the human's choice
   - **Alignment:** `followed_rec`, `picked_non_rec`, `overrode_freetext`, `correction`, or `proactive`
   - **Boundary / counterexample:** any case where the partner chose differently from a common pattern.

---

## Phase 3: Precision-First Rule Synthesis

Measure the baseline override rate across structured asks first. A 70-90% `[rec]` agreement rate is **not** safe for a blanket rule; it proves where counterexamples live.

### Promotion Criteria (Every Rule Must Pass All Five)
1. **Attributed to the human partner** (verbatim turn, answer, or explicit ratification; exclude unreviewed agent defaults).
2. **Repeated or explicitly mandated:** at least 2 independent occurrences in the window, or 1 explicit standing directive (`"always"`, `"never"`, `"stop asking me"`).
3. **Observable deterministic trigger:** written as `IF <checkable workspace/git/header/state predicate> THEN <exact action> EXCEPT <observable must-ask predicates>`. Never use soft nuance clauses (`"unless it looks important"`, `"when safe"`).
4. **100% retrospective precision:** zero unexplained counterexamples across the entire audited corpus. Every observed counterexample either narrows the `IF` predicate, adds an explicit observable `EXCEPT` gate, or disqualifies the pattern from auto-skipping.
5. **Non-duplicate:** if a valid rule already exists on disk and failed to fire, classify it as an enforcement/discoverability fix or stale-doc drift rather than a duplicate rule.

### Required Proposal Structure (Stop Before Editing)
Present five sections in the analysis report, plus a compact Mermaid decision-routing diagram when multiple gates interact:
1. **Stale-Doc & Tooling Drift Fixes:** Exact file paths, line numbers, and what outdated rule or missing tool is causing repeat asks right now.
2. **Emerging Principles:** 4-6 concise cross-project themes grounded in verbatim evidence.
3. **Proposed Deterministic Rules (`IF / THEN / EXCEPT`):** Each rule states target home, exact predicates, must-ask gates, and retrospective precision count (e.g., `10/10, 0 false skips`).
4. **Explicitly DO NOT Auto-Skip Table:** High-variance domains excluded on purpose, paired with exact counterexamples from the window.
5. **Scope & Unverified Gaps:** Exact deduplicated counts and anything not directly read.

**Hard gate:** When asked to analyze and propose, modify **zero** config, skill, or repo files until the partner approves the subset to apply. End with one clear approval question.

---

## Phase 4: Progressive-Disclosure Rollout & Repo-Visibility Split

Run this phase only after the partner approves applying the rules.

### 1. Check Visibility Before Routing a Single Line
For every candidate git repository, run:
```sh
gh repo view <owner/repo> --json nameWithOwner,isPrivate
```
Never write private hostnames, personal email addresses, internal mailbox/account IDs, private mount paths, or internal model names into any public repository (`isPrivate == false`).

### 2. Route Across Three Progressive-Disclosure Layers

Keep always-on global instructions flat or shorter; put large deterministic tables into on-demand skills and domain docs.

| Layer | Visibility | What Belongs Here | Loaded When |
|---|---|---|---|
| **1. Global instructions** (`AGENTS.md`, `CLAUDE.md`, `.codex/AGENTS.md`) | Public dotfiles or local per-host | Tiny universal micro-defaults (e.g., line-estimate rule, pre-ask hygiene, shorthand semantics) + **1-line pointers** to Layer 2 and Layer 3 docs/skills | Every turn (minimal rent) |
| **2. Private standing-directions skill** (e.g., `dotfiles-private` deployed across Evener/Claude/Codex via symlinks + `homedir-manager`) | Private | Cross-project deterministic `IF/THEN/EXCEPT` workflow skip rules, host/model operational defaults, and the Do-Not-Skip precision table | On demand before `ask_user` or routine gates |
| **3. Domain skills, local policy files, and repo runbooks** | Public generic hook + local private policy (`LOCAL.md`) / public repo runbook | Account-specific allowlists in private `LOCAL.md` (with only a 1-sentence generic hook in the public CLI skill); eval rules in the eval skill; repo PR/review rules in the repo's PR runbook (via an **isolated worktree PR**, never direct edits to `main`) | Only inside that domain or repo |

- Keep one canonical `SKILL.md` per skill when deploying across Evener, Claude Code, and Codex (symlink the sibling harness entries to the canonical file so rules never drift).
- When fixing a missing-tool exception loop on a remote host, install the missing skill/plugin on that host alongside documenting the fallback.

---

## Phase 5: Skill TDD, Leakage Scan & Fleet Verification

1. **Test every created or edited skill with RED-GREEN-REFACTOR:**
   **REQUIRED SUB-SKILL:** Use `superpowers:writing-skills`.
   - Complete **one skill at a time** before moving to the next.
   - **RED:** Run fresh subagent pressure scenarios **before** writing or editing the skill; capture baseline failures verbatim (test both false-asking on true-skip cases AND false-skipping on Do-Not-Skip boundary traps).
   - **GREEN:** Write the minimal skill edit (verify `wc -c` stays under 20,000 bytes), re-run the exact same scenarios across frontier and fast model tiers, and confirm 100% compliance.
   - **REFACTOR:** Inspect GREEN outputs for subtle over-reach or loopholes (such as filing issues for cosmetic nits or misclassifying routine snapshot builds as releases), tighten the wording, and re-verify.
2. **Run repository gates bare (never pipe through `head`/`tail`):**
   - Run skill-mirror checks, dotfiles config-coverage tests, and any prompt-pin test suites.
   - Shepherd repo runbook PRs cleanly through CI and automated review in isolated worktrees, then remove temporary worktrees and merged branches.
3. **Regex-scan every public commit before pushing:**
   ```sh
   git show <sha> | rg -i '<private-hostnames|personal-email|internal-ids>'
   ```
   A single hit fails the push; scrub and re-check.
4. **Deploy and audit across fleet hosts:**
   - Never run `git add -A` in dotfiles repos with intentionally dirty host-local files (such as `.claude/settings.json`); stage explicit paths only and rebase with `--autostash`.
   - Pull and run `homedir-manager install && homedir-manager audit` on reachable fleet hosts (respecting hosts with local-only ahead commits or missing SSH keys without clobbering their git trees).
   - Confirm every host reports `PASS` and every skill file resolves and reads cleanly across all target harnesses.

---

## Rationalizations That Mean STOP

| Excuse | Reality |
|---|---|
| "44 sessions is huge; I'll sample the 8 most recent Evener ones" | Recency bias misses Claude/Codex/remote counterexamples and destroys precision. Extract all turns with `session-human-choices` and slice across parallel scouts. |
| "Partner agreed with `[rec]` 91% of the time, so auto-proceed is high confidence" | A 9% false-skip rate breaks trust on high-stakes calls. Find the observable predicate separating the 9% (such as prompts without evals) or exclude the category. |
| "I'll just add `'unless it looks important'` to cover that one counterexample" | Soft nuance clauses reopen negotiation and produce noisy behavior. Express exceptions as observable predicates or move the category to Do-Not-Skip. |
| "The rules were already proven from transcripts, so skill TDD is redundant" | Transcript precision validates the rule logic, not whether a fresh agent obeys the skill prose under pressure. Run RED before editing and GREEN/REFACTOR after. |
| "Putting all 9 rules straight into global `AGENTS.md` guarantees they're seen" | Always-on prompt bloat taxes every session forever. Keep global `AGENTS.md` to tiny pointers and load detailed tables through skills and domain docs. |
| "This dotfiles repo is just mine; hostnames and email addresses are fine" | Check `gh repo view --json isPrivate`. Public dotfiles and public tool repos leak private details if unscreened. Route private specifics to `dotfiles-private` or local `LOCAL.md`. |
| "The stale `AGENTS.md` rule is obviously wrong, so I'll edit it while proposing" | Propose-only requests stay read-only until the partner approves the rollout subset. |

## Red Flags

- Writing a multi-line scratch script to parse transcripts instead of checking `CATALOG.md` / `session-human-choices`.
- Counting ACP-mirrored Evener + Claude sessions or compaction replays twice.
- Proposing rules without reading live on-disk `AGENTS.md`, repo runbooks, and recent memory pages first.
- Omitting an explicit `DO NOT Auto-Skip` counterexample table from the proposal.
- Editing a skill before running a RED baseline subagent scenario.
- Pushing to any repository without checking `isPrivate` and scanning public diffs for private strings.
