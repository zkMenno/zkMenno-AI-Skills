# zkMenno's AI Skills

A personal collection of agent skills I use with Claude (claude.ai, the desktop app and Claude Code). Each skill lives in its own folder under `skills/` with a `SKILL.md` and its references, and should also work in other agents that read the open `SKILL.md` format.

## Skills

### Design suite

Four skills that work as a chain: brief, then Figma or code, then review. Each loads only the references its job needs.

| Skill | What it does |
|---|---|
| [`design-brief`](skills/design-brief) | Turns a vague UI request into a senior designer's brief: mode, a specific visual reference, design system, structure, refuse list. Picks a direction for new work and writes or updates a [DESIGN.md](https://github.com/google-labs-code/design.md). Also rewrites prompts for Figma Make, Stitch, v0 or Lovable. |
| [`design-figma`](skills/design-figma) | Design judgement for working in Figma through the Figma MCP server: DESIGN.md tokens as variables and styles, components with every state, real content, a screenshot check before handoff. |
| [`design-build`](skills/design-build) | Builds or restyles web UI in code: tokens, then copy, then structure, then motion. Bundles 188 of Chrome's web platform guides offline, so native dialogs, popovers and view transitions are built correctly. |
| [`design-review`](skills/design-review) | UX critique with heuristic scores, accessibility, Core Web Vitals, layout shift, worst-case data, animation review and a final polish pass. Works on live sites, local builds, code or Figma frames. |

The suite merges and reconciles eight open-source projects. Where they disagreed (card hover, durations, scroll reveals, type scales), one rule was picked and the reasoning written down in [`SOURCES-AND-OVERLAP.md`](skills/design-build/references/SOURCES-AND-OVERLAP.md).

### Marketing suite

| Skill | What it does |
|---|---|
| [`marketing-suite`](skills/marketing-suite) | A full marketing department in one skill. Scored website and funnel audits, copy with panel scoring and de-slop, ad hooks and paid-ads diagnosis, GEO and SEO, email, social, launches, positioning, offers, pricing, CRO, analytics and test design, plus 53 specialist playbooks for everything from referrals to RevOps. |

It merges two collections: marketing-os supplies the core method (scores, artefacts, an honesty spine) and marketingskills supplies the depth. Where they overlap, the skill's router says which one leads.

### Writing suite

| Skill | What it does |
|---|---|
| [`unslop-writing`](skills/unslop-writing) | Finds and removes AI writing patterns, as an audit or a two-pass rewrite, and can learn and write in your voice. It is the full unslop skill plus an extended pack of 127 scanner rules for stock AI phrases (hype, corporate clichés, generic openers, canned endings), each with a one-line fix. |

### Agentic suite

| Skill | What it does |
|---|---|
| [`agent-job`](skills/agent-job) | Defines a new agent by interview: its job and limits, good and bad examples, a separate judge with pass or fail checks, and a rule from every correction. Ends with a dry run before anything is scheduled. |
| [`agent-guardrails`](skills/agent-guardrails) | Makes a repo safe for long agent runs: deny rules for what can't be undone, a Stop hook that runs fast checks before Claude may finish (tested by a script), personal auto-mode and sandbox settings, and merge gates. |
| [`instruction-audit`](skills/instruction-audit) | Audits and prunes agent instructions against the current model: what to keep, enforce, move to a skill or cut, with evidence before cutting and PRs instead of silent edits. |

`agent-guardrails` and `instruction-audit` follow "Rethinking Claude Code best practices" (claude.dev, Dec 2026): rules that must hold live in settings, hooks and CI; prose keeps only what the agent can't see in the code.

## Install

**claude.ai or the Claude desktop app:** download a `.skill` file from [`dist/`](dist) and upload it under Plugins (previously Customize > Skills).

**Claude Code:**

```text
/plugin marketplace add zkMenno/zkMenno-AI-Skills
/plugin install design-suite@zkmenno-ai-skills
/plugin install marketing-suite@zkmenno-ai-skills
/plugin install writing-suite@zkmenno-ai-skills
/plugin install agentic-suite@zkmenno-ai-skills
```

**Other agents ([skills.sh](https://skills.sh)):**

```bash
npx skills add https://github.com/zkMenno/zkMenno-AI-Skills --skill design-build
```

Or copy a folder from `skills/` into your agent's skills directory.

## Built on

Every skill here combines other people's open-source work. All credit for the underlying ideas goes to their authors; each skill's own README lists exactly what it took from where, and licences are kept in each skill's `LICENSES/` folder.

**Design suite**

- [Impeccable](https://github.com/pbakaus/impeccable) by Paul Bakaus: modes, craft floor, critique, audit, polish (Apache-2.0)
- [Emil Kowalski's skills](https://github.com/emilkowalski/skills): motion and interaction craft (MIT)
- [tasteskill](https://github.com/Leonxlnx/taste-skill) by Leonxlnx: company-site rules and the copy layer (MIT)
- [Gemini frontend design](https://github.com/google-gemini/demolab/tree/main/skills/gemini-frontend-design) from Google: hero and landing composition (Apache-2.0)
- [DESIGN.md](https://github.com/google-labs-code/design.md) from Google Labs: the design system file format (Apache-2.0)
- [Stitch skills](https://github.com/google-labs-code/stitch-skills) from Google Labs: the prompt-enhancement pipeline (Apache-2.0)
- [Modern Web Guidance](https://github.com/GoogleChrome/modern-web-guidance) from Google Chrome: web platform guides (Apache-2.0)
- [Chrome DevTools MCP](https://github.com/ChromeDevTools/chrome-devtools-mcp) from Google Chrome: accessibility and LCP debugging (Apache-2.0)

**Marketing suite**

- [marketing-os](https://github.com/Yuzzyuk/marketing-os) by Yuzzyuk and contributors: core modules, scoring and the honesty spine (MIT)
- [marketingskills](https://github.com/coreyhaines31/marketingskills) by Corey Haines: 53 specialist playbooks (MIT)

**Writing suite**

- [unslop](https://github.com/theclaymethod/unslop) by claytonkim (The Clay Method): the full de-slop skill (MIT)
- [148 AI phrases to avoid](https://www.boki.io/blog/ai-phrases-to-avoid) by Boki: the phrase list behind the extended pack (not bundled)

**Agentic suite**

- Greg Isenberg ([@gregisenberg](https://x.com/gregisenberg)): the slide series behind `agent-job` (ideas only, not bundled)

## Other skills worth installing

Not mine, but I use or rate them:

- [**ponytail**](https://github.com/DietrichGebert/ponytail): makes a coding agent reuse existing code, the standard library and native platform features before writing new code.
- [**caveman**](https://github.com/JuliusBrussee/caveman): shortens what the agent says.
- [**superpowers**](https://github.com/obra/superpowers): a full development method for coding agents (brainstorm, plan, test-driven work, review).
- [**ui-research**](https://github.com/emilkowalski/skills/tree/main/skills/ui-research) by Emil Kowalski: researches how the best products solve a UI pattern. The design suite calls it when it is installed.
- [**Anthropic skills**](https://github.com/anthropics/skills): the official examples, including documents (docx, xlsx, pptx, pdf) and the skill creator.

## Licence

Original work in this repo: [MIT](LICENSE). Bundled third-party files keep their own licences; see each skill's `NOTICE.md`.
