---
name: agent-guardrails
description: Set up or check a repo so agents can work for hours without a human in the loop - deny rules for what can't be undone, a Stop hook that runs fast checks before Claude may finish, personal auto-mode and sandbox settings, CI and review gates. Use for "set up guardrails", "make this repo safe for agents", "add a Stop hook", "deny rules", "auto mode setup", or when scaffolding a new repo.
---

# Agent guardrails

Models now steer themselves; the setup decides what they may do and when they are done. Each step that leaves the
human loop must be covered by the model, the harness or the environment. Rules that must hold go into settings,
hooks and CI. Prose keeps only one plain sentence per rule, with its reason.

Based on "Rethinking Claude Code best practices" (claude.dev, Dec 2026).

Where it holds: `.claude/settings.json` (deny rules, hooks) loads only in Claude Code started from the repo root.
Chats in the Claude app (formerly Cowork) that clone a repo load its `CLAUDE.md`, `AGENTS.md`, skills and agents, but not that file (tested
Dec 2026: a denied command ran). So write every hard rule twice: once as a setting, once as a plain instruction with its
reason, including "run `bash .claude/check.sh` before you say done, unless the Stop hook runs it here" (otherwise the
same check runs twice). In the Claude app, GitHub rules and CI are the only gates
that can't be skipped. Check `/help` or the docs if a setting
name below has changed.

## 1. Take stock (read-only)
- Instruction files (`CLAUDE.md`, `AGENTS.md`, nested ones), `.claude/settings*.json`, `.claude/hooks/`, skills, agents.
- Every never/always/must rule. Classify each: **deny rule** (a command or file the agent must not touch), **hook**
  (a check that must run), **CI / branch rule** (a merge gate), or **judgment** (stays as one sentence).
- Commands in scripts, CI and README that publish, deploy or delete data. Note alternate spellings a deny rule
  would miss (`sh -c '…'`, `git checkout .`).
- Secret-bearing ignored files: `git ls-files --others --ignored --exclude-standard --directory`.
- Server-side gates: `gh api repos/<o>/<r>/rulesets` and `.../branches/<b>/protection`. A 403 "Upgrade to GitHub Pro"
  on a private repo means nothing on the server stops a merge.

## 2. Deny what can't be undone
Ask of each action: if the agent gets this wrong once, can I take it back? Reverting code is fine. Discarded
uncommitted work, a leaked key or a force push is not.

Copy `assets/settings.json` to `.claude/settings.json` and add repo-specific lines (extra env files, deploy commands).
Notes:
- `Read(.env)` covers nested files; each variant (`.env.production`) needs its own line. Don't deny `.env.example`.
- Bash rules match command text only. The sandbox (step 5) and CI catch what text matching misses.
- Deny edits to the guardrails themselves (`Edit(/.claude/settings.json)`, `Edit(/.claude/hooks/**)`,
  `Edit(/.claude/check.sh)`) so a session can't loosen its own checks.
- Don't deny what the repo's own workflow needs (some workflows let Claude merge with `gh pr merge`). Change the
  workflow first, then the rule.
- Put `permissions.ask` rules in personal settings, never the repo, or cloud sessions wait forever.

## 3. Checks Claude has to pass
- Write `.claude/check.sh` from `assets/check.sh`: the repo's fastest meaningful checks (typecheck, lint, unit tests,
  build). Under about 3 minutes, runs from a fresh clone, prints what failed, exits non-zero on failure. If deps are
  missing it should fail with the install command, so the agent fixes it instead of skipping.
- Copy `assets/on-stop.sh` to `.claude/hooks/on-stop.sh`. It runs only in cloud sessions, only when something
  changed, exits 2 on failure (the agent keeps working) and gives up after 3 tries (no endless loop).
- Prove it: `bash scripts/test-hook.sh <repo> '<break cmd>' '<restore cmd>'`. Expect PASS.
- Run `check.sh` yourself and record the time. Don't ship a check you haven't seen pass.

## 4. Instructions
Add one short "Guardrails" section to the main instruction file: run `check.sh` once before saying done where no
Stop hook runs it, what never to do and why, where `settings.json` enforces it (and where it does not), and "if a guardrail blocks something the job
needs, stop and tell the owner". If `CLAUDE.md` only says
"read AGENTS.md", replace that with `@AGENTS.md` so the rules load every time. For other agents, add: "run
`bash .claude/check.sh` before you finish".

## 5. Personal settings (the owner applies these)
Draft `~/.claude/settings.json` from `assets/personal-settings.json`: auto-mode `environment`, `allow`, `soft_deny`,
`hard_deny` (always keep `"$defaults"`), home-folder secret denies and a strict sandbox. Never edit the owner's
personal settings yourself. Remind them:
- Native Windows has no sandbox: use WSL2 (`bubblewrap`, `socat`) or cloud sessions.
- Remove broad saved allow rules (`/permissions`); `Bash(git push *)` also matches `--force`.
- Test the sandbox: `claude --settings '{"sandbox":{"enabled":true,"allowUnsandboxedCommands":false}}'`, then ask
  Claude to `touch ../hello.txt`. It must fail.

## 6. Merge gates (report; the owner decides)
- CI runs `check.sh` plus slow suites on every PR, with no deploy secrets.
- Branch protection: require a PR and the CI job by name, apply to admins, no bypass. Private repos need a paid
  GitHub plan for this.
- CODEOWNERS for `.claude/`, `.github/`, check scripts and acceptance tests.
- `REVIEW.md` for the fresh reviewer: what failure means here, evidence by file and line, at most 5 nits.

## Output
One branch and PR per repo, nothing merged. The PR says what each rule blocks, how the hook was tested, any side
effect (for example `git restore --staged` is denied: use `git reset <file>`), and the undo (revert the PR). Then a
short list of what only the owner can do: personal settings, branch protection, plan upgrades.
