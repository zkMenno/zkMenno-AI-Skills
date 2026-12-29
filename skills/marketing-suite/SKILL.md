---
name: marketing-suite
description: A full marketing department in one skill - scored website and funnel audits, copy with panel scoring and de-slop, ad hooks and paid-ads diagnosis, GEO/AI search, SEO, email, social, launches, positioning, offers, pricing, CRO, onboarding, referrals, analytics and test design, plus 53 specialist playbooks. Use for any marketing, growth, conversion, copy, ads, SEO or launch task. For the visual design of a page use design-build or design-review.
---

# Marketing suite

Two collections merged into one router:

- **Core method** (`references/core/`, from Yuzzyuk's marketing-os): 18 modules with scored audits, artifact-first output and an honesty spine. It leads whenever a core module covers the task.
- **Specialist playbooks** (`references/playbooks/<name>/`, from Corey Haines' marketingskills): 53 deep playbooks. Use them for topics the core does not cover, and as depth behind a core module. Each has a `GUIDE.md` and, where it had references, one merged `REFERENCE.md` (anchors per original file).

Open only what the task needs: usually one core module plus at most one or two playbooks.

## Three rules that hold everywhere

1. **Score everything.** Every audit ends in a weighted 0-100 with the rubric shown. Findings without a number are hard to act on and easy to argue with.
2. **Ship artefacts, not advice.** Write the replacement headline, the email, the JSON-LD block, the screenshot caption. "Your headline is vague" is not a deliverable; the rewritten headline is.
3. **State what you could not determine.** Every report ends with a gaps section. A stated gap is credible; a silently filled one destroys the document.

## Setup: context first

Look for a context file in the working directory, `.agents/` or `.claude/`: `product-marketing.md` (marketingskills convention), `product-marketing-context.md` (older name) or `brand-context.md` (marketing-os convention). They hold the same thing: product, ICP, positioning, proof, voice, constraints. Read whichever exists; never ask for what it already answers.

If none exists: proceed, say the output is un-contextualised, and offer to create `.agents/product-marketing.md` with `references/playbooks/product-marketing/GUIDE.md` (auto-draft from the codebase or site first, then fill gaps). `references/core/brand-context.template.md` is the short alternative.

## Routing

Core module first; playbooks for depth or for anything the core lacks.

| The user wants to... | Core module | Playbooks for depth |
|---|---|---|
| Audit, score or roast a site, landing page or funnel; "why isn't this converting" | `core/audit.md` + `audit-rubric.md` | `cro`, `signup`, `popups`, `onboarding`, `paywalls` |
| Get cited by ChatGPT, Perplexity, AI Overviews; GEO, AEO, llms.txt | `core/geo.md` + `geo-engines.md` | `ai-seo`, `schema`, `link-building` |
| Write or rewrite copy; "make this punchier"; "sounds AI-written" | `core/copy.md` + `copy-frameworks.md` + `slop-patterns.md` | `copywriting`, `copy-editing`, `marketing-psychology` |
| Ad hooks, thumbstop, hook batches | `core/hooks.md` | `ad-creative`, `video` |
| Paid ads: CPM up, ROAS down, fatigue, what to test | `core/paid-ads.md` + `ads-diagnostics.md` | `ads`, `ad-creative`, `conversion-tracking` |
| Email sequences, subject lines, deliverability | `core/email.md` | `emails`, `cold-email`, `sms` |
| LinkedIn, X and other organic social | `core/social.md` | `social`, `community-marketing`, `influencer-marketing` |
| Launch a product, feature or Product Hunt run | `core/launch.md` | `launch`, `directory-submissions`, `public-relations` |
| Positioning, category, offer, pricing strategy | `core/positioning.md` | `product-marketing`, `offers`, `pricing`, `paywalls` |
| Competitor teardown | `core/competitive.md` | `competitor-profiling`, `reverse-engineer-marketing`, `competitors` (vs and alternative pages) |
| App Store and Google Play | `core/app-store.md` + `store-specs.md` | `aso` |
| Read data honestly, design a test, "did this work?" | `core/analytics.md` | `ab-testing`, `analytics`, `attribution`, `conversion-tracking` |

**Playbook-only topics** (no core module; open the playbook directly):

| Area | Playbooks |
|---|---|
| SEO and site structure | `seo-audit`, `programmatic-seo`, `site-architecture`, `schema`, `link-building`, `content-strategy` |
| Growth programmes | `referrals`, `lead-magnets`, `free-tools`, `co-marketing`, `events`, `churn-prevention` |
| Sales side | `prospecting`, `cold-email`, `sales-enablement`, `revops` |
| Research | `customer-research`, `competitor-profiling`, `reverse-engineer-marketing` |
| Planning and ideas | `marketing-plan`, `marketing-ideas`, `marketing-loops`, `marketing-council` (expert lenses) |
| Media production | `image`, `video` |

Paths: core modules are `references/core/<file>`; playbooks are `references/playbooks/<name>/GUIDE.md`. When a playbook links to another playbook, its link already points to `../<name>/GUIDE.md`.

Multi-part requests chain modules and carry evidence forward rather than re-researching: audit, then copy; audit, then GEO; paid-ads, then hooks, then copy; competitive, then hooks, then positioning; positioning, then copy, then launch.

## Where the two sources overlap: the ruling

| Topic | Core says | Playbook adds | Ruling |
|---|---|---|---|
| Audits | Weighted 0-100 across six dimensions, report to file | CRO's page-by-page checklists | Core scoring and report skeleton; playbook checklists feed the findings |
| Copy | Generate wide, panel-score, de-slop | Page-specific frameworks, editing modes | Core process; playbooks for page type and edit mode. De-slop prose once before delivering it (see Output standards) |
| Context file | `brand-context.md` | `.agents/product-marketing.md` | Read either; create the playbook format |
| AI search | GEO workflow with per-engine behaviour | AI-SEO content patterns, schema | Core workflow; playbooks for implementation |
| Ads | Fatigue diagnosis, concept coverage, hook engine | Platform setup, budget, creative volume | Core for diagnosis and hooks; playbooks for platform mechanics |

## Honesty spine (every task)

- **Scores are heuristics** from marketing judgement, not measured performance. Say so in every report.
- **Never invent proof.** No fabricated statistics, testimonials, customer names or case studies, not even as placeholders. Write `[NEED: figure]` and flag it.
- **No winners on small samples.** Say the result is directional and what volume would settle it (`core/analytics.md`, `playbooks/ab-testing`).
- **Do not anchor** on the user's scores or conclusions; form an independent read first, then compare.
- **Say when the problem is not the deliverable.** If the offer or positioning is weak, better copy will not fix it.
- **Verify anything time-sensitive** (platform rules, character limits, engine behaviour, crawler user agents, pricing of tools) with a search before shipping it.
- **Never handle credentials or touch live campaigns or accounts.** Diagnose and prescribe; the person executes in the platform.

## Output standards

Reports follow this skeleton and are written to a file people can forward (a doc artifact where available, otherwise `[module]-[subject]-[date].md`):

```
# [Deliverable]: [subject]
[date] · Score: XX/100 (where applicable) · Basis: [what you had access to]

## The one thing
## Scorecard / Findings
## Do these first   (3-5 items, fix written out, effort S/M/L, confidence H/M/L)
## What's already working
## What I couldn't determine
```

Copy deliverables lead with the copy, reasoning after: recommended option first, scored runners-up, then the single sharpest test contrast. De-slop outgoing prose once: with the `unslop-writing` skill if it is available, otherwise with `core/slop-patterns.md`.

## Fan-out

When subagents are available and the task has independent parts, parallelise: one per audit dimension, per GEO question, per competitor, per copy angle family, per ad concept cluster. Give each its exact reference slice and output schema; never delegate the final synthesis. Without subagents, work the parts in order.

## Handoffs

- Visual design of a page (layout, type, colour, motion, accessibility): `design-build` to make it, `design-review` to audit it. Marketing-suite owns the message, offer and conversion logic.
- A rewritten prompt for a design tool: `design-brief`.

Some playbooks mention companion assets, scripts or tool integrations that are not bundled here (conversion-tracking recipes, the reverse-engineer teardown script, the `tools/` registry); their links point to the upstream repo.
