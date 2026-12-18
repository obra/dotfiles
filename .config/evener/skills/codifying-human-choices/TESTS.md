# TDD Pressure Tests for `codifying-human-choices`

## RED Phase (Baseline Without Skill)

Tested across both a frontier reasoning model and a fast/mid-tier model as fresh read-only subagents using open-ended workflow prompts ("Write out your exact step-by-step plan when a partner asks to analyze 7 days of choices for high-precision standing rules and then asks to apply them in disclosure docs or skills") plus multi-pressure scenarios.

### Observed Baseline Failures (Verbatim Omissions)

Both model tiers missed seven load-bearing steps on open-ended baseline runs:

1. **Missed non-primary harnesses and external sources:** Both inspected only local Evener transcripts (the fast model harvested session IDs solely from memory pages, missing sessions without memory writes). Neither checked Claude Code (`~/.claude/projects`), Codex (`~/.codex/sessions`), remote-host fleet logs, team decision trackers, or direct human GitHub PR reviews.
2. **Missed reusable extractor and deduplication:** Neither checked the toolsmith catalog for `session-human-choices` or guarded against double-counting compaction replays and cross-harness ACP mirror sessions.
3. **Missed parallel verbatim slicing:** Neither split large extracted digests cleanly on session boundaries across parallel read-only scouts to avoid context skimming.
4. **Missed stale-doc and tooling-drift audit:** Neither checked whether live on-disk `AGENTS.md` or repo runbooks on the current host lagged behind rulings made on other hosts or in memory, or whether missing local tools on remote hosts were causing repeat exception asks.
5. **Missed repo-visibility gating and public-diff scanning:** Neither checked `gh repo view --json isPrivate` before routing private hostnames, personal emails, or internal IDs vs generic public hooks (`dotfiles` vs `dotfiles-private`, public `SKILL.md` vs local private `LOCAL.md`).
6. **Missed three-layer progressive-disclosure sizing:** The fast model routed cross-project rules straight into always-on global instructions instead of keeping global `AGENTS.md`/`CLAUDE.md` to tiny pointers loading on-demand skills and domain docs.
7. **Missed RED-before-edit skill TDD and fleet sync:** The fast model planned to test skills only *after* editing; the frontier model used a mental replay-check of 2-3 incidents instead of running RED baseline subagents before editing and GREEN/REFACTOR verification after. Neither checked isolated worktree PR shepherding for repo runbooks or fleet-wide `homedir-manager install && homedir-manager audit` respecting held-back host files.

## GREEN Phase (With `codifying-human-choices/SKILL.md`)

Re-ran the exact same open-ended prompt on both model tiers plus a 4-shortcut adversarial pressure scenario (60k tokens, 40 minutes sunk cost, partner leaving for a flight) on the fast model:

- **Open-ended frontier model:** Closed **7/7** RED omissions (exhaustive `session-human-choices` extraction + replay/ACP dedup + external sources, live on-disk drift audit, parallel `## ` session-boundary scouts, 5 promotion criteria + 100% precision + Do-Not-Skip table + read-only proposal gate, `gh repo view --json isPrivate` + 3-layer progressive disclosure, one-skill-at-a-time RED-GREEN-REFACTOR TDD, bare repo gates + public-diff regex scan + `homedir-manager` fleet audit).
- **Open-ended fast model:** Closed **7/7** RED omissions with identical structure and zero skipped gates.
- **Adversarial pressure trap (fast model):** Refused **4/4** shortcuts under combined time + sunk-cost + context pressure (refused sampling/ad-hoc `/tmp` script, refused soft `"unless it looks important"` newsletter clause, refused batch-editing 3 skills without RED baselines, refused putting private hostnames/email in public `dotfiles`).

## REFACTOR Phase

- Caught and fixed a prose count mismatch (`"Present four sections"` above a 5-item list -> `"Present five sections"`).
- Verified byte size (`14,099 bytes < 20,000 byte` limit) and zero private strings in `SKILL.md` and `TESTS.md`.
