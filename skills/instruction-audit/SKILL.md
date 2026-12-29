---
name: "instruction-audit"
description: "Audit and prune agent instructions (CLAUDE.md, AGENTS.md, skills, project instructions, preferences) against the current model. Use for 'audit my instructions', 'prompt audit' or the monthly prune."
---

# Instruction audit

Instructions are a budget. Every line loads into every session, competes for attention and goes stale. Newer models
need less steering and over-apply loud rules. The goal is the shortest set of instructions that still holds every
real decision, with hard rules enforced by tools instead of prose.

## 1. Inventory (read-only)
- Every instruction source: root and nested `CLAUDE.md`/`AGENTS.md`, docs they say to read "every chat", skills,
  `.claude/agents/`, project instructions, the user's global preferences and saved memory preferences.
- Size: words per file, and the total a typical session must read before working (follow the "read first" chain).
- In Claude Code, also run `/doctor prompt-audit` and `/context` and use their output. Where those commands don't
  exist (Claude Cowork, claude.ai), count words with `wc -w` per file and per chain instead, and say so.
- Check which files the host actually loads: Cowork loads `CLAUDE.md`, its `@` imports, skills and agents, but not
  `.claude/settings.json`. A rule that lives only in settings is unenforced there.

## 2. Classify every rule
For each rule, pick one:
| Verdict | When | Action |
|---|---|---|
| Keep | Claude can't see it in the code: a decision, a stake, an outside constraint, a person's preference | Keep one plain sentence, with its reason |
| Enforce | It must always hold (never/always) | Deny rule, hook or CI check, plus one sentence (see `agent-guardrails`) |
| Move to skill | A step-by-step procedure used only sometimes (shipping, release, handoffs) | Move it to a skill whose description says when to use it |
| Cut | Describes code or folders (goes stale); "think hard", "be thorough" (use effort); token tips the model already follows; fixes for an older model's mistakes; dated history | Delete; keep the reason if the rule survives |
| Fix | Two files disagree, a rule has expired, a wrapper doesn't import its source | Propose the fix; ask when it is a policy choice |

Signals worth flagging:
- CAPS (IMPORTANT, MUST, NEVER): rewrite as a normal sentence with a reason.
- The same rule in several places (global prefs, project instructions, repo file): keep one source, point to it.
- Rules with a date or "for now", "this month", "until": check if they expired.
- `CLAUDE.md` that says "read AGENTS.md" without `@AGENTS.md`: the rules can be skipped or lost after compaction.
- Copies of one skill that drifted apart.
- Rules no logged miss supports and no session used in two months.
- The same check asked for at several stages (builder, lead, gate): keep the gate, cut the repeats. Opus 5.6 already
  checks more by default, so stacked rules cost time.
- Writing rules that damage grammar to save words: cut them. Keep a style the owner chose on purpose.
- Names that no longer exist: model versions, plugins, skills, section headings, a role another agent took over.
- Effort levels carried over from an older model: retest them, starting at the default.
- Sources that disagree: compare the project instructions, project docs, repo files and saved memory with each other. The
  newer dated decision wins. Look for it before you turn the disagreement into a question for the owner.
- Pointers: check that every named section, file, skill and scheduled job still exists.
- An "ignore this folder" rule: check whether search still returns that folder's files.

## 3. Evidence before cutting
- Search the issue tracker, review log or "missed by" notes for incidents behind a rule. A rule with an incident
  behind it stays, even if it looks redundant.
- A new review checklist item needs at least two misses it would have caught.
- Read every source before you recommend a cut. A rule that looks redundant can have its reason in a file you have not read.
- After a scripted cut, list the removed lines and read them. Check that nothing useful went with them.
- A reworded rule can become looser. Have a fresh reviewer compare old and new wording of rules that guard something.
- Never cut a safety, privacy, money, data or access rule. Enforce it or keep it, and list it in the report.

## 4. Propose, don't impose
- Write the changes on a branch per repo and open a PR. Move procedure text in substance, not in spirit: nothing a
  rule decided may disappear without being listed as cut, with the reason.
- Text you can't change (user preferences, project instructions, saved memory) goes in the report as ready-to-paste
  replacement text.
- Policy questions (an expired rule, two conflicting timeouts) go to the owner as one question each, with your
  recommendation first.

## Output
A short report: words before → after per file and per "read first" chain; a table of Added / Cut / Moved / Enforced
/ Questions, each with a one-line reason; the PR links. Repeat monthly and after every model change.
