# link-building: reference files

Merged from `skills/link-building/references/` in coreyhaines31/marketingskills (MIT). Each file starts at its anchor.


<a id="prospecting-and-outreach"></a>

## Prospecting and Outreach

How to build a prospect list, qualify it, write outreach people answer, and track it so nobody gets pitched twice.

### Building the List

Start from the target page and work outward:

1. **Competitor link gap.** Pull referring domains for the three to five pages that outrank the target page. Domains that link to two or more competitors but not to you are the warmest prospects (Ahrefs Link Intersect, Semrush Backlink Gap, or a DataForSEO backlinks comparison).
2. **AI-cited pages.** Run the target prompts and record the third-party pages engines cite. Add every one that discusses the category.
3. **Tactic searches.** Unlinked mentions, resource pages, broken links, and "best X" lists, using the searches in [tactics.md](#tactics).
4. **Relationships.** Partners, integrations, customers, vendors, and event organizers.

Deduplicate by domain and keep the specific page with each domain, because outreach is about a page.

### Qualifying

Score each prospect before writing. Drop anything that fails the first two.

| Check | Pass | Fail |
|---|---|---|
| **Relevance** | Readers could plausibly need the product, or the page covers the category | Unrelated topic, whatever its domain rating |
| **Legitimacy** | Real organic traffic, named authors, editorial standards | Outbound links mostly unrelated commercial anchors, "write for us" on every topic, link prices listed |
| **AI citation** | Engines cite this page for the target prompts | Not cited (doesn't fail, just scores lower) |
| **Value to the target page** | A link here would reach a page that needs authority | Would only link the homepage |
| **Reachability** | A named person owns the page | Only a generic form |

Domain rating and similar scores are third-party estimates. Use them to sort, never as the qualifying test.

### Writing Outreach

Rules that apply to every tactic:

- **Lead with their page.** Name the page and what you noticed on it. If you can't name something specific, the prospect isn't qualified yet.
- **One ask.** Pick one: a link, an update, or an evaluation.
- **Make it easy.** Give the exact URL and, for a fix, the exact location on their page.
- **Offer something real** when you have it: a data point for their article, a fixed broken link, an expert quote, a free account to evaluate. Don't offer money for a link in a cold pitch. Paid placements are a separate route, with their own checks in [risk-policy.md](#risk-policy).
- **Keep it under 100 words.** Editors skim.
- **One follow-up**, about a week later. Then stop. See **cold-email** for sending limits, deliverability, and opt-out handling.

#### Unlinked mention

```
Subject: Thanks for including [brand] in [article title]

Hi [name],

Thanks for mentioning [brand] in "[article title]". The line about [specific detail] was spot on.

Would you link the mention to [specific URL]? It covers [what the reader gets there], which fits that section.

[sender name]
```

#### Broken link

```
Subject: Broken link on [page title]

Hi [name],

The link to [dead resource name] in your "[page title]" section on [their page] returns a 404.

If you want a replacement, our [asset name] covers the same [topic], updated for [year]: [URL]. Either way, wanted you to know.

[sender name]
```

#### "Best X" evaluation

```
Subject: [product] for your [list title]

Hi [name],

Your "[list title]" is one of the guides people use to choose a [category] tool. We're [product], built for [specific audience and use case].

If you update it, I can send a free account, pricing, and screenshots so you can judge it yourself.

[sender name]
```

#### Resource page

```
Subject: A resource for your [page title] page

Hi [name],

Your [page title] page lists [type of resources] for [audience]. Our [asset name] ([URL]) is a free [what it is] that [what it does for that audience].

If it fits the list, I'd be glad to see it there.

[sender name]
```

Rewrite each draft for the specific page. Templates sent unchanged read as templates.

### Tracking

Keep one sheet so nobody is contacted twice and results can be measured:

| Column | What goes in it |
|---|---|
| Domain and page | The exact URL |
| Tactic | Mention, broken link, list, resource, partner, guest |
| Target page | Which of your pages the link should go to |
| AI-cited? | Yes or no, and for which prompt |
| Contact | Name, role, how found |
| Status | Qualified, drafted, approved, sent, followed up, replied, placed, declined |
| Dates | Sent, followed up, placed |
| Result | Link (followed, nofollow, sponsored), mention only, or none |

The **marketing-loops** backlink-prospecting loop reads this sheet as its state, so a weekly run can skip anyone already contacted.

---


<a id="risk-policy"></a>

## Risk Policy

What Google treats as link spam, how to check a site before paying for a placement, how to judge a link vendor, and what to do if the profile already has problems. Policy checked against Google Search Central's spam policies, last updated 2026-08-28. Re-check before advising on a borderline case.

### What Google Says

Google defines link spam as creating links "primarily for the purpose of manipulating search rankings." Named examples include:

- Buying or selling links that pass ranking credit, including exchanging goods or services for links and sending a product in exchange for a post with a link
- Excessive link exchanges, and partner pages made only for cross-linking
- Automated programs or services that create links
- Text ads or text links that don't block ranking credit
- Advertorials or native ads with paid links that pass ranking credit
- Links with optimized anchor text in articles, guest posts, or press releases distributed on other sites

Google also says buying and selling links is a normal part of advertising and sponsorship, and that it's not a violation as long as the links carry `rel="sponsored"` or `rel="nofollow"`. Use `rel="ugc"` for user-generated content such as comments and forum posts.

Separately, the **site reputation abuse** policy covers third-party content placed on a strong site mainly to borrow its ranking signals. Paying for an article on a big publisher's "partner content" section to rank a commercial page falls here.

### Paid Placements

Paying for visibility is legitimate. The rule is about ranking credit and disclosure.

| Placement | Inside Google's policy? | What to tell the user |
|---|---|---|
| Sponsored listing in a directory or "best X" list | Yes | Needs a `sponsored` or `nofollow` link and a visible disclosure |
| Newsletter or podcast sponsorship | Yes | Disclose it as sponsored; links in email don't pass ranking credit anyway |
| Free product sent for review | Yes | The reviewer qualifies the link and discloses the relationship (FTC endorsement rules apply in the US) |
| Paid guest post with a followed link | No | Google names it as link spam. The user decides; run the site checks below |
| Paid insertion into an existing article ("niche edit," contextual link) | No | Same. Also check that the sentence reads naturally and the page is on topic |
| Rented link, paid monthly | No | Same. The link disappears when the payment stops, so any effect is temporary |
| Sitewide or footer link package | No | The easiest paid pattern to detect. Higher risk than single placements |
| Private blog network links | No | Don't use |

A sponsored placement can still be worth buying for referral traffic and AI visibility. AI engines read the page whether or not the link passes ranking credit. Judge it on audience and citation value, and never promise the user an SEO lift from it.

### If the User Decides to Buy Followed Links

State the rule and the risk once: a paid followed link is outside Google's policy, Google may ignore it, and a large or obvious pattern can bring a manual action. Then help the user buy carefully. On a marketplace every publisher is a separate site, so run these checks on each site, not on the marketplace as a whole.

1. **Topic fit.** The site and the page cover the user's subject. An off-topic link is the clearest sign of a purchase.
2. **Real traffic.** Organic traffic that is steady or growing in a third-party estimate. Flat or falling traffic on a site that publishes daily suggests the articles are the product.
3. **Outbound links.** Read a few recent posts. Links to unrelated casinos, loans, or supplements mean the site sells to everyone.
4. **The page itself.** For an insertion, the page is indexed, gets visits, and the new sentence fits what's already there.
5. **Anchor text.** Branded or plain-language anchors. Exact-match keyword anchors are the pattern Google names.
6. **Volume and pace.** A few relevant placements over time. Dozens in a week from similar sites form a pattern.
7. **A record.** Log the URL, price, date, and link attribute for every placement, so links can be qualified or removed later.

Measure the result on the target page's rankings and traffic, not on the number of links bought.

### Vetting a Link Vendor

When the user asks whether a link building agency or marketplace is safe, check:

1. **Do they sell "do-follow" links at a price per link or by domain rating?** That's selling ranking credit. Say so: the links are outside Google's policy, and the user decides whether to accept that.
2. **Can they show the placements?** Real outreach produces pages on sites with their own audience and named authors. A list of sites that publish anything for a fee is a network.
3. **Do the sites sell to everyone?** Look for a "write for us" page on every topic, outbound links to unrelated casinos, loans, or supplements, and traffic that's flat or falling.
4. **Is the anchor text yours to choose?** Vendors who let you pick exact-match anchors on guest posts are offering the pattern Google names.
5. **What do they report?** Link counts and domain rating alone, with no rankings or traffic, means the links are the product.

Agencies that sell the work (content, digital PR, outreach on your behalf, and placements they can't guarantee) stay inside the policy.

### If the Profile Already Has Problems

- **Manual action in Search Console:** read the notice under Security & Manual Actions. Remove or qualify the links you control or paid for, document what you couldn't remove, then file a reconsideration request that explains what happened and what changed.
- **No manual action, but a history of bought links:** stop buying, ask for removal or a `sponsored` attribute where you have a contact, and focus on earning links. Google says it ignores most spammy links algorithmically.
- **Disavow:** Google recommends the disavow tool only when there's a manual action, or a large number of paid or spammy links you created that are likely to cause one. Don't disavow links just because a tool scores them as "toxic." A disavow of good links can hurt.
- **Negative SEO worries:** random spammy links pointing at a site are common and usually ignored. Watch for a manual action instead of reacting to every one.

### Disclosure Inside This Repo's Guidance

When a recommendation involves paying a site, a creator, or a vendor, say so plainly and name the requirement (link attribute and audience disclosure). Recommend more than one option, and say when a vendor has a commercial relationship with the person recommending it.

---


<a id="tactics"></a>

## Link Building Tactics

Playbooks for each tactic in the SKILL.md table: how to find targets, what to send, and what to watch for. Outreach templates are in [prospecting-and-outreach.md](#prospecting-and-outreach).

### Contents
- Unlinked mention reclamation
- Partner, integration, customer, and vendor pages
- Moved, broken, and redirected links
- "Best X" list inclusion
- Resource and tools pages
- Broken link replacement
- Expert contributions and guest articles
- Handoffs: PR, podcasts, directories, reviews, communities

---

### Unlinked Mention Reclamation

Sites that already name your brand, product, founder, or data without linking. The writer has already decided you're relevant, so the ask is small.

**Find them:**
- Search for the brand in quotes, minus your own domain: `"brand name" -site:yourdomain.com`
- Repeat for the product names, the founder's name, and the titles of your data studies
- Use a mention monitor or the mentions report in Ahrefs or Semrush, filtered to pages that don't link to you
- Run the user's AI prompts and check whether the third-party pages engines cite mention you without a link

**Qualify:** skip forum posts, scraped copies, and pages that mention you negatively (those need a response decision before any outreach).

**Ask:** one line thanking them for the mention, the exact sentence that mentions you, and the URL that would help their reader most. That's often a specific page rather than the homepage.

Mentions on AI-cited pages count even if the writer declines to add a link. Log them as wins for AI visibility.

### Partner, Integration, Customer, and Vendor Pages

The most relevant links you can get, and the easiest, because there's a business relationship already.

- **Integration partners:** most have an integrations directory or marketplace listing. Ask for the listing, a partner page, and a mention in their docs where the integration is set up.
- **Technology vendors:** many tools feature customers in case studies or "built with" pages. Offer a case study.
- **Customers:** customers who publish their stack, or write about how they work, may link to you. Ask the happy ones, and only ask once.
- **Agencies and consultants** who implement the product often keep a tools or partners page.
- **Events you sponsor or speak at** list sponsors and speakers. Check that the link goes to a useful page.

Reciprocal links between real partners are normal. A partner page built only to swap links isn't (see [risk-policy.md](#risk-policy)).

### Moved, Broken, and Redirected Links

Links you already earned but are losing.

1. Export your backlinks and filter to target URLs that return 404 or redirect chains.
2. Redirect each dead URL (301) to the closest live equivalent. This recovers most of the value without outreach.
3. For high-value links pointing at redirects, ask the site to update the URL directly.
4. After any site migration or URL change, rerun this check. Migrations lose more links than most outreach campaigns earn.

### "Best X" List Inclusion

The listicles and comparison articles that rank for "best [category]" queries, and that AI engines cite when asked the same question. For AI shortlists, these are the most valuable pages in the category.

**Find them:**
- Search the category's "best X," "top X," "X alternatives," and "X vs Y" queries, plus variants by use case and audience ("best X for agencies")
- Run the same questions through ChatGPT, Perplexity, Gemini, and AI Overviews and record which articles get cited
- Check which lists name two or more of your competitors but not you

**Qualify:** prefer lists that are updated, rank or get cited, and evaluate products with some evidence. A list that sells every slot is advertising; any placement there needs a `sponsored` link and a disclosure.

**Ask:** offer what the writer needs to evaluate you honestly: a short product summary, who it's best for, pricing, a free account or demo, and screenshots. Don't ask to be ranked first. Lists that rank the category leader first and explain where alternatives win tend to be the ones engines trust.

**Watch for:** writers who want payment for inclusion. Paying is allowed only with a qualifying link attribute and a disclosure; decide whether the placement is worth it for referral traffic and AI visibility alone.

### Resource and Tools Pages

Curated pages that list tools, guides, or templates in a niche: university resource pages, association member resources, "tools we use" pages, and curated GitHub "awesome" lists.

**Find them:** `"[topic]" inurl:resources`, `"[topic]" "useful links"`, `"[topic]" intitle:tools`, `awesome-[topic]` on GitHub.

**Ask:** point to the one asset that fits the list. Product homepages rarely belong on resource pages; free tools, templates, and guides do.

### Broken Link Replacement

A dead link on someone else's page that your asset could replace.

1. Find pages in your niche with outbound links to 404s. Ahrefs and Semrush both report broken outbound links on a domain; the Wayback Machine shows what the dead page contained.
2. Pick dead resources that many pages linked to. One dead study with 50 linking pages is 50 prospects.
3. Make sure your replacement covers what the dead page did. If it doesn't, build it first or skip it.
4. Tell the site owner which link is broken and where (they get a fix), then offer your page as one replacement.

### Expert Contributions and Guest Articles

Writing for editorial sites your buyers read. The point is reach and credibility with that audience; the link is a side effect.

- Pitch topics where the author has real expertise and the site has a gap.
- Write for sites with editorial standards, where an editor reviews submissions. Skip sites with a "write for us" page that accepts anything on any topic, and anyone selling guest-post slots.
- Use a branded or plain-language link in the author bio and at most one contextual link where it helps the reader. Keyword-rich anchors in guest posts are a named example of link spam.
- Expert quote requests and roundup contributions are lighter-weight versions of the same tactic; see **public-relations** for journalist request platforms.

### Handoffs

These tactics have their own skills. Use them, then count the results here.

| Tactic | Skill | What it adds for links and citations |
|---|---|---|
| Data-led digital PR, newsjacking, journalist requests | **public-relations** | Editorial links from news and trade press; the highest ceiling and the most effort |
| Podcast guesting | **public-relations** | Show-notes links, and transcripts that AI engines can retrieve |
| Startup, SaaS, AI, and MCP directories | **directory-submissions** | A foundation of relevant links and discovery |
| G2, Capterra, and other review platforms | **referrals** | Review pages that AI engines cite for shortlists |
| Reddit, Slack, Discord, and forums | **community-marketing** | Mentions in threads engines retrieve. Participate as yourself and disclose your affiliation; planted posts and sockpuppet accounts break platform rules and get removed |
| Co-authored content and partner campaigns | **co-marketing** | Links from partners' audiences, with relevant reciprocal linking |

---
