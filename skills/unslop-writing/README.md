# unslop-writing

Finds and removes AI writing patterns in prose. It can audit (flag only) or rewrite in two passes, and it can learn and write in your voice.

This is the full [unslop](https://github.com/theclaymethod/unslop) skill, plus an extended phrase pack. The pack adds 127 scanner rules for stock AI phrases: generic openers, filler and hedges, hype, corporate clichés, sentence templates and canned endings. Each rule has a one-line fix that asks for the concrete thing the phrase hides: the number, the name, the step or the source. The original unslop scanner caught 20 of the 157 test sentences built from Boki's list; with the pack it catches all 157, each tested on its own.

## Commands

| Command | What it does |
|---|---|
| `/unslop-writing <text>` or `rewrite` | Diagnose, rewrite under the preservation rules, validate. |
| `cleanup` (or "audit", "just flag it") | Reviewable suggestions, or a report that changes nothing. |
| `teach` | Builds a voice profile from your own writing. |
| `mimic` | Drafts or rewrites in that voice. |

## What the pack adds

- `references/packs/extended-phrases.json`: the rules (regex, category, severity, fix).
- `scripts/banned_phrase_scan.py`: loads the pack next to its built-in patterns.
- `references/taboo-phrases.md`: a new "Extended Phrase Pack" section with the groups and usage rules.
- `SKILL.md`: two rules for every pass. Never invent the number or source that a fix asks for; write `[SOURCE NEEDED]` instead. End on a next step, not a recap.

Context-dependent rules are `soft` ("robust statistical methods" and the car's "under the hood" are fine). The scanner reports them; the agent decides.

## Based on

All credit for the underlying work goes to the original authors.

| Source | Author | Licence | Used for |
|---|---|---|---|
| [unslop](https://github.com/theclaymethod/unslop) | claytonkim (The Clay Method) | MIT | The whole skill: contract, commands, presets, scanners, catalog |
| [148 AI phrases to avoid](https://www.boki.io/blog/ai-phrases-to-avoid) | Boki | Article (not bundled) | The phrase list behind the extended pack. Regexes and fix notes are written for this skill. |

Licence text: [`LICENSES/`](LICENSES). Changes from the original: [`NOTICE.md`](NOTICE.md).

## Install

- **claude.ai or the desktop app:** upload `unslop-writing.skill` from the repo's [`dist/`](../../dist) folder under Plugins.
- **Claude Code:** `/plugin marketplace add zkMenno/zkMenno-AI-Skills`, then `/plugin install writing-suite@zkmenno-ai-skills`.
- **Other agents:** `npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill unslop-writing`

If you also have the original `unslop` installed, remove one of them so they do not both trigger.

Part of [zkMenno's AI Skills](../../README.md).
