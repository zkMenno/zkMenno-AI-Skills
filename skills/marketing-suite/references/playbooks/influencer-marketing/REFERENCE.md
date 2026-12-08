# influencer-marketing: reference files

Merged from `skills/influencer-marketing/references/` in coreyhaines31/marketingskills (MIT). Each file starts at its anchor.


<a id="newsletter-sponsorships"></a>

## Newsletter Sponsorships

Buying a placement in someone else's newsletter. For B2B and prosumer products it's often the cleanest creator channel: the writer has already earned the reader's attention, the audience is easy to describe, and every placement can carry its own tracked link.

This reference covers picking newsletters, reading past results before you book again, writing to placement specs, and tracking each send. The deal terms, disclosure rules, and brief elements in this skill's main sections apply here too.

### Choosing and vetting newsletters

Judge a newsletter by who reads it and what earlier sponsors got. List size matters least.

- **Read three recent issues.** Is the content close to your category? Do the other sponsors sell to your buyer? Do readers reply or comment?
- **Ask for the audience breakdown:** role, seniority, company size, geography. Writers who know their readers can answer quickly.
- **Ask for clicks per sponsor placement,** as a median across recent sends. Open rates are inflated by Apple Mail Privacy Protection, which has opened mail automatically since 2021, so treat opens as a ceiling.
- **Ask how many sponsors renew.** Sponsors that book again are the best evidence the list converts. Ask for one to contact.
- **Turn the price into a cost per click.** Divide the price by the median clicks, then compare it with your best channel's cost per click. The placement has to beat what the same money would buy there.
- **Test before buying a bundle.** Run one placement, read the result, then negotiate a package with what you learned.

Sponsorship marketplaces (for example Passionfroot, Paved, or beehiiv's ad network) make finding and booking newsletters faster. The vetting questions above still apply.

### Read past results before you book again

For any newsletter you've sponsored before, read what each earlier placement did before you write the next one. Past results are the best guide to which angle to run.

Build one row per earlier placement:

| Send date | Publication | Placement | Angle | Clicks | Signups | Revenue | Signup rate |
|---|---|---|---|---|---|---|---|

Then write a few lines under it:

- **Top placement by clicks or revenue.** What about its structure is worth repeating?
- **Top placement by signup rate.** Which hook brought the right readers?
- **Near-zero clicks.** This usually means the placement didn't go out (the issue slipped, the link broke, the ad was cut). Confirm with the newsletter before you blame the angle.
- **Angles run on this list in the last 30 days.** Don't repeat them. Readers who saw the angle recently tune it out, and lists with overlapping readers count as the same list.
- **The call for this placement:** the angle you're choosing and why. If you go against what the data shows, say why.

The angle has to be recorded with each placement for this to work. A click count with no angle attached tells you nothing about what to write next.

### Placement specs

These are one program's specs (Wispr Flow's). Every newsletter sets its own limits, so confirm them with the writer before drafting.

| Placement | Length | Notes |
|---|---|---|
| Subject line | 45 characters or fewer | Rarely sold; usually only with a dedicated send |
| Preheader | 50–90 characters | The preview text next to the subject |
| Primary | 150–250 words | The main sponsor slot, and the most common |
| Secondary | 100–125 words | A shorter slot lower in the issue |

### Writing the placement

- **Write 2–3 variants per placement** so you and the writer have options and something to compare against later.
- **One angle and one call to action.** A primary slot has room for one argument and one link.
- **Match the list.** A developer newsletter gets the developer angle and proof, even if your homepage leads with something else.
- **Use only claims you can back.** Keep a list of approved claims and proof points, and draw from it.
- **Fit the newsletter's voice.** Many writers rewrite sponsor copy in their own voice, and those versions usually do better. Send talking points, the required lines (offer, link, disclosure), and permission to rework the rest.
- **Disclose.** The placement needs a clear "Sponsored" or "Presented by" label; see the disclosure section of this skill.

For the copy itself, see **copywriting**. For tightening a draft, see **copy-editing**.

### One file and one tracked link per placement

- **One file per send date and placement,** for example `sponsorships/{partner}/2026-04-17-{publication}-primary.md`. Never combine two send dates in one file. Each placement needs its own link, its own checks, and its own record of who approved it.
- **Record the angle in that file.** That's where the read-past-results step gets it later.
- **One tracked link per placement,** even for two sends in the same week. A short link makes the copy cleaner and lets you change the destination after the issue ships. Build the UTMs with the newsletter pattern in **analytics** (UTM Patterns by Partner Type): the campaign rolls up the month, and the content value names the placement and date.
- **Add a promo code** when the newsletter allows it. It catches readers who type the URL instead of clicking.

