# reverse-engineer-marketing: reference files

Merged from `skills/reverse-engineer-marketing/references/` in coreyhaines31/marketingskills (MIT). Each file starts at its anchor.


<a id="content-teardown"></a>

## Content Teardown, Channel by Channel

Stage 6 in full: how to work out what a company's best posts have in common, and turn that into formulas the user can reuse. This covers what the company publishes. What others say about it belongs to stage 2's social and creators row.

### Contents
- Sampling
- Splitting into thirds
- Reading the images
- Channel checklists
- Write-up
- Contact sheets

---

### Sampling

- **Handles:** only accounts linked from the target's site, or whose bio links back to it. Founders' personal accounts count when the site or press links them.
- **Window:** up to 100 posts from the last 180 days per channel. Save them to `teardowns/<target>/<channel>/posts.csv` with the pull date.
- **Settle time:** skip posts younger than 10 days. Their numbers are still moving.
- **Source:** ScrapeCreators or Apify social actors (see [data-sources.md](#data-sources)). LinkedIn is read by hand.

| Channel | Score each post by |
|---|---|
| YouTube | Views (score long-form and Shorts separately) |
| TikTok | Views, with saves and shares as a tiebreak |
| Instagram | Likes + comments (views for reels when available) |
| X | Views |
| LinkedIn | Reactions + comments |
| Reddit | Score |

### Splitting into Thirds

With code, rank posts within one channel and split them into thirds. Compare the top third with the bottom third, and leave the middle out, since it blurs the contrast. Never compare scores across channels: a weak TikTok often outscores a strong LinkedIn post.

Fewer than 24 settled posts on a channel → list them with their numbers and call no pattern.

### Reading the Images

Download the thumbnail, cover, or first slide for every top-third post and for a matching number of bottom-third posts, all in one batch. TikTok and Instagram media links expire within hours. Open each file before describing it.

- What the image shows is **Observed**. Why it might work is **Inferred**.
- A file that didn't download is "not read". Never describe an image from its caption or title.

### Channel Checklists

#### YouTube
- **Title:** word count, a number or dollar figure, first person, a question, brackets or a tag, the promise
- **Thumbnail:** a face and its expression, text on it (word count), the product or the outcome, a split or before/after, the dominant color, the logo
- **Pairing:** does the thumbnail repeat the title or add a second idea?
- **Format:** Shorts vs long-form, length, series or one-offs

#### TikTok
- **Cover:** which frame, and its text
- **Opening:** the first line of the caption and the on-screen text in the first seconds
- **Format:** talking head, screen recording, slideshow, skit, green screen, duet or stitch
- **Sound:** trending or original
- Length, hashtag count, posting rhythm

#### Instagram
- **Mix:** reels vs carousels vs single images, and which wins
- **Cover or first slide:** headline size, word count, template
- **Carousels:** slide count, and what the final slide asks for
- **Caption:** the line shown before "more"
- **Grid:** recurring colors, type, frames, logo position

#### X
- **The first line**, shown before "Show more", and the total length
- **Thread or single post**
- **Media:** none, product screenshot, chart or metric card, video, meme
- **Account:** founder vs brand, and which performs better
- Whether the best posts share numbers (revenue, users, growth)

#### LinkedIn
- **The opening two lines**, shown before "see more"
- **Format:** text only, image, document carousel, video
- People vs product in the visuals
- Company page vs employee posts, and whether employee posts match the company's LinkedIn ads

#### Reddit
- **Title pattern:** question, story, "I built..."
- Subreddits, self vs link posts
- Whether the account says who it works for

### Write-Up

Per channel:

- **What the winners share:** three to five traits, each counted for both thirds ("7 of 10 top thumbnails show a face, 1 of 10 bottom ones"). The counts are Observed; the reason is Inferred.
- **House style:** what holds across every post: named colors with hex values read off the images, type, templates, logo placement, recurring series.
- **Formulas:** two or three fill-in templates behind the top titles, covers, or openings, with one real example each, e.g. "[Number] [audience] use [product] to [outcome]. Here's how."
- **What changed:** before vs after the inflection, where the dates allow.

For breaking down why one specific post spread, see the reverse-engineering framework in **social**.

### Contact Sheets

Per channel, one image with the top third in one row and the bottom-third sample in the row below, each labeled with its score and date. It's the fastest way for someone to check a claimed pattern. Build it from the downloaded files, for example with ffmpeg's `tile` filter, and link it in the write-up.

---


<a id="data-sources"></a>

## Data Sources for a Teardown

Where each stage's evidence comes from. The skill is tool-agnostic for search and traffic data: use whatever the user has, but keep one vendor per curve. Social posts come from ScrapeCreators or Apify. Free sources go first. Quote a paid call's cost before making it, and keep a running total against the cap.

**What a run costs.** Quick mode can stay at $0 if it uses only the bundled script and manual checks. A full teardown's paid calls (traffic history, keywords by URL, backlinks, ad and social pulls) should be quoted as a range before the first paid call, then tracked against the cap (default $5). Tell the user the expected paid-call count and a dollar range for this target before Stage 2. If the range would exceed the cap, switch to Quick or ask to raise it. The typical range is left blank until it is filled in from a measured run on a named site, with the actual vendor cost recorded. Do not guess a figure.

### Contents
- The bundled script
- Free sources
- Search, traffic, and backlinks
- AI mentions and citations
- Social posts and ad libraries
- Transcripts
- Browser and inbox for going inside
- The user's own data
- When a source fails

---

### The Bundled Script

`scripts/teardown.mjs` (Node 18+, no dependencies, no API keys) covers the free evidence:

| Command | What it returns |
|---|---|
| `site <domain>` | Every sitemap URL, grouped by page family, with locale prefixes folded in |
| `stack <domain> --months 24` | Ad pixels, analytics, testing, referral, and lifecycle scripts, with the first month each appears in Wayback's monthly captures |
| `history <url> --months 24` | Months a page's listed prices changed, with the archive link for each |
| `hero <url> --months 24` | Months the homepage headline, title, or meta description changed, with archive links |
| `sitemap-growth <domain> --months 24` | Sitemap size by month, and when each page family first appeared |
| `dns <domain>` | Mail tools (SPF, MX), domain verifications, and the platforms behind common marketing subdomains |
| `subdomains <domain>` | Subdomains from certificate logs with first-seen dates, preview and staging names filtered out |
| `ads <name> --domain <domain>` | Links to the Meta, Google, LinkedIn, and TikTok ad libraries for the company |
| `sc-ads <name> --domain <domain>` | Active Meta, Google, and TikTok ads through ScrapeCreators (needs `SCRAPECREATORS_API_KEY`; `--dry-run` shows the requests) |
| `detect <domain>` | Likely industry packs with the reasons (scripts, page text, schema types) |
| `shopify <domain>` | Public Shopify catalog: products with created dates, prices and sale flags, bestseller order, installed apps |
| `experiments <domain>` | Client-side testing tools, plus readable Optimizely and GrowthBook config names |
| `phones <url>` | Phone numbers in the page, call-tracking tools, and UTM test URLs for a browser check |
| `filings <company>` | SEC filings for public companies and Form D fundraise filings (needs a contact in `--ua` or `SEC_USER_AGENT`) |
| `cfpb <company>` | CFPB consumer complaints by month, with top products and issues |
| `fdic <bank>` | FDIC quarterly assets, deposits, and employee counts |
| `jobs <domain>` | Open roles from a public Greenhouse, Lever, or Ashby board: functions, marketing channels hired for, tools named, languages |
| `reviews <app> --domain <domain>` | App Store reviews: volume and rating by month, terms that skew to 1-2 star reviews, recent low reviews (`--from file.csv` for any other source) |
| `adoption --npm <pkg> --pypi <pkg> --github <owner/repo>` | Monthly npm and PyPI downloads and GitHub star history (stars need `GITHUB_TOKEN`) |
| `compare <domain> <domain> ... --you <domain>` | Several competitors side by side: what everyone does, what only one does, what the user lacks (Landscape mode) |
| `moves` | Lift per cluster of moves and leading channels (stage 7) |
| `diff` | Moves in a new log that weren't in the old one (Watch mode) |

Limits to state in the method notes:
- `stack` only sees scripts in the page source. Tags loaded through a tag manager or after a consent banner won't show, so a missing pixel isn't proof the channel wasn't used.
- `stack`'s first month is the first monthly capture with the script. If it equals the window's start month (`present_at_start`), the tool was already there.
- When a site blocks scripted fetches, `detect`, `experiments`, and `phones` read its latest Wayback capture instead and say so in `source`. The script doesn't disguise itself to get past a block.
- `history` reads prices from the HTML. Pages that render prices with JavaScript show up under `no_prices`. Open those captures by hand.

### Free Sources

| Source | Use it for |
|---|---|
| The target's site | Pricing, sign-up flow, docs, changelog dates, partner and affiliate pages, badges |
| Wayback Machine | When pages and page families first appeared: `web.archive.org/cdx/search/cdx?url=target.com/templates/*&output=json&collapse=urlkey` lists archived URLs with their dates |
| Ad libraries | Active ads, run dates, and landing pages (links from `ads`) |
| Google Trends | Relative brand interest by month, when no brand search volume is available |
| AI assistants | The stage 2 AI answer checks, run by hand |
| Search operators | `"made with target"`, `site:reddit.com "target"`, `site:target.com/compare` |
| Careers page and public job boards | Open roles for the hiring check (`jobs`) |
| App Store, npm, PyPI, and GitHub APIs | Reviews (`reviews`), downloads and stars (`adoption`) |

### Search, Traffic, and Backlinks

Use whichever of these the user already has. Pick one for the curve and keep it for the whole window, and for the user's own domain in stage 8.

| Source | Monthly history | Keywords by URL | Backlinks and anchors | Access |
|---|---|---|---|---|
| [DataForSEO](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/dataforseo.md) | Historical rank overview | Ranked keywords | Backlinks summary, anchors | Pay per call; CLI in the repo |
| [Semrush](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/semrush.md) | Organic traffic history | Organic positions | Backlinks, anchors | Subscription; MCP |
| [Ahrefs](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/ahrefs.md) | Organic traffic history | Organic keywords | Referring domains, anchors | Subscription; MCP |
| [Similarweb](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/similarweb.md) | Visits and traffic sources by month | Top keywords | - | Subscription |
| [RankParse](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/rankparse.md) | - | - | Backlinks, tech stack | Pay per call |

For tech stack beyond the page source, [TheirStack](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/theirstack.md) infers tools from job posts and also covers the hiring check. For news, funding, and mentions, [Exa](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/exa.md) searches the web by meaning. Multi-provider data gateways (one key, many vendors, billed per call) are listed in the [tools registry](https://github.com/coreyhaines31/marketingskills/blob/main/tools/REGISTRY.md).

### AI Mentions and Citations

Use the prompt tracker the user has connected. It gives share of voice and citations over time, which can go on the timeline next to traffic. Run the same prompt set for the target and the user.

| Option | Notes |
|---|---|
| Prompt trackers | Peec AI, Otterly, ZipTie, LLMrefs, Profound, Omnia, Ahrefs Brand Radar, Semrush. See the monitoring tools table in **ai-seo** |
| [Magister](https://magistermarketing.com?ref=marketingskills) | Runs AI visibility checks and citation reports across assistants from its connected workspace |
| Manual checks | The free fallback: ask three to five buyer questions in ChatGPT, Perplexity, Gemini, and Google AI Overviews; record the order brands are named and the pages cited |

*Disclosure: Magister is built by Corey Haines, who maintains this repository.*

### Social Posts and Ad Libraries

| Need | [ScrapeCreators](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/scrapecreators.md) | [Apify](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/apify.md) |
|---|---|---|
| YouTube videos and Shorts | `/v1/youtube/channel-videos`, `/v1/youtube/channel/shorts` | YouTube scraper actors |
| TikTok videos | `/v3/tiktok/profile/videos` | TikTok scraper actors |
| Instagram posts | `/v2/instagram/user/posts` | Instagram scraper actors |
| X posts | `/v1/twitter/user-tweets` | X scraper actors |
| Reddit mentions | `/v1/reddit/search` | Reddit scraper actors |
| Meta ads | `/v1/facebook/adLibrary/company/ads` | Meta Ad Library actors |
| Google ads | `/v1/google/company/ads` | Google Ads Transparency actors |
| TikTok ads | `/v1/tiktok/ad-library/search` | TikTok ad actors |
| LinkedIn posts and ads | Not used | Not used |

- **ScrapeCreators** is one key with one response style across platforms, which makes per-channel pulls quick. Billed in credits.
- **Apify** suits bulk pulls, scheduled runs, and platforms ScrapeCreators doesn't cover. Each actor has its own input and pricing; read its page first.
- **LinkedIn:** read the company page, employee posts, and the LinkedIn Ad Library by hand. This repo doesn't scrape LinkedIn.
- Media URLs expire. Download thumbnails and covers in the same run as the pull.
- The YouTube Data API (free with a key) and Reddit's public JSON are fine fallbacks when no paid source is set up.

### Transcripts

For stage 4 (team voices) and the podcast-ad search in stage 5:

| Source | Route |
|---|---|
| YouTube, TikTok, X video | ScrapeCreators transcript endpoints, or YouTube's own captions |
| Podcasts | The feed's `podcast:transcript` tag, the show's YouTube upload, or a podcast search API (Listen Notes, Podscan) if the user has a key; otherwise download the audio and transcribe it locally |

### Browser and Inbox for Going Inside

For stage 3, with the user's approval for each action:

| Need | Options |
|---|---|
| A browser the agent drives and screenshots | Claude in Chrome, agent-browser, [Browserbase](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/browserbase.md) |
| An inbox for the email sequence | A dedicated address or alias on the user's own domain |

### The User's Own Data

For stage 8:

| Source | What it adds |
|---|---|
| [Google Search Console](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/google-search-console.md) | Impressions and clicks by page family; whether the user has the target's winning families |
| [GA4](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/ga4.md), [PostHog](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/posthog.md), [Plausible](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/plausible.md) | Channel mix and signup conversion |
| [Google Ads](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/google-ads.md), [Meta Ads](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/meta-ads.md) | Which networks the user runs and what works there |
| The user's social accounts | The same content pull as stage 6, for a side-by-side |

Compare the user's real numbers only with each other. Against the target, use the same vendor's estimate for both domains.

### When a Source Fails

- **Blocked page:** try one other route (another fetcher, the Wayback copy). Still blocked → list it in the method notes and move on.
- **Endpoint error:** try one other source for the same job. Still failing → mark the item "unavailable". Never estimate it.
- **No history:** if a tool only returns current data, say the curve is unavailable before a date. Don't stitch in another vendor.

---


<a id="funnel-hack"></a>

## Funnel Hack

Funnel Hack mode in full: buy from the target the way a customer would, and map every step from the first ad to the last follow-up. It extends [go-inside.md](#go-inside), and all of its rules apply: the user approves each action, the user's real identity, and a dedicated inbox on the user's domain.

### Contents
- Before you buy
- Map the money path
- Find their tests
- Read their paid search
- Build the swipe file
- The funnel map deliverable

---

### Before You Buy

- **Set a budget with the user** before the first purchase: the total, the products, and whether to take upsells. Every purchase needs an explicit yes with the amount.
- **Buy to keep.** Refund only under the seller's published policy and for a real reason. Don't plan purchases around refunds.
- **Use the user's payment method and name.** No virtual cards in made-up names.
- **Don't exploit bugs.** If a checkout misprices something or a discount stacks by mistake, note it and don't use it.
- **Pick the entry point a real buyer would use:** an active ad (from `sc-ads` or the ad libraries), a lead magnet, or the homepage. Record which one, because funnels differ by entry.

### Map the Money Path

Screenshot and record each step in `teardowns/<target>/funnel/steps.csv`:

`step,url,screenshot,offer,price,anchor_price,cta,timer_or_scarcity,notes`

| Step | What to capture |
|---|---|
| **Ad** | Hook, offer, and the exact landing page with its UTM parameters |
| **Landing page** | Headline, offer stack, proof, guarantee, CTA, page speed |
| **Opt-in** | Fields, lead magnet, consent language, SMS opt-in |
| **Thank-you page** | The immediate next offer, often a low-price first purchase |
| **Checkout** | Order bump, payment options (Shop Pay, buy now pay later, PayPal), shipping threshold, subscribe-and-save, trust badges |
| **Upsells and downsells** | Each one-time offer after checkout: product, price, and what happens if you decline |
| **Confirmation** | Post-purchase offers, referral prompt, account creation |
| **Follow-up** | Every email and SMS for 30 days, logged as in go-inside.md |

Then run the side paths:

- **Abandoned cart:** add to cart, enter the email, leave. Log the emails and texts, their timing, and whether the discount grows with each one.
- **Abandoned opt-in:** start the quiz or opt-in and stop halfway, if the flow captures the email early.
- **Popups:** note what triggers each one (time, scroll, exit intent), the offer, and whether it changes on a second visit (hand to **popups**).
- **Webinar funnels:** registration page, confirmation, reminder sequence, the replay page, the minute the pitch starts, the offer, and the deadline.
- **Quiz funnels:** every question, the branches, each result page, and the offer each result gets.

#### Check the Urgency

Open each countdown timer, "only N left", and "offer ends tonight" message in two clean browser sessions, a few hours apart, and again after the stated deadline. Record exactly what you saw as Observed: "the timer restarted in a new session", "the count stayed at 7 for three days". Whether the scarcity is staged is Inferred: a count that never moves can mean no sales, and a restarting timer can be a disclosed per-visitor offer. Either way, don't copy urgency as if it's what converts, and remember that false scarcity runs into the FTC's rules on deceptive practices.

### Find Their Tests

- **`teardown.mjs experiments <domain>`** lists the client-side testing tools and, for Optimizely and GrowthBook, the readable names in their configs. Names like `pricing_annual_default_v3` or `checkout_bump_socks` hint at what they test, though a name in a config can be paused or finished.
- **Variant check:** load the landing page, pricing page, and checkout in three or four fresh sessions and compare. Different headlines, prices, or bumps suggest a live test or personalization, labeled Inferred. Screenshot each variant.
- **Dynamic text:** change `?keyword=`, `?utm_term=`, or `?q=` on an ad landing page and see if the headline changes to match.
- **Geo pricing:** if the browser tool supports country proxies, compare prices by country.

### Read Their Paid Search

Search results with ads, from a SERP API (DataForSEO, SerpApi) or by hand:

| Query | What it shows |
|---|---|
| Their brand name | Whether they protect it, and who bids on it |
| Your brand name | Whether they bid on you, and their ad copy against you |
| Other competitors' names | Who they treat as their rivals |
| Category terms ("best X", "X software", "X near me") | The ad copy and landing pages they pay for |
| "[their brand] alternative", "[their brand] pricing" | How they defend their own funnel |

Record the ad copy and landing page for each, dated. Hand conquesting findings to **ads** and **competitors**.

### Build the Swipe File

One file, `teardowns/<target>/funnel/swipe.md`, grouped by type, every item linked and dated:

- **Hooks:** first lines of ads, emails, and landing pages
- **Headlines and subheads**
- **Offer stacks:** bonuses, guarantees, payment plans, price anchors
- **Proof:** testimonial formats, numbers, logos, review widgets
- **CTAs and button copy**
- **Email subject lines** with their send day

Hand the swipe file to **offers**, **copywriting**, and **emails**. Copy the structure, never the words: their copy is protected.

### The Funnel Map Deliverable

`teardowns/<target>/funnel/map.md`:

1. **The diagram:** each step as a box with its price, in order, with branches for declines and abandons
2. **The offer stack table:** every product and offer, its price, its anchor, and where it appears
3. **The follow-up calendar:** day by day, email and SMS, with offers
4. **Tests seen:** tools, config names, variants
5. **Urgency check results**
6. **What to copy and what not to:** with the skill that runs each copied piece (**offers**, **cro**, **popups**, **emails**, **sms**, **pricing**, **paywalls**)
7. **Spend:** what was bought, the total, and any refunds under the published policy

---


<a id="go-inside"></a>

## Going Inside the Product

Stage 3 in full: signing up, watching the emails, testing the upgrade and cancel flows, booking a demo, and questioning the chat bot. It shows what public pages never do: how the company actually activates, converts, sells, and saves customers.

### Contents
- Rules
- Setup
- Sign-up and onboarding
- The email sequence
- Upgrade and paywall
- The cancel flow
- The sales process
- The chat and support probe
- Screenshots and logging

---

### Rules

Each of these is an outward-facing action. The agent confirms with the user before every sign-up, demo booking, chat conversation, and cancellation. Approval for one doesn't cover the next.

- **Real identity only.** Sign up and book under the user's real name, real company, and a real address on the user's domain. No invented personas, fake companies, or borrowed identities. The competitor will be able to see who signed up. Make sure the user is fine with that.
- **Read the terms first.** Some terms of service bar competitors from signing up or using the product for competitive research. If they do, tell the user and let them decide; don't work around it.
- **No payment without explicit approval.** Use free plans and trials. A paid plan needs the user's yes, with the amount, and a reminder to cancel.
- **Don't waste their sales team's time under a pretense.** Book a demo only if the user is willing to say who they are when asked. Never claim to be a buyer with a budget you don't have.
- **Don't extract what isn't yours.** No downloading other customers' data, no testing security, no scraping inside the app, no sharing login access.
- **Stop when asked.** If the company asks you to stop or closes the account, stop.

### Setup

- **Browser:** a real browser the agent can drive and screenshot: Claude in Chrome, agent-browser, or [Browserbase](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/browserbase.md). Use a clean profile, so retargeting and personalization start from zero.
- **Inbox:** a dedicated address on the user's domain (e.g. `research@usercompany.com`) or a labeled alias, used only for this teardown. Every email that arrives is evidence.
- **Folder:** `teardowns/<target>/inside/`, with `screens/`, `emails.csv`, and `notes.md`.

### Sign-Up and Onboarding

Screenshot every screen from the landing page to the first result, and record:

| What | Why it matters |
|---|---|
| Sign-up options (SSO, email, magic link) and fields asked | Friction, and what they use to qualify |
| Card required? Trial length and limits | The conversion model |
| Onboarding questions ("What's your role?", "Team size?") | How they segment, and likely what each segment sees next |
| Template, sample data, or blank start | How they get you to a first result |
| Steps and minutes to the first result | Time to value, the number to beat |
| Checklists, tooltips, empty states, nudges | The activation playbook |
| Invite prompts | When they push the team loop |
| Upgrade prompts in the first session | How early they ask for money |

Compare what you see with **onboarding** and **signup** best practice, and note anything they do that the user doesn't.

### The Email Sequence

Leave the account alone after sign-up and log every email for 30-60 days in `emails.csv`. Deliver the teardown on time with the sequence marked pending, and agree with the user how the rest gets collected: a rerun of this stage on a set date (a reminder or the watch loop), or the user forwarding the inbox export. Then update the playbook's Inside the Product section.

`received_at,day,from,subject,preview,type,cta,offer,link`

- **Types:** welcome, onboarding tip, feature, social proof, nudge (inactive), trial-ending, upgrade offer, win-back, newsletter, sales outreach.
- **Day** is days since sign-up. The pattern of days is the sequence design.
- Do something halfway (start but don't finish setup) for a second account if the user approves, to see the behavior-triggered branch.
- Note which emails come from a person ("Hey, it's Sam, the founder") and whether replies reach a human.

Hand the findings to **emails** to design the user's own sequence.

### Upgrade and Paywall

Without paying, push against the free limits: hit the usage cap, try a paid feature, open the upgrade screen. Screenshot:
- The paywall copy, the plan it pushes, and any discount
- Whether the price shown differs from the pricing page (a sign of a test or geo pricing)
- Annual vs monthly framing and the default selection

See **paywalls** and **pricing** for what to compare against.

### The Cancel Flow

On a trial or free plan, start a cancellation or downgrade, and screenshot every step: the survey, save offers (discounts, pauses, downgrades), and the confirmation. Stop before the final confirmation if the user wants to keep watching emails, then cancel at the end. Compare with **churn-prevention**.

### The Sales Process

If the user approves a demo under their own name:

| Record | Example |
|---|---|
| Booking tool and form questions | Chili Piper, 6 fields, asks budget and timeline |
| Routing | Instant calendar vs "we'll be in touch" |
| Speed to first response | 4 minutes, from an SDR |
| Pre-call emails and materials | Agenda, case study, a short video |
| What the demo covers | The order of features, the story, the proof shown |
| Pricing and discounting | Price shown, the end-of-quarter offer |
| Follow-up cadence | Day 1, 3, 7 emails and a LinkedIn request |

Never record a call without the other side's consent. Take notes instead. See **sales-enablement** for turning findings into the user's own demo and follow-up.

### The Chat and Support Probe

Ask the site's chat bot or support the questions buyers ask, in the user's real name:
- "How are you different from [the user's company]?" and from the other big competitor
- "Why would I pick you over [category alternative]?"
- "What's included on the free plan?" and "Do you offer discounts?"

Bots often repeat the positioning script and the sales objection handling word for word. Record the answers verbatim with screenshots, and mark them Observed.

### Screenshots and Logging

- Name screenshots `NN-stage-what.png` (`03-onboarding-role-question.png`) so they sort into a storyboard.
- Every finding in the playbook links its screenshot or email row.
- Blur or crop anything personal before sharing the playbook: names of their staff in emails, other customers' data that appears in shared templates.

---


<a id="hidden-signals"></a>

## Hidden Signals

Stage 5 in full: evidence most teardowns never look at. Infrastructure, archives, and third-party footprints show moves the company never announced, often with exact dates. Most of it is free.

### Contents
- Infrastructure
- Archives
- Paid promotion
- Growth counters off the website
- How they see the market

---

### Infrastructure

| Signal | Command or source | What it shows |
|---|---|---|
| **DNS records** | `teardown.mjs dns <domain>` | Email senders from SPF and MX (HubSpot, Customer.io, SendGrid), domain verifications for connected tools (Meta Business, TikTok, Stripe, AI vendors), and the platforms behind `go.`, `help.`, `docs.`, `community.` and other marketing subdomains |
| **Certificate logs** | `teardown.mjs subdomains <domain>` | Every subdomain with the date its first certificate was issued, usually days before launch: free tools, showcases, creator programs, campaigns, enterprise pages, new products |
| **Page scripts** | `teardown.mjs stack <domain>` | Ad pixels, analytics, A/B testing, affiliate and lifecycle tools, dated from archived homepages |
| **UTM parameters** | Links in their posts, ads, emails, and partner pages | How they name campaigns (`utm_source=newsletter_sponsor`, `utm_campaign=q3_creator`), which shows how they organize channels and which partners they track |
| **robots.txt and llms.txt** | `target.com/robots.txt`, `/llms.txt` | Which AI crawlers they allow, and whether they publish an AI-readable summary or agent files (see **ai-seo**) |

Each new subdomain, verification, and mail tool is a candidate move. Date it, label it Inferred, and confirm it with a second source where you can: a new `creators.` subdomain plus a creator program page is Observed.

### Archives

| Signal | Command or source | What it shows |
|---|---|---|
| **Headline history** | `teardown.mjs hero <domain> --months 24` | Every change to the homepage H1, title, and meta description. Positioning shifts dated against the curve. Keyword-led changes ("Build something" → "AI App Builder") mean search started driving positioning |
| **Pricing history** | `teardown.mjs history <url>/pricing` | When prices and plans changed |
| **Sitemap growth** | `teardown.mjs sitemap-growth <domain>` | Sitemap size by month and when each page family first appeared: the dated rollout of programmatic and content pages |
| **Customer logo wall** | Open the captures from `hero` | Who they landed and when. A shift from startup logos to enterprise logos dates a move upmarket |
| **Case studies** | Wayback of `/customers` | How the ideal customer changed: industry, size, use case |
| **Old landing pages** | Wayback CDX for `target.com/lp/*`, `/go/*`, `/try/*` | Retired campaign pages and the offers they ran |

### Paid Promotion

Who the company pays to talk about it. These are dated moves that never show in an ad library.

| Signal | How to find it |
|---|---|
| **Newsletter sponsorships** | Search `"sponsored by [company]"`, `"presented by [company]"`, and `"[company]" sponsor` with newsletter platforms (`site:beehiiv.com`, `site:substack.com`), plus the archives of the category's big newsletters |
| **Podcast ads** | Search transcripts and show notes for `"brought to you by [company]"` and `"[company].com/[show]"` vanity URLs |
| **YouTube sponsorships** | Video descriptions with the company's link and #ad, sponsored, or partner wording; ScrapeCreators YouTube search |
| **Affiliates** | Search the company's domain with `?via=`, `?ref=`, `?aff=`, `?fpr=`, or `/go/` links; affiliate pages on review and comparison sites |
| **Coupon and deal sites** | Search `"[company] coupon"`, `"[company] promo code"`, AppSumo, and lifetime-deal listings. Heavy presence means discount-led acquisition |
| **Conferences and events** | Sponsor pages of the category's main events; the company's own events page and `events.` subdomain |
| **Influencer and creator programs** | `creators.`, `ambassadors.`, or `/partners` pages, plus the creator videos found in stage 2 |

For each: the date, the placement, the offer or code, and the landing page. Vanity URLs and codes tell you which placements they kept buying.

### Growth Counters off the Website

Public numbers that move with growth and are dated:

| Counter | Where |
|---|---|
| Review count and velocity | `teardown.mjs reviews` for the App Store; G2, Capterra, Trustpilot, and Google Play exports through `reviews --from`. Sudden spikes usually mean a review campaign, which is a move |
| App store rank and ratings | App Store and Google Play history (see **aso**) |
| Developer adoption | `teardown.mjs adoption --npm <pkg> --pypi <pkg> --github <owner/repo>`: monthly downloads and star history (stars need `GITHUB_TOKEN`). Docker pulls and contributors by hand |
| Browser extensions | Chrome Web Store user counts (Wayback has old counts) |
| Community size | Discord and Slack member counts on invite pages, subreddit subscribers, forum member counts |
| Marketplace listings | Zapier, Slack, HubSpot, Shopify, Salesforce, Atlassian, and Chrome marketplaces: when each listing appeared, and install counts where shown |
| Open metrics | Public revenue or traffic dashboards some companies publish. These are Observed numbers, not estimates |
| AI referral traffic | Similarweb referrals from chatgpt.com and perplexity.ai |
| AI visibility over time | The prompt tracker from stage 2, as share of voice by month |

Add a counter to the timeline when it has dates. A review spike, a marketplace launch, or a jump in GitHub stars is a move. The complaints inside those reviews feed the weak-spots read in stage 8 ([weak-spots.md](#weak-spots)).

### How They See the Market

- **Which competitors they target:** the companies named in their `/vs`, `/compare`, and `/alternatives` pages, and in their paid search ads. That's who they believe they're fighting.
- **Which segments they pay for:** landing pages behind their ads, by audience or industry.
- **What their chat bot and sales team say** about competitors (from stage 3).
- **Which partners they co-market with:** integration pages, joint webinars, partner directories.

Use this in the gap stage: if they're targeting the user directly, plays should include the user's own comparison pages (see **competitors**).

---


<a id="landscape"></a>

## Landscape Mode

Compare three to five competitors side by side before tearing any one of them down. A single teardown shows what one company did. A landscape shows what the whole category does, which plays are table stakes, which are one company's bet, and where nobody is playing.

### Contents
- When to run it
- Run the comparison
- Read the matrix
- Add the paid and hand-read columns
- Pick who to tear down
- The landscape deliverable

---

### When to Run It

- The user names several competitors, or asks "what is everyone in my category doing?"
- Before a full teardown, to pick the company most worth studying.
- When the user has no clear lead competitor and needs to see the field first.

Use three to five competitors. Fewer than three gives no pattern; more than six becomes noise.

### Run the Comparison

```bash
node <skill-dir>/scripts/teardown.mjs compare a.com b.com c.com --you yours.com --out teardowns/landscape/matrix.csv
```

For each domain, `compare` reads, all for free:

- **Homepage scripts:** ad pixels, analytics, testing, referral, and lifecycle tools (from `stack`'s signatures, current homepage only)
- **DNS:** marketing email platforms, ad and social account verifications, and the platforms behind marketing subdomains
- **Sitemap:** page families with 10 or more pages (templates, integrations, compare, customers, a localized site)
- **Hiring:** the marketing channels on a public Greenhouse, Lever, or Ashby board (from `jobs`)

It returns:

| Field | Meaning |
|---|---|
| `everyone` | Signals every competitor shows. Table stakes in this category |
| `most` | Signals at least half of them show |
| `only_one` | Signals one company shows and the rest don't. Each is a bet, worth checking in a full teardown |
| `you_missing` | Signals at least half of them show and the user doesn't (needs `--you`) |
| `you_unchecked` | Gaps in a source that couldn't be read for the user's site (homepage, sitemap, or job board). Unknown, not missing: check by hand |
| `you_only` | Signals the user shows and no competitor does |
| `profiles` | Per company: headline, likely industry, sitemap size, top page families, open roles by function |

The CSV is the full matrix: one row per signal, one column per domain.

### Read the Matrix

- **Table stakes the user lacks** are the first gaps to close, but only when they make sense for the user's stage. Every competitor running a Meta pixel says the channel is normal here, not that the user should start tomorrow.
- **One company's bet** is the most interesting row. Check whether that company is growing faster than the rest (same-vendor traffic estimates, or `adoption` for developer tools). A bet plus faster growth is the teardown to run first.
- **Nobody does it** is an open lane or a dead end. A missing page family might be untapped search demand, or it might have been tried and dropped. Check `sitemap-growth` or Wayback for a family that once existed and was removed, and check search volume, before calling it an opportunity.
- **Hiring rows lead the rest.** A competitor hiring for SEO or partnerships today will show those page families or programs in three to six months.
- **Signals are Observed; strategy is Inferred.** "Has a Meta pixel" is Observed. "Runs Meta ads" needs the ad library. "Meta ads drive their growth" needs a full teardown.

### Add the Paid and Hand-Read Columns

`compare` covers what's free and fast. Add these columns by hand or with the user's tools, labeled with source and date:

| Column | Source |
|---|---|
| Traffic estimate and 12-month trend | One vendor for every company (DataForSEO, Semrush, Ahrefs, or Similarweb) |
| Non-brand share and top page family by traffic | The same SEO tool |
| Active ads per network | `sc-ads` or the ad library links from `ads` |
| AI answer share of voice | The prompt tracker from stage 2, same prompt set for all |
| Pricing: entry price, free plan, trial | Each pricing page, on the same date |
| Review count and rating | `reviews` for app stores; G2, Capterra, or Trustpilot by hand |
| Positioning | The `headline` from each profile, side by side |

### Pick Who to Tear Down

Rank the competitors by: growth rate (same vendor), the number of `only_one` bets they hold, and closeness to the user's buyer. Recommend one company for a full teardown and say why in one line.

### The Landscape Deliverable

`teardowns/landscape/landscape.md`:

1. **The field:** one line per company with headline, traffic trend, and open roles
2. **Table stakes:** what everyone does, and which of these the user lacks
3. **Bets:** each company's unique signals, with whether that company is growing faster
4. **Open lanes:** what nobody does, each checked against search demand and Wayback
5. **Where each one is weak:** the top complaint or gap per company (see [weak-spots.md](#weak-spots))
6. **Recommendation:** the company to tear down first, and the one gap to close this month, with the skill that runs it

---


<a id="play-routing"></a>

## Play Routing

Every play in a teardown names the skill that runs it and, for repeat work, the loop that keeps it going. Use this table to route each one. Write the play's prompt so it starts with that skill and passes along the teardown's specifics (the formula, the page family, the evidence link).

### Contents
- Routing table
- Writing the prompt
- Example

---

### Routing Table

| What the teardown found | Skill that runs it | Loop that keeps it going (marketing-loops) |
|---|---|---|
| A page family carrying non-brand traffic (templates, integrations, use cases, locations) | **programmatic-seo** | The programmatic-SEO quality loop |
| Comparison or alternative pages ranking | **competitors** | The keyword-gap loop |
| Glossary, guides, or a blog driving traffic | **content-strategy**, then **copywriting** | The content-calendar refill loop |
| Named and cited first in AI answers | **ai-seo** | The AI-answer check loop |
| Links from many domains to one asset | **link-building** | The backlink-prospecting loop |
| A free tool or calculator earning traffic | **free-tools** | (none; one-off build) |
| Long-running ads on a network | **ads** for structure, **ad-creative** for creative | The daily-creative-drop loop, the ad-fatigue loop |
| Founder posts with numbers driving reach | **social** | The content-repurposing loop |
| A content format or formula winning on a channel | **social** (short-form scripts and posts), **video** for production | The niche-outlier loop |
| Creators teaching the product | **influencer-marketing** | The creator-scouting loop |
| A launch, launch week, or Product Hunt spike | **launch** | The launch-reaction loop |
| Press or podcast runs | **public-relations** | The newsjacking loop |
| Community threads driving signups | **community-marketing** | The community-engagement loop |
| A "made with" badge or shared output loop | **referrals** (loop design), **signup** (the landing step) | The referral-nudge loop |
| An affiliate or referral program | **referrals** | The referral-nudge loop |
| Directory and marketplace listings | **directory-submissions** | The directory-submission loop |
| Fast first result, light sign-up | **signup**, **onboarding** | The onboarding drop-off loop |
| A pricing or packaging change that lined up with growth | **pricing** | The pricing-page-experiment loop |
| A trial or credit model that converts | **paywalls** | The trial-conversion loop |
| Partner or integration listings | **co-marketing** | The partner-pipeline loop |
| Lifecycle email or in-app nudges | **emails** | The lifecycle-email-refresh loop |
| A lead magnet or gated asset | **lead-magnets** | The lead-capture-asset loop |
| Outbound to a defined account list | **prospecting**, **cold-email** | The signal-sweep loop |
| An onboarding email sequence that converts (stage 3) | **emails** | The lifecycle-email-refresh loop |
| Save offers in the cancel flow (stage 3) | **churn-prevention** | The churn-signal loop |
| A complaint theme in their reviews that the user solves | **competitors** (alternative page), **product-marketing** (positioning) | The keyword-gap loop |
| Price pain after their price rise | **offers** (switching offer), **pricing** | (none; one-off offer) |
| Objections their customers raise in reviews and switching posts | **sales-enablement** (battle card), **customer-research** | (none; refresh with Watch mode) |
| A fast, well-run sales process (stage 3) | **sales-enablement**, **revops** | (none; one-off build) |
| A positioning shift that came before growth (stage 5) | **product-marketing** for positioning, **copywriting** for the homepage | The claim-drift loop |
| Newsletter, podcast, or YouTube sponsorships (stage 5) | **influencer-marketing** | The creator-scouting loop |
| Coupon or lifetime-deal distribution (stage 5) | **offers** | (none; one-off test) |
| Events, virtual events, or conference sponsorships (stage 5) | **events** | (none; per event) |
| A review campaign (stage 5 review spike) | **referrals** (review programs) | The review-site-management loop |
| A marketplace or integration listing (stage 5) | **co-marketing**, **directory-submissions** | The partner-pipeline loop |
| An order bump, upsell, or downsell sequence (Funnel Hack) | **offers**, **cro** | The pricing-page-experiment loop |
| An abandoned-cart or abandoned-opt-in flow (Funnel Hack) | **emails**, **sms** | The lifecycle-email-refresh loop |
| A quiz or webinar funnel (Funnel Hack) | **lead-magnets**, **events** | The lead-capture-asset loop |
| Conquesting ads on competitor names (Funnel Hack) | **ads**, **competitors** | The paid-search query-mining loop |
| An industry-specific play from an industry pack | The skill the pack names | The loop the pack's play needs, if any |

Every play also needs its metric tracked. If the user can't measure it today, add an **analytics** step to the prompt.

Some plays don't transfer. A play that depended on the target's funding, audience, or founder fame goes in plays to skip, with the reason.

### Writing the Prompt

A good prompt gives the skill everything it would otherwise ask for:

1. **The skill:** "Use the programmatic-seo skill."
2. **The evidence:** what the target did and the link.
3. **The user's version:** the specific asset, scaled to the user's stage.
4. **The formula or house style** from stage 6, if it's a content play.
5. **The metric** and when to check it.

### Example

> Use the programmatic-seo skill. Acme's `/templates/*` family (480 pages, observed in their sitemap, 2026-10-30) carried about 41% of their non-brand search traffic, and it existed four months before their growth inflection. We have 12 template pages. Plan a template page family for our invoicing product: the template types our customers search for, the page structure, the data each page needs, and internal links from our pricing and features pages. Start with the 20 highest-volume template keywords. Track impressions for `/templates/` in Search Console weekly, and check at 60 days.

---


<a id="playbook-template"></a>

## Playbook Template

The teardown's main deliverable, `teardowns/<target>/playbook.md`. Quick mode uses the same sections, trimmed: five plays, headline findings only, no content section.

---

```markdown
## [Target]: How It Grew, [Month Year] to [Month Year]

For [user's company], [date]. Built from public evidence; no affiliation with [Target].
Labels: Observed (linked evidence), Inferred (reasoned from evidence), Not found.

### In Short

- **Curve:** [~X → ~Y monthly visits, vendor, pull date]. Inflection: [month(s)].
- **Lined up with growth:** [top 1-3 clusters, one line each, with lift]
- **Biggest gap for you:** [one line]
- **Start this week:** [play #1 in one line]

### Scorecard

| Metric | Value | Source and date |
|---|---|---|
| Monthly visits (same vendor as the curve) | | |
| Brand share of search traffic | | |
| Top page family's share of non-brand traffic | | |
| AI citations or share of voice | | |
| Referring domains (and change, if the tool has it) | | |
| Data cost so far | | |

Write `unavailable` when the tool wasn't connected. Don't invent the number.

### The Curve and the Moves

[Chart or month-by-month table of the curve with each move pinned to its month]

| Date | Channel | Move | Reach | Lift (visits / brand) | Label |
|---|---|---|---|---|---|

### The Funnel

| Stage | What [Target] does | Label + link |
|---|---|---|
| Acquisition | [search families, AI answers, paid networks, social, PR] | |
| Activation | [sign-up method, first action, time to first result] | |
| Revenue | [plans, trial rule, pricing changes and dates] | |
| Referral | [badges, shared outputs, invites, affiliate program] | |
| Retention signals | [lifecycle tools, changelog cadence] | |
| Hiring | [channels being scaled] | |

### Page Families

| Family | How the pages are made | Share | Top URL | Pre- or post-inflection |
|---|---|---|---|---|
| [e.g. /templates/*] | [written one by one, or one template filled from a dataset] | [share of non-brand traffic or ranking keywords] | | [before or after the inflection] |

Open the top page of the three families that carry the most non-brand traffic and say how each is built. If no SEO tool is connected, list the families from `site` and mark shares unavailable.

### Strongest Links

| Page type | What it is | Referring domains | Example URLs |
|---|---|---|---|
| [tool, report, template family, or single cited page] | | [how many of the strongest referring domains point at it] | |

List only non-homepage types that keep attracting strong links. If no backlink source is connected, mark this section unavailable and do not invent counts.

### Inside the Product

| Step | What we saw | Screenshot |
|---|---|---|
| Sign-up | | `inside/screens/01-...png` |
| First result | [minutes, steps] | |
| Emails | [n emails in 30 days; the day-by-day pattern] | `inside/emails.csv` |
| Upgrade wall | | |
| Cancel flow | [save offers] | |
| Sales | [booking tool, response time, follow-up cadence] | |
| Chat probe | [their answer to "how are you different from us?", verbatim] | |

### What the Team Says

| Said on | Who | Claim (reported) | About when | Matches the data? | Link |
|---|---|---|---|---|---|

### Hidden Signals

- **Infrastructure:** [mail tools, verifications, new subdomains with dates]
- **Positioning shifts:** [headline changes by month]
- **Page rollout:** [sitemap growth and family first-seen dates]
- **Paid promotion:** [sponsorships, affiliates, coupons, events]
- **Counters:** [review spikes, marketplace listings, community size]

### Content

#### [Channel]
- **Sample:** [n posts, date range]
- **What the winners share:** [counted traits, top third vs bottom third]
- **House style:** [colors with hex, type, templates]
- **Formulas:** [fill-in templates with one real example each]
- **Contact sheet:** [link]

### Your Gap

| Funnel stage | [Target] | You | Gap |
|---|---|---|---|

[Note whether the comparison is estimate vs estimate or uses your own data.]

### What Won't Transfer

- **Brand search:** [share of traffic or of the top keywords, source, date]. Not a play.
- **Accumulated links or age:** [referring domains, and any age or trend the tool provides]. Not a play.
- **Other advantages you don't have:** [audience, funding, founder fame, exclusive distribution].

These stay out of the plays list. Specific plays that still fail for other reasons go under Plays to Skip.

### Plays

#### 1. [Play name]
- **Evidence:** [Observed/Inferred, links; before or after the inflection; lift]
- **Your gap:** [from the gap table]
- **Run it with:** [skill] · **Keep it going with:** [loop, or "one-off"]
- **Effort:** [a day / a week / a quarter] · **First result:** [time] · **Watch:** [metric] · **Cost to try:** [$]
- **Prompt:**
  > Use the [skill] skill. [Evidence in one sentence.] [The user's version, concrete.] [Formula or house style, for content plays.] [Metric and when to check it.]

### Plays to Skip

- **[Play]:** [why: weak evidence, or it depended on something you don't have]

### 14-Day Start

| Day | Do | Skill |
|---|---|---|
| 1 | | |
| 14 | Check [metric] | |

### Method Notes

- **Sources and pull dates:**
- **Blocked or unavailable:**
- **Images not read:**
- **Accounts created and demos booked:** [with dates, under whose name]
- **Inferred claims:**
- **Data cost:** [total, and per stage]
```

---

### Watch Report Template

`teardowns/<target>/watch-<YYYY-MM>.md`:

```markdown
## [Target]: New Moves, [Month Year]

Compared with the log from [previous date].

| Date | Channel | Move | Label + link | Changes a play? | Hand to |
|---|---|---|---|---|---|

[Or: "No new moves this month."]
```

### Weak vs Strong Plays

| Weak | Strong |
|---|---|
| "Post more on LinkedIn" | "Use the social skill: post your weekly signup number every Monday as a one-number card, the format behind 6 of [Target]'s top 8 LinkedIn posts" |
| "Do SEO" | "Use the programmatic-seo skill: build `/templates/[use-case]` pages, the family behind ~41% of [Target]'s non-brand traffic" |
| "Make it viral" | "Use the referrals skill: add a removable 'Made with [Product]' link on free-plan outputs, pointing to a sign-up page that opens the same template" |

---


<a id="team-voices"></a>

## Team Voices

Stage 4 in full: what the company's founders, leaders, and staff say in public about how they grow. Interviews and talks are often the strongest evidence a teardown gets, because people say outright what worked, when, and why. Their job posts say what they plan to do next.

### Contents
- Finding the people
- Finding what they said
- Getting the words
- Extracting claims
- Job posts as strategy documents

---

### Finding the People

Start with leaders whose work shapes growth: founders, CEO, heads of growth, marketing, product, sales, partnerships, community, and devrel. Sources:

- The team, about, and press pages, and author bylines on the blog
- X and Bluesky bios that name the company, and who the founders' accounts follow and reply to most
- Podcast guest pages and conference speaker lists
- Funding announcements and press releases, which name leaders and early hires
- LinkedIn company pages, read by hand (this repo doesn't scrape LinkedIn)

Keep it to people speaking publicly in a work capacity. Don't profile private lives, and don't contact anyone.

### Finding What They Said

| Source | How to find it |
|---|---|
| Podcasts | Search "[name] podcast" and "[company] founder interview"; Apple Podcasts and Spotify search; podcast search APIs (Listen Notes, Podscan) if the user has a key |
| YouTube talks and interviews | Search "[name]" and "[company] [conference]", sorted by views |
| Conference talks | Event sites, slides on Speaker Deck or SlideShare |
| X threads | The person's top posts, and searches for "how we grew", "lessons", "ARR", "users" from their handle |
| Blog posts and newsletters | Their own blog and guest posts, investor blogs, growth newsletters that interviewed them |
| Founder AMAs | Reddit, Hacker News, Indie Hackers, Product Hunt maker comments |

### Getting the Words

- **YouTube, TikTok, X videos:** transcripts via [ScrapeCreators](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/scrapecreators.md) (`/v1/youtube/video/transcript`, `/v1/tiktok/video/transcript`, `/v1/twitter/tweet/transcript`), or YouTube's own captions.
- **Podcasts:** many feeds publish transcripts (a `podcast:transcript` tag in the RSS feed), and many shows post episodes to YouTube too. Otherwise, download the audio and transcribe it locally.
- Save each transcript to `teardowns/<target>/voices/<date>-<person>-<show>.txt` with the source link.

### Extracting Claims

Read every transcript and pull out claims about growth into `voices.csv`:

`said_on,person,role,source,claim,topic,dated_to,quote,link`

- **Topics:** channel, tactic, number, mistake, hire, pricing, positioning, ICP, what's next.
- **dated_to** is when the thing they describe happened ("our first 1,000 users came from Reddit in early 2024"), which is often different from when they said it.
- **Quote** the exact words, short. Label every claim "reported": it's what they say, not what was measured.
- Each claim with a `dated_to` also becomes a row in `moves.csv` (evidence: Inferred, source: reported).

Then look for:
- **Claims that match the data** (they say templates drove SEO, and the template family grew before the inflection): strong evidence.
- **Claims the data doesn't back**: note them. Founders remember the story, not always the order.
- **Things they say didn't work**: these go straight to plays to skip.
- **Repeated phrases** across interviews: that's the positioning they've rehearsed.

### Job Posts as Strategy Documents

Read the full text of current and past job posts, not just titles. Start with `teardown.mjs jobs <domain> --out teardowns/<target>/jobs.csv`, which finds a public Greenhouse, Lever, or Ashby board and summarizes it: roles by function, marketing channels being hired for, tools named, languages required, and "first marketing hire" wording. Past posts are on Wayback (`web.archive.org/web/*/target.com/careers*`) and on job boards. Saving `jobs.csv` each month lets Watch mode spot new roles by id.

What to pull from each post:
- **The mandate:** "own our PLG motion", "scale programmatic SEO to 10,000 pages", "launch our partner program", "build our first outbound team". This is the plan, written down.
- **Numbers:** team size, targets, budgets ("manage $2M/year in paid").
- **Tools named:** the stack the team uses.
- **Reports to:** where the function sits.
- **First seen:** the date the post first appeared, which dates the push.

Add each mandate to `moves.csv` as `kind: hire` with the posting date. [TheirStack](https://github.com/coreyhaines31/marketingskills/blob/main/tools/integrations/theirstack.md) searches job posts by company if the user has it.

---


<a id="timeline-analysis"></a>

## Finding What Moved the Curve

Stage 7 in full. It needs no new data, only the two spine files, and it runs through `scripts/teardown.mjs moves`. It shows which moves lined up with growth speeding up. It can't show which moves caused it.

### Contents
- Inputs
- What the script computes
- Reading the output
- Confounders to name

---

### Inputs

**`moves.csv`**, one row per dated move:

| Column | Values |
|---|---|
| `date` | `YYYY-MM-DD` (use the 1st of the month if only the month is known) |
| `channel` | search, ai, paid, x, youtube, tiktok, instagram, linkedin, reddit, creators, sponsorship, pr, events, product-loop, referral, pricing, lifecycle, sales, infrastructure, hiring, launch |
| `kind` | launch, raise, founder-post, creator-video, ad-start, sponsorship, loop-first-seen, page-family, subdomain, tool-added, positioning-change, pricing-change, content-format, review-spike, reported-claim, hire |
| `move` | One line: what happened |
| `reach` | Views, likes, or score, if any |
| `link` | The evidence URL |
| `evidence` | Observed or Inferred |

**`traffic.csv`**: `month,visits,brand_searches`, one row per month, from one vendor for the whole series. Leave `brand_searches` blank if you don't have it. Blank cells and missing months are treated as gaps, never as zero, and a month listed twice is an error.

### What the Script Computes

```bash
node scripts/teardown.mjs moves --moves moves.csv --traffic traffic.csv --out moves-vs-growth.csv
```

- **Growth:** month-over-month change in visits (and brand searches), in percent.
- **Clusters:** a move within 42 days of the previous one joins its cluster. Credit goes to the cluster as a whole.
- **Lift per cluster:** average growth over the three months starting with the cluster's month, minus the average over the three months before, in percentage points. Calculated for visits and brand searches separately. It needs all six months: a cluster near either end of the series, or next to a gap, gets no lift rather than a partial one.
- **Top clusters:** the three with the largest visit lift.
- **Leading channel:** for each channel, Spearman rank correlation between its monthly move count and growth in the same month, one month later, and two months later. Under 18 months of data or under 6 moves on the channel, the script returns "too few to call" instead.

Output is JSON: `clusters`, `top`, and `leading`. `--out` also writes the clusters as CSV.

### Reading the Output

- **Top clusters:** name every move in each. The lift is Observed, as numbers. The claim that the moves drove it is Inferred.
- **Leading channel:** a channel whose activity correlates with growth one or two months later is a lead worth testing, not a finding. Monthly data and overlapping moves make it weak evidence.
- **Visits vs brand searches:**
  - Brand searches up, visits flat → the move created demand that arrived some other way (direct, AI answers, word of mouth).
  - Visits up, brand searches flat → look at non-brand search pages or paid.
  - Both up → demand and capture moved together, which is typical after a launch or a viral moment.
- **High reach, no lift:** posts or campaigns that spread widely and moved nothing. They're good candidates for the plays-to-skip list.
- **Before vs after the inflection:** moves that started before it are stronger candidates than moves that started after, which may be a result of growth (more budget, more hires).

### Confounders to Name

Every report of lift lists the ones that apply:

- A funding round or press wave in the same months
- A category-wide surge (check the curves of two peers with the same vendor)
- Seasonality (compare the same month a year earlier)
- A vendor estimate change (a sudden jump across many domains at once)
- A domain move, a redesign, or a big site migration

---


<a id="weak-spots"></a>

## Where They're Weak

Copying what worked is half of a teardown. The other half is finding where the target is losing: what its customers complain about, what it stopped doing, and which buyers it ignores. Those gaps are where the user can win without outspending it.

### Contents
- Sources of weakness
- Mining complaints
- Reading the pattern
- Turning weak spots into plays
- Rules for using weak spots

---

### Sources of Weakness

| Weakness | Where to find it | Command or tool |
|---|---|---|
| **What customers hate** | 1-2 star app store reviews | `teardown.mjs reviews "<app>" --domain <domain>` |
| | G2, Capterra, Trustpilot, Google Play | Export with a scraping tool or the platform's API to `date,rating,title,text`, then `reviews --from file.csv` |
| | Reddit and Hacker News threads | `site:reddit.com "<company>" (slow OR expensive OR switched OR alternative)`; ScrapeCreators or Apify Reddit search |
| | Regulated industries | `cfpb` complaints (finance), state licensing board complaints (local services), BBB |
| **Why people leave** | "Switched from X" and "X alternative" posts, migration guides, competitors' import tools | Search `"switched from <company>"`, `"<company> alternative"`, `"migrate from <company>"` |
| **Where support breaks** | Stage 3: response time to a support question, chat bot dead ends, how long the cancel flow takes | Go inside, with approval |
| **Price pain** | Price rises from `history`, complaints about price in reviews, plans removed | `teardown.mjs history <url>/pricing` |
| **Search they gave up** | Page families that shrank or vanished, keywords where their rank fell | `sitemap-growth`; the SEO tool's lost keywords for the domain |
| **Markets they left or ignore** | Locales dropped from the sitemap, countries with no jobs or pages, segments with no landing page | `site`, `sitemap-growth`, `jobs` |
| **Slowing product** | Changelog cadence that dropped, a shrinking engineering hiring share | The changelog by month; `jobs` by function, compared with an archived careers page |
| **Weak AI answers** | Prompts where they're missing, named after the user, or described wrongly | The prompt tracker from stage 2 |
| **Unhappy partners** | Integration listings with low ratings, partners who removed them | Marketplace listings (Zapier, Shopify, Slack, HubSpot, Salesforce) |

### Mining Complaints

1. Pull reviews from at least two sources, newest first, and note the date range each covers.
2. Run `reviews` on each. `complaint_terms` lists the words and phrases that appear in a larger share of 1-2 star reviews than 4-5 star ones. `by_month` shows whether the low-star share is rising.
3. Read the `recent_low` reviews in full. Group them into themes in your own words: price, missing feature, bugs after an update, support, billing, onboarding, performance.
4. For each theme, record the count, the share of low reviews, the first month it shows up, and two short quotes with links.
5. Check whether a rise in complaints lines up with a dated move (a price change from `history`, a redesign from `hero`, a big release in the changelog). Add the spike to `moves.csv` as `kind: review-spike`.

A theme needs at least five low reviews, from more than one month, to count. One loud thread is an anecdote.

### Reading the Pattern

- **Complaints about a recent change** (a redesign, a price rise, a removed free plan) are the most usable: the dissatisfied customers are still deciding whether to leave.
- **Complaints that never change** (slow support for three years) are structural. The target has decided not to fix them, which makes them a lasting angle.
- **Complaints that come with growth** (outages, support wait times) can mean the target is winning. Read them next to the traffic curve before calling it weakness.
- **Praise in low-star reviews** ("love the product, but the price doubled") shows what not to attack.
- **Who complains** matters more than how many: complaints from the segment the user serves outweigh the rest.

### Turning Weak Spots into Plays

| Weak spot | Play | Skill |
|---|---|---|
| A complaint theme the user solves | "Alternative to X for [the complaining segment]" page with the specific difference | **competitors** |
| Price pain after a price rise | A switching offer or migration help for their plan tier | **offers**, **pricing** |
| Customers leaving over a missing feature | Positioning that leads with that feature | **product-marketing**, **copywriting** |
| Searches on "[their brand] alternative" and "[their brand] [problem]" | Search ads and comparison pages on those queries, within trademark rules | **ads**, **competitors** |
| Support or onboarding complaints | Onboarding and support promises in the funnel, then proof in reviews | **onboarding**, **cro** |
| Search families they abandoned | Build the page family they dropped, if search demand is still there | **programmatic-seo**, **content-strategy** |
| Markets they left | Localized pages or campaigns for that market | **site-architecture**, **launch** |
| Weak or wrong AI answers about them | Content that answers those prompts with the user's evidence | **ai-seo** |
| Sales objections the target can't answer | A battle card for the user's sales team | **sales-enablement** |
| Voice of customer from their reviews | Interview and survey prompts using the complainers' own words | **customer-research** |

### Rules for Using Weak Spots

- **Attack the gap, not the company.** Write about what the user does better, with the evidence. Don't publish their customers' complaints as if they were the user's findings.
- **Every comparative claim must be true, current, and provable.** Comparative advertising is lawful in the US and the EU only when it's accurate and not misleading. Date each claim and keep the source. Check with counsel before naming a competitor in paid ads.
- **Trademarks:** bidding on a competitor's brand name is allowed in many markets, but using their trademark in ad text often isn't. Check each ad platform's trademark policy.
- **No personal data:** quote reviews without the reviewer's name or handle, and never contact reviewers on the strength of a complaint.
- **Recheck before publishing.** A weakness from last year may be fixed. Rerun `reviews` and recheck pricing before any page or ad goes live.

---
