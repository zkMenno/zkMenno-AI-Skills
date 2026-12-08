# launch: reference files

Merged from `skills/launch/references/` in coreyhaines31/marketingskills (MIT). Each file starts at its anchor.


<a id="launch-week"></a>

## Launch Week and Launch Day

### Launch-Week Format

Use a launch week when several ready improvements serve one clear audience and story. One useful release can have one launch day; do not stretch it into five thin announcements or delay a needed fix for a marketing calendar.

The pattern is inspired by [Supabase's launch process](https://supabase.com/blog/supabase-how-we-launch) and its [shared launch-week hub](https://supabase.com/blog/launch-week-5-community-day): coordinated daily drops lead back to one place. Their process is an example to adapt, not a forecast of launch results.

#### Build one hub

Give the week a stable URL with the theme, dated schedule and time zone, current availability, links to each live announcement/demo/docs page, and one next action for the intended buyer. Clearly label beta, waitlist, limited rollout, and generally available releases. Do not present an unshipped feature as usable today.

Link daily posts, emails, partner mentions, and demos back to this hub. Update it as each drop goes live; preserve the recap and working links after the week ends. Use consistent campaign tags and define the conversion event before the first post.

#### Plan themed daily drops

This is an illustrative five-day shape, not a required cadence:

| Day | Theme | Evidence and next action |
|-----|-------|--------------------------|
| 1 | The main customer problem and core release | Working demo; try the primary workflow |
| 2 | A deeper workflow | Walkthrough and docs; complete the next useful task |
| 3 | Integration or ecosystem improvement | Real setup instructions; connect or test it |
| 4 | Customer use or practical proof | Permissioned example; reproduce the result |
| 5 | Recap, questions, and next steps | All shipped links; choose the relevant starting point |

For each drop, name an owner and backup, readiness evidence, public asset, channel drafts, support window, and stop condition. Adjust the schedule to what is actually ready. Choose a single announcement or fewer days when that gives the audience a clearer story.

### Launch-Day Checklist

Run this for the main launch and each daily drop. A checked box needs evidence and an owner; an unknown critical path is a go/no-go decision, not an assumed pass.

#### Before announcing

- [ ] **Product and links:** verify the promised workflow, signup, checkout where applicable, docs, pricing, and mobile experience. State eligibility, rollout limits, and known restrictions in the announcement.
- [ ] **Status:** confirm the status-page URL works, someone can update it, and the team can observe errors and the launch's critical user actions. Test the escalation route and name the incident owner.
- [ ] **Support coverage:** assign primary and backup responders with time zones, staffed hours, inbox/community access, FAQs, and a handoff plan. Say when users should expect a response.
- [ ] **Recovery:** engineering confirms a tested rollback or recovery path, the last known good release, and who can act. Check migration/data compatibility rather than assuming a code rollback reverses database changes. Agree on the error or business-impact conditions that stop the rollout.
- [ ] **Social-proof queue:** prepare approved customer quotes, demos, case links, and replies to likely questions. Keep source, permission, attribution, and verified metrics with each asset. Mark drafts as drafts; do not fabricate praise, imply permission, or reveal private customer details.
- [ ] **Publishing:** review scheduled posts/emails, ownership, time zones, tracking links, and the ability to pause the queue. Confirm authorization for each public channel and any spend; a checklist does not authorize publication.

#### During the launch

- [ ] Check that the release and hub are live before the corresponding announcement goes out.
- [ ] Watch errors, critical funnel events, support volume, and public questions; compare with a pre-launch baseline.
- [ ] If the stop condition is met, pause the next drop and queued promotion, route recovery to its owner, and publish accurate status through the approved incident process.
- [ ] Use the approved proof queue to answer relevant questions. Keep answers tied to what is available and record repeated confusion for the docs or product owner.

#### Close the day

- [ ] Hand off open incidents and support threads with an owner and next update time. Check tomorrow's readiness before leaving its promotion scheduled.
- [ ] Update the hub and docs for actual availability, known issues, and working links.
- [ ] Record qualified signups, activation, sales or pipeline, and feedback by source alongside reach. Treat recent revenue/retention cohorts as pending until their observation windows end.

---


<a id="shipped-changes"></a>

## From Shipped Code to Marketing

Most product updates never get marketed because nobody translates them. The engineers wrote the PR description for each other, and by the time marketing hears about it, the moment has passed. An agent with access to the repo can close that gap every week: read what shipped, decide what's worth telling, and draft it in customer language.

### Inputs

For the chosen window (usually the last week, or since the last release tag):
- **Merged PRs** with titles, descriptions, and linked issues. These explain *why* better than commits do.
- **Commit log** for anything merged without a PR: `git log --since="1 week ago" --no-merges --pretty=format:"%h %s (%an, %ar)"`
- **Changed files**, read wherever a title doesn't make the user-facing effect clear.
- **Release notes or tags**, if the team already writes them.
- **Feature flags**: what's actually live for customers versus merged behind a flag.

Only market what customers can use today. Anything behind a flag, in internal beta, or not yet deployed waits.

### Translate before you write

Engineering changes are described by what changed in the code. Customers care about what changed for them. For each change, write one line: **"You can now ___"** or **"___ no longer ___."** If you can't fill that in, the change is invisible to customers. Refactors, dependency bumps, CI, and test changes go in no marketing output at all.

Then group the visible changes with the tiers in the Ongoing Launch Strategy section of `SKILL.md`:

| Tier | Typical changes | Output |
|------|-----------------|--------|
| **Major** | New capability, new plan, big workflow change | Changelog + blog post + email + social + in-app |
| **Medium** | New integration, notable UX improvement, performance gain customers can feel | Changelog + targeted email or in-app + one social post |
| **Minor** | Fixes, polish, small additions | Changelog only, batched |

Several medium changes that share a theme ("five improvements to reporting") can be bundled into one major-tier story.

### Ground every claim in the change

- State what the change does, not what it might do for someone. "Exports now include custom fields," not "unlock deeper insights."
- Use numbers only if they come from the change itself (a benchmark in the PR, a measured speedup). Never invent customer results, adoption, or impact.
- If a PR says the change is partial ("phase 1," "first step toward"), the announcement says so too.
- Credit the user who asked for it, where the team does that and the user agreed.

### Watch for marketing that just became wrong

Every shipped change can also make an existing claim false: a new limit, a renamed plan, a removed integration, a price change. Check the site, docs, comparison pages, and ads for statements the change contradicts. On a schedule, this is the claim-drift loop in `marketing-loops`.

New capabilities also open new search demand. A new integration can deserve its own page ("[Product] + [Tool] integration"), and a new feature can answer queries or comparisons the product couldn't win before. Add those to the content backlog (see `content-strategy` and `competitors`).

### Weekly digest format

```markdown
### Shipped: [date range]

#### For customers
- **[Major]** [You can now ...] (PR #123)
- **[Medium]** [You can now ...] (PR #130)
- **[Minor]** [Fixed ...] (PR #131, #134)

#### Changelog entry
### [version or date]
#### Added
- [Customer-facing description]
#### Changed
- [...]
#### Fixed
- [...]

#### Drafts
- Blog post: [working title], [angle], [who it's for]
- Email: [subject line options] → [segment]
- Social: [one post per major or medium change, built on its single most useful detail]
- In-app: [message + where it appears]

#### Pages to update
- [Page]: [statement that's now wrong or incomplete]

#### New content opportunities
- [Query or comparison the change makes winnable]
```

Use Keep a Changelog headings (Added, Changed, Deprecated, Removed, Fixed, Security) so the changelog stays scannable over time.

### Writing the drafts

- **Changelog:** one line per change, written for a customer and in past or present tense. Link docs for anything non-obvious.
- **Blog post (major only):** the problem the customer had, what changed, how to use it (with screenshots), and who it's for. The `copywriting` skill covers structure; its AI-tell rules apply.
- **Email:** lead with the change for that segment; one call to action that takes them to the feature. See `emails`.
- **Social:** one concrete detail per post, with a screenshot or 10-second clip of the feature doing it. See `social`.

Drafts are staged for a human to review and send. Nothing in this workflow publishes on its own.

---


<a id="site-launch-qa"></a>

## Site Launch QA

The checks to run before and right after a website goes live: a new site, a redesign, a platform migration, or a big new section. Product launches fail quietly when the site underneath them breaks, and most of these failures are invisible from the homepage.

Run it in three passes: before the switch, at the switch, and in the first two weeks after.

### Before the switch

**Content and links**
- [ ] Every page in the plan exists, with final copy (no lorem ipsum, "TBD," or test prices)
- [ ] Crawl the staging site for broken internal links and missing images
- [ ] Legal pages (privacy, terms, cookie policy) are present and current
- [ ] Contact details, pricing, and plan names match what sales and support say

**Forms and conversions**
- [ ] Submit every form with a test entry and confirm it reaches the inbox, CRM, or tool it should
- [ ] Confirmation messages and redirects work, and spam protection doesn't block real submissions
- [ ] Conversion tracking fires on the confirmed submission, not the button click (the `conversion-tracking` skill covers the setup and the test)
- [ ] Analytics is installed once, on every page, with internal traffic filtered
- [ ] Consent banner works and tags respect it

**SEO**
- [ ] Every page has a unique title, meta description, and one H1
- [ ] Canonical tags point to the production domain, not staging
- [ ] Staging is `noindex` or password-protected, and production is **not** (the most common launch-day SEO failure is shipping the staging `noindex`)
- [ ] `robots.txt` allows the pages you want indexed; the XML sitemap lists production URLs
- [ ] Structured data validates (Rich Results Test for Google features, Schema Markup Validator for everything else)
- [ ] For a migration: the redirect map is loaded and tested on a sample of old URLs (see the `site-architecture` skill's platforms and migration reference)

**Performance and access**
- [ ] Core Web Vitals are acceptable on the key templates, on mobile
- [ ] Pages work on mobile, in Safari, and inside in-app browsers (LinkedIn, Instagram, Facebook)
- [ ] Images have alt text; forms have labels; keyboard navigation works
- [ ] Open Graph images and titles render correctly when the URL is shared

**Rollback**
- [ ] You know how to roll back on this platform, and someone has done it once. Examples: Vercel and Netlify promote a previous deployment; Webflow restores a site backup; WordPress restores from a backup plugin or host snapshot; Ploy ◆ promotes a previous deploy from its Deploys screen (its CLI always publishes to production, with no staging target, so preview before publishing).
- [ ] DNS TTL lowered a day ahead if the switch involves DNS changes

◆ marks a [Verified Partner](https://github.com/coreyhaines31/marketingskills/blob/main/tools/REGISTRY.md#verified-partners) of this repository: disclosure, not endorsement.

### At the switch

- [ ] Deploy redirects at the same moment as the new site
- [ ] Confirm HTTPS works on every hostname (`www` and apex) and one redirects to the other
- [ ] Load the top 10 pages by traffic and check content, title, canonical, and a 200 status
- [ ] Submit one real form and confirm it arrives everywhere it should
- [ ] Submit the sitemap in Search Console and Bing Webmaster Tools
- [ ] Re-check that production isn't `noindex`

### The first two weeks

- [ ] Search Console: watch coverage and 404s daily for the first week, then weekly; fix missing redirects as they show up
- [ ] Compare traffic and conversions to the same period before, page by page, not just in total
- [ ] Confirm conversions are arriving in each ad platform at the expected rate
- [ ] Fix internal links that still point at redirected URLs
- [ ] Collect the bugs the team and customers report, and decide what's urgent

---