### Reporting

- **Per placement:** clicks, signups, activated or paying users, revenue, cost per click, and cost per signup.
- **Check that the clicks are people.** B2B lists can pick up clicks from corporate email-security scanners that follow every link. If clicks far outnumber analytics sessions from that link, discount them.
- **Add a "How did you hear about us?" question** to signup. Newsletter readers often search for you later instead of clicking, and that shows up as branded search or direct (see **attribution**).
- **Decide after 2–3 placements per newsletter:** renew, change the angle or slot, or drop it. One bad send is too little data to judge, unless it never went out.
- **Feed the results back.** Add each placement's angle and result to the table above, so the next brief starts from it.

*Adapted from Wispr Flow's newsletter-copy and link-creator skills (MIT), published in the skills.marketing library in 2026.*

---


<a id="paid-ads-creator-program"></a>

## Performance-Paid Creator Programs for Paid Ads

A creator program where creators make ads for your paid accounts and get paid on how those ads perform. It differs from the volume UGC program in [ugc-creator-program.md](#ugc-creator-program): there, creators post organically from brand-affiliated accounts; here, every video is a paid-ad candidate, and the creator's audience size doesn't matter.

**Source case.** Wispr Flow's head of content and head of performance marketing described their program publicly in October 2026. They launch 500–700 creator ads a month and grew their Meta account from about 100 ads to over 3,500 in nine months. They grew from 5 to 50 active creators in four months, and some of their best creators have about a thousand followers. Figures below are theirs; treat them as one program's settings, not benchmarks.

### How the model works

1. A creator joins your program and makes videos to a brief.
2. You launch the videos as ads (Meta, TikTok, AppLovin, and so on).
3. The creator earns a share of results: **a percentage of ad spend** behind their videos (SaaS and long sales cycles) or **a percentage of revenue** (ecommerce, where purchases attribute cleanly).

The brand pays nothing up front for creative that never spends, and usage rights and whitelisting are settled once, in the program terms, instead of per creator. Creators are motivated to make many videos and to make them different, because their videos compete with everyone else's for spend.

Wispr Flow runs this on Tribe, and says the video describing it wasn't sponsored. The model doesn't depend on the platform: you can run it through a creator marketplace or with direct contracts and your own spend reporting. What you need is per-video spend or revenue reporting the creator can trust.

### Setting the rate

Wispr Flow pays **7% of ad spend**. Set yours from your CAC: the commission is a cost on top of media, so at 7% a $100 CAC from spend becomes $107. Too high and it eats your margin as you scale; too low and good creators leave for brands that pay more.

Sanity-check the rate against what a creator can earn. At 7%, a creator needs about $14,300 a month of spend behind their videos to earn $1,000. Early on, almost nobody gets there, which is why the floor below exists.

### The guaranteed minimum (Wispr calls it a "smart retainer")

A monthly minimum a creator earns **if they hit a video quota**. If commissions fall short of the minimum, you top them up to it; once commissions pass it, the creator keeps commissions only.

| Month | Quota met? | Commissions | Minimum | You pay |
|---|---|---|---|---|
| 1 | Yes, 25 videos | $500 | $1,000 | $500 top-up + $500 commissions = $1,000 |
| 2 | Yes | $3,000 | $1,000 | $3,000 commissions, no top-up |
| Any | No | $400 | $1,000 | $400 commissions only |

The minimum does two jobs. It lets you recruit good creators before you have any history, reviews, or payouts on a platform, and it tells the creator you're betting on them. The goal is that a creator outgrows it.

### Recruiting: small and intentional

The common failure is recruiting hundreds of creators who don't care about the product. You get thousands of near-identical talking-head videos, and Meta clusters ads it judges too similar and limits their delivery (see the Andromeda section of the **ads** skill). Volume without variety buys you nothing.

- **Start with 4–5 creators, chosen to fill gaps** in your ad library: a format you haven't tried, a buyer you haven't reached, a region or language you don't speak to yet.
- **Recruit off-platform at first.** A new brand on a creator marketplace has no reviews or payout history, so good creators skip it. Wispr Flow says it accepted only 5–7 creators from about 7,000 marketplace applications.
- **Instagram keyword search is the dependable channel.** Search terms like "UGC," "UGC creator," "tech," "SaaS"; find creators who match the quality and format you need; then work through their following lists, followers, and commenters for more of the same style. Send 100–200 personal DMs over a few days.
- **Recruit fans first.** A creator who already uses the product doesn't need it explained. Audience size is not a quality signal for ad creative.
- **Pay referral bonuses for peers.** Wispr Flow pays $100 when a creator brings in someone at or above their level, and says plainly it doesn't want beginners. Good creators know other good creators.

### Grow in stages, then cap

Grow 5 → 10 → 20 → 40. At 40–60 active creators, stop growing and only add people who fill a gap or raise the quality bar. Growing faster breaks the coaching and community that keep good creators.

Creators compare programs. A program that has paid out $100,000 across 20 creators looks like more opportunity than one that paid $200,000 across 1,000.

### Run it like a sales team

What you put into creators is what you get out. Programs that treat creators as interchangeable churn their best people and get stuck re-recruiting.

- **Coaching.** Wispr Flow has creator coaches who run calls and check in, and the head of content shares a calendar link for strategy questions.
- **A weekly call with the media buyer.** What's working in the account, new buyers to target, experiments to try. This is how ad-account lessons reach the people making the next videos.
- **Bonuses and prizes** creators value: cash, camera gear, microphones.
- **In-person time** for top creators once the program is established (Wispr Flow is testing a week-long retreat for its top six).

### Briefing

Don't hand creators a script. Give them four things:

1. **The one person** they're talking to (a real estate agent, a developer, a student).
2. **The situation** that person is in.
3. **The promise**, meaning the one product truth this video argues.
4. **One piece of proof** that ties it together.

One problem, one person, one way. A 15-second ad that tries to carry five value propositions to five audiences carries none. Give each video a clear assignment, like "show the workflow that answers *why pay when dictation is built in and free?*" Mine those objections from reviews, Reddit, support tickets, and your own ad comments; see **ad-creative** for the concept, angle, and awareness-stage matrix that organizes briefs and tests.

### Keep creators off the copy treadmill

Creators who run out of ideas copy whatever tops the leaderboard. Meta groups the copies with the original, so they don't break out and the original's reach suffers too. Tell creators directly: the people at the top got there by testing new formats, not by repeating one. New concepts are what unlock new audiences.

### Compliance

- Creator ads are paid endorsements. They must carry the platform's paid-partnership or "Sponsored" labeling and follow the FTC (or local) rules in this skill's disclosure section.
- Put usage rights, whitelisting, the commission basis, how spend is reported to creators, and the minimum and quota in writing before the first video.
- Creators must actually use the product for any claim of personal experience, and results claims need the same substantiation as any ad.

---


<a id="telegram-channels"></a>

## Telegram Channel Ads

Buying a post in a Telegram channel is influencer marketing with a different measurement model. There is no likes-based engagement rate, no ranking feed, and the slot is usually sold by the channel's admin rather than by a creator persona. Use this reference when the user wants to advertise in Telegram channels, vet a channel before paying, or price a post.

> **Disclosure:** this reference was contributed by the team behind TGScope, a Telegram analytics tool listed among the vetting options under [Tools](#tools). The benchmarks below come from TGScope's own studies of public Telegram channels (see [Sources](#sources)). They are a single vendor's dataset, so treat them as directional and check a channel against its own history before paying.

### Contents
- How Telegram channel ads are bought
- Vetting a channel
- Pricing a post
- Tools
- Sources

### How Telegram Channel Ads Are Bought

| Route | How it works | Fits when |
|---|---|---|
| **Direct deal with the admin** | Most channels print an ad contact (a username or link) in their description. Price, format and how long the post stays up are agreed in chat. | You have picked specific channels and want control over the creative. |
| **Ad marketplaces and agencies** | Third parties resell placements across many channels and handle payment. | You need volume across many channels quickly. |
| **Telegram Ads** | Telegram's own self-serve platform for short sponsored messages (up to 160 characters) shown in public channels with 1,000+ subscribers. You target channels, topics or languages and pay for impressions. | You want reach without negotiating and accept a text-only format. |

Direct deals are often quoted as "1/24", "1/48" or "1/72": the post stays at the top of the channel for one hour (no other posts) and in the feed for 24, 48 or 72 hours before it is deleted. Permanent posts cost more. See [Pricing a Post](#pricing-a-post) for what each window is worth.

Paid posts are ads. Apply the disclosure rules of your market and of the channel's audience (SKILL.md §4); Russian-language channels, for example, must label ads by law.

### Vetting a Channel

Run these checks before paying. For most public channels the web preview at `t.me/s/<username>` shows recent posts with their view counters, which is enough for checks 1–5.

**1. Reach: views ÷ subscribers.** Take the median views of 10–20 posts that are at least a week old (newer posts are still collecting views) and divide by the subscriber count. Compare with active channels of the same size:

| Subscribers | Median reach | Bottom 10% | Top 10% |
|---|---|---|---|
| 10K–20K | 8.3% | 1.4% | 30% |
| 20K–50K | 8.0% | 1.4% | 35% |
| 50K–100K | 6.4% | 1.0% | 25% |
| 100K–300K | 6.0% | 0.9% | 26% |
| 300K–1M | 5.8% | 1.0% | 27% |
| 1M+ | 4.0% | 0.7% | 27% |

A channel in the bottom 10% for its size is selling mostly subscribers who never open it. Size does not protect you: 64 of 229 channels above a million subscribers reach fewer than 2%.

**2. Compare within topic and language.** Baselines differ several-fold:

| Topic (median reach) | | Language (median reach) | |
|---|---|---|---|
| War & military | 13.5% | Ukrainian | 17% |
| Music | 12% | Uzbek | 13% |
| News & current affairs | 9.2% | Russian | 9.3% |
| Technology & IT | 8.3% | Persian | 7.1% |
| Crypto & trading | 6.2% | English | 6.3% |
| Movies, TV & streaming | 4.6% | Arabic | 5.8% |
| Betting & gambling | 3.8% | Chinese | 3.5% |
| Shopping, deals & giveaways | 3.3% | Burmese | 2.8% |

A 4% deals channel is ordinary; a 4% war channel is weak.

**3. Check that it is active.** The ratio only means something for channels that post every week. Channels that have been silent for six months or more show a median ratio of 31%, against 6% for channels that posted in the last week. A high ratio on a quiet channel is not a loyal audience.

**4. Count the ads.** Scroll the last 20–30 posts. Among channels with 10K–100K subscribers, ad-heavy channels reach 3.9% of subscribers per post and ad-free ones 9.0%. Your post also competes with every other ad published that day.

**5. Check for ad networks.** One in five channels above 10,000 subscribers lists the same ad contact as at least one other channel; 3,866 contacts sell five channels or more, and the largest is listed by 358. At the same size, channels in a network reach fewer of their subscribers than independent ones:

| Subscribers | In a network | Independent |
|---|---|---|
| 10K–100K | 6.7% | 8.2% |
| 100K–1M | 4.7% | 6.6% |
| 1M+ | 2.9% | 5.4% |

Search the ad contact from the description to see what else it sells, and price bundles on their combined expected views rather than on the number of channels.

**6. Check the channel's age against its story.** Telegram does not show when a channel was created, but its numeric ID gives a period: since late 2017 Telegram has issued channel IDs from blocks that change every few months. A channel presenting itself as a new project while holding an ID from years earlier was created as something else and renamed or sold, together with whatever audience it had.

**7. Ask for the admin's statistics.** Admins see Telegram's built-in channel statistics (views, followers gained and lost, traffic sources). Screenshots of the last 30 days settle most doubts, and a refusal to share them is a signal.

### Pricing a Post

**Forecast from the channel's own history.** Expected views ≈ the median views of its recent week-old posts. Ads perform close to regular posts: across 1,104 posts marked as ads in 761 channels, the typical ad got 98% of the views of a regular post in the same channel.

**Compare on CPM, not on price per subscriber.** CPM = price ÷ expected views × 1,000. Two channels with the same subscriber count and price can differ several times on CPM.

**Account for the deletion window.** Share of a permanent post's views that a post collects before it is deleted:

| Deleted after | Typical share of views | Middle half of posts |
|---|---|---|
| 24 hours | 50% | 39–68% |
| 48 hours | 62% | 50–81% |
| 72 hours | 67% | 56–83% |
| 7 days | 92% | 80–100% |

A 24-hour post is worth about half of a permanent one. Recompute the CPM on the views the window actually buys.

**Do not pay extra for a time slot.** In Russian- and Ukrainian-language channels, posts published between 9:00 and 21:00 local time ended within 1% of each other in views after a week; posts published after midnight collected about 5% more.

**Measure each placement separately.** Give every channel its own link or promo code (SKILL.md §6), because a channel's audience can be loyal to the channel and indifferent to its ads.

### Tools

Options for vetting public channels. The checks above work with the first option alone.

- **Manual check (free).** The `t.me/s/<username>` preview plus the arithmetic above. Slow for more than a handful of channels, needs nothing.
- **Telegram's built-in statistics.** Exact numbers including traffic sources, but only the admin can see them, so you depend on screenshots.
- **Telegram Ads.** Skips channel-by-channel vetting: Telegram reports impressions directly, at the cost of a 160-character text format.
- **Third-party Telegram analytics catalogs.** Several services index public channels with subscriber history and post views. Coverage, history depth and free limits vary.
- **TGScope** (from the contributor of this reference; free, no account). Compares a channel's reach with channels of the same size, language, and topic, forecasts ad views by deletion window, and finds channels that share an ad contact: [tgscope.io](https://tgscope.io).

### Sources

- [How many Telegram subscribers actually see a post](https://tgscope.io/rnd/telegram-channel-reach): 45,691 active channels above 10,000 subscribers observed June–July 2026. Reach by size, topic and language, ad load, inactive channels, view build-up, ad posts, posting hour.
- [Telegram's hidden ad networks](https://tgscope.io/rnd/telegram-channel-networks): shared ad contacts across 462,943 channel descriptions.
- [Dating Telegram channels by ID](https://tgscope.io/rnd/telegram-channel-id-clock): how channel IDs map to creation periods.

---


<a id="ugc-creator-program"></a>

## Volume UGC Creator Programs ("Tech UGC")

A scaled version of the paid-influencer model where **content volume, not any creator's audience, is the asset**: an in-house network of creators posting native short-form from dedicated brand-affiliated accounts, at test volume. 10 creators posting 3×/day ≈ 900 organic tests in a 30-day campaign — against ~30 for a brand account posting daily. The economics claim from the program this is distilled from: ~$3.87 CPM vs ~$20 for Meta ads and ~$119 for micro-influencer placements (**vendor-supplied internal numbers — directional, not a benchmark**).

Creators don't need existing audiences — discovery-based algorithms distribute on content, and follower count is irrelevant when posting from program accounts.

### Compliance first — read before running any of this

The playbook this distills went viral in 2026 (Playkit) and drew an immediate, correct public FTC callout. The system below keeps the operational craft and fixes the legal holes. Applying SKILL.md §4 to this motion specifically:

- **Paid creator posts are ads.** Every post needs clear disclosure (#ad plus the platform's paid-partnership label) — *including* posts from fresh accounts designed not to look like a brand. "Doesn't look like an ad" is the exact pattern disclosure rules exist for, and the FTC holds the advertiser liable, not just the creator.
- **Paid comments without disclosure are undisclosed endorsements.** The original tactic — paying creators bonuses to comment from personal accounts on videos that hit 50k views — is non-compliant as described. Compliant alternatives below.
- **Honest beliefs only.** Creators must actually use the product (the playbook's own require-real-usage step — keep it, it's load-bearing) and can't fake results or imply an unpaid-customer experience they didn't have.
- **Platform-policy risk is real too.** Coordinated fresh-account networks brush against TikTok/Instagram inauthentic-behavior and spam policies; undisclosed networks get flagged and banned. Disclosure labels and brand-affiliated bios *reduce* this risk.

Run it as a **disclosed creator program** — the testing-volume engine works just as well when the accounts say what they are.

### 1. Build the playbook before hiring anyone

You cannot tell creators to "make it authentic and fun." Before recruiting:

- **Creators use the product first** — complete onboarding, test every core feature, write down the screens where the value becomes obvious. Most teams skip this; don't.
- **Study four sources:** your own posts that already performed, direct competitors, apps in *other categories* with a similar user journey, and the content your audience already watches. Don't trap yourself in your category — a language app can borrow a streak format from Duolingo, a progress reveal from Strava, a study setup from Quizlet.
- **Collect what failed too:** old paid ads, rejected concepts, overused hooks, formats that earned views without installs.
- **Every concept specifies:** audience, pain point, hook, format, script or talking points, the product screen to show, and a reference video. Knowing what must be made tells you who to hire.

### 2. The four formats

| Format | Share | What it is | Role |
|---|---|---|---|
| **Talking video** | ~70% | Creator talks to the camera like they're on FaceTime with a friend — open with a specific problem, product enters where it naturally fits the story, end with the result | The conversion workhorse |
| **Wall-of-text** | — | Simple B-roll + a longer on-screen thought | Goes most viral, converts least; top-of-funnel and account warm-up |
| **Slideshow** | — | Lists, screenshots, before/after sequences; first slide creates curiosity | Cheap volume; often AI-automatable |
| **Hook-and-demo** | — | Short hook → feature → action on screen → result | Aging format (audiences have caught on) — needs a creative twist to perform now |

Test the same idea across formats: it tells you whether the *idea* failed or just its presentation.

### 3. Hiring: vet by trial, not portfolio

- What matters: can they talk to a phone camera naturally, follow direction, make a script sound like their own words, and **match the persona in the playbook** (a study app, fertility app, and budgeting app need different creator profiles).
- **Run a paid week-long trial** with real concepts from the playbook. Score hook, delivery, framing, editing; give written feedback; ask for a revision. The first video shows what they can do — **the revision shows whether you can work with them**, which matters more over a long partnership.
- Pay structure: stable base + performance bonuses (reference point from the source program: ~$500/week per working creator).

### 4. Accounts and warming

Each creator runs dedicated per-brand TikTok/Instagram accounts — **with the brand affiliation in the bio and disclosure on the posts** (this is the compliance rewrite of the original "stealth new account" step; the algorithm benefits of a fresh, niche-trained account don't depend on hiding who runs it).

Warm accounts 2–3 days before posting so the platform learns the audience. Daily warm-up checklist:

- Scroll the niche 10–15 minutes
- Watch 10+ relevant videos start to finish
- Like 20–30 relevant posts
- Leave 3–5 genuine comments
- Follow no more than 5–10 relevant accounts

Behave like a human — following 50 accounts at once and opening the app only to post looks automated because it is. Keep warming until the feed mainly shows what your target audience watches.

### 5. Cadence and review

- **3 posts/day per creator, ~2 hours apart**, captions and hashtags per the playbook.
- **Every video is reviewed before posting:** submission → check against the playbook → written notes → revision → approval. Track brief, submission, feedback, approval, and results in one system.
- Review for: hook, script, product screen, format, and anything that makes it feel like an ad (stiff delivery, overproduced editing, product introduced too early).
- **Vague feedback = vague revisions.** "Make this more natural" is useless; "cut the first sentence, move the phone closer, say this line like you're complaining to a friend" is fixable.

### 6. The conversion ladder (four touchpoints)

One video doesn't do the whole job:

1. **Name the product in the hook** without stopping to explain it.
2. **Name it naturally in the caption** — written like the creator explaining the video in a group chat.
3. **Engage the comments — compliantly.** The comment section is where converts self-identify. Reply from the program account, have the founder/brand engage openly, or use clearly affiliated team accounts. (Do *not* pay for comments posing as organic bystanders — see Compliance above.) Either way, mine comments as research.
4. **Make reply videos** to product questions — the asker has watched, opened comments, and chosen to learn more; now show the product clearly. Highest-intent surface in the system.

Engagement bait is a slippery slope: a strong visual hook helps, but if the conversation doesn't connect back to the product, you've earned views that move no one closer to installing.

### 7. Iterate daily, judge in weeks

- Review yesterday's videos every day: repeat, change, or stop. Don't wait for virality to learn.
- **Judge by product questions, saves, shares, and install data — not views.** A low-view video with dozens of product questions beats a big one with an unrelated comment section.
- When something shows promise, remake it immediately — new hook × same format, same hook × another creator, same idea × another format. **Change one major variable at a time.**
- Reuse the exact language commenters use to describe their problem. Turn repeated questions into reply videos.
- You're looking for **a format that performs more than once** — that's what turns a hit into a channel.
- **Give it four weeks minimum.** By week four you should see hooks/formats working across multiple creators, repeated product questions, and concepts driving saves/shares/installs more than once.

### 8. Costs and ownership

Three requirements: creator pay, **one person who owns the program**, and a system for briefs/review/tracking. The bigger commitment is ownership — managing creators, reviewing every submission, tracking results, updating the playbook, and deciding what gets made next is a full-time role at ~10 creators. Hire it or contract it, but one person must own it.

---

*System distilled and remixed from Julia Pintar / Playkit's public playbook ("How Playkit Drove 12M App Downloads With Tech UGC," 2026), with credit. The compliance rewrite responds to Rachel Karten's public FTC critique of the original — disclosure requirements per SKILL.md §4 override any conflicting step of the source playbook. Economics figures are vendor-supplied.*

---
