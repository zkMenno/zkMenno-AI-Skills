# agent-job

See [SKILL.md](SKILL.md). Written by zkMenno with Claude, based on a slide series by Greg Isenberg ([@gregisenberg](https://x.com/gregisenberg)): the agent interviews you, writes its own job, a second agent judges the work, and each correction becomes a rule. The file names and most `job.md` fields come from the slides; the rest of the text is original.

What this version changes:

- Pass or fail per check instead of one score from 1 to 5, a limit of 2 returns, and a calibration step for the judge.
- "Never" and "needs my ok" are separate questions, and hard limits are backed by access, not only by words.
- A first step that asks if the job needs an agent at all.
- Lessons are capped, merged and moved to scripts when a mistake comes back.
- A dry run on real past input before the schedule goes on.
