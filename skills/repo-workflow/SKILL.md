---
name: repo-workflow
description: Steps for working in a repo and for handing work to another agent. Read it before fixing a bug, adding or changing a feature, investigating how something works, opening a PR, working unsupervised, or creating a thread or subagent. Not needed for a quick question or a one-line change.
---

# Repo workflow

This file names skills that are not in your list. Open them by reading `~/.agents/skills/<name>/SKILL.md`, and only when the step calls for it.

## Before you start

1. Say in one sentence what will change for the person who uses the product. Look for the smallest change that achieves it.
2. Gather context in this order and stop when you have enough:
   - The project's `AGENTS.md`.
   - The `verify-<project>` skill: how to open and check the app.
   - `~/.agents/skills/repo-workflow/scripts/project-status --repo <folder>`: PRs, failed checks, issues and unpushed work. Also look at the active threads: someone may already be on the same thing.
   - Engram, topic `<project>/pendientes`.
   - The code you will touch and whoever calls it.
3. Decide how you will check it before writing code.

If trying something can settle a doubt, try it instead of asking.

## Bug

1. Reproduce it in the real app, the way the person would. Save the evidence.
2. Find the cause and confirm it by running something. If two fixes fail, review the assumption they share.
3. If it can be tested cheaply, write the failing test first (`tdd`).
4. Fix only the cause. Remove what you added for hypotheses that turned out false.
5. Repeat the same steps from point 1 and see that it now works.

## New feature or change

1. If you don't know that part, follow `how`. If you are about to change something that looks odd, follow `why`.
2. If it touches several modules or changes how data is stored, follow `architect` before writing code.
3. Split it into parts that can be checked on their own. Check one before moving to the next.
4. If it changes the interface, the project's `DESIGN.md` rules. Review empty, error, long text and mobile states where they apply. If it is a command or script agents will use, follow `cli-for-agents`.
5. If it touches stored data, permissions, money or code other parts use, follow `blast-radius`.

## Investigation

Don't edit anything. Separate what you checked from what you assume, cite file and line, and end with a recommendation.

## Checking

Follow `verify-<project>` and look at the screenshots, not only at whether the command ended well. Report each thing as:

- **Checked**: what you did and what you saw.
- **Failed**: what happened and how to repeat it.
- **Not checked**: why it wasn't possible. This does not count as done.

If the project has no verification skill, use the app as a person would and say so in the report.

Anything that may be slow or queue (`verify.sh`, `cargo`, e2e, CI) runs in the background. Don't wait for it with `sleep` or with a loop that asks every few seconds. Claude Code and T3 Code tell you when the command ends. In Codex, run it in a yielded exec session, without `&`, and read its output until the command ends. To watch a PR, follow `babysit-pr`. A T3 Code thread uses `watch_pull_request`. A T3 Code subagent does not watch the PR: it reports it to the parent, and the parent watches it. Outside T3 Code, a subagent uses `pr-wait` too.

## PR

Every code change to a project ends in a merged PR, unless the assignment says otherwise. Read your full diff, run the suite, run `~/.agents/skills/repo-workflow/scripts/check-pr --title "<title>"` until it says `status: ok`, and follow `file-pr`. If the change is risky, ask a new agent that did not write the code for a review.

In T3 Code, if you are a thread and not a subagent, link the PR with `link_pull_request`. If it still lacks checks or review, watch it with `watch_pull_request` and end your turn: it wakes you when something changes. If the change is visible, show the screenshots in the report.

If CodeRabbit can't review because of its limit, say so in the report. Don't count it as reviewed and don't wait for it.

## Working alone

Applies when the assignment says "work alone", "keep going until it's done" or something similar, in English or Spanish ("trabaja solo", "sigue hasta terminar"). If it doesn't, normal permissions apply.

1. Before starting, write what done means as something that can be checked: "the new test passes and the screenshot shows X". Don't lower it midway so you can finish.
2. Make the smallest change that gets you closer, check it and commit. If it didn't help, remove that change of yours. Repeat.
3. Log every important decision, change of direction and blocker:
   `~/.agents/skills/repo-workflow/scripts/log-decision --log ~/.cache/agent-scratch/<project>-<task>/decisions.tsv --what … --why … --evidence … --result …`
4. If a test, tool or review blocks you from reaching the goal, fix it. If it has nothing to do with the goal, note it as pending.
5. Stop when point 1 is met. If three different attempts fail for the same reason, stop too and explain which assumption may be wrong.

**Resuming.** If the work was cut off, read the assignment, the log, `git status`, the commits and the PR. Don't accept an earlier screenshot or test without reviewing it. Log the interruption and continue from the last thing that was checked.

| Without asking | Never without the owner's OK |
|---|---|
| Read, investigate and try things in copies | Merge to production (`main` where `dev` exists) |
| Create your own branch and worktree, commit and push to that branch | Release or deploy |
| Open the PR and fix what fails or gets commented | Delete data, other people's branches or unpushed work |
| Choose between options that can be undone, and say which and why | Spend money or create accounts |
| Merge your PR into the integration branch and close the issues it resolves, under the conditions below | |
| | Write to a client or another person |
| | Remove or loosen a test so it passes |
| | Change production data or secrets |

**Merging.** The owner gave standing permission on 2026-12-23, for any agent. The integration branch is `dev`, or `main` in projects without `dev`. Merge your PR without asking when:
- the GitHub checks are green or, if the repo doesn't run them there, there is a passed run on that commit (see "Don't repeat a passed suite");
- you checked the change in the app and the PR hasn't changed since;
- `check-pr` says `ok`, there are no conflicts and you resolved the real comments.

If a captain gave you the work, the captain merges it after reviewing it. If CodeRabbit couldn't review, that doesn't block. If the change is risky (stored data, permissions, money), first ask a new agent for a review. Close only the issues you checked as resolved.

After merging, see that the integration branch's checks pass. If your change broke it, fix it or open a PR that reverts it and merge that. Don't bypass branch protections.

Once those checks pass, clean up your own things without being asked: delete your worktree and your branch, on your machine and on GitHub, and leave the main checkout's integration branch equal to GitHub's. First check that the PR shows as merged and that nothing is uncommitted or unpushed. Use `git worktree remove` without `--force`. If the merge was a squash, `git branch -d` refuses even though everything is merged; use `-D` only if your branch's last commit is the same as the merged PR's. If the main checkout has another session's changes, don't move it and say so. Don't touch branches or worktrees you didn't create. Whatever is forgotten is picked up by the chief's weekly cleanup, with `scripts/clean-worktrees`. Making `main` equal to `dev` is going to production and needs the owner's OK.

A product decision that can't be settled by trying goes in the report, with your recommendation. Meanwhile, continue with whatever doesn't depend on it.

The final report follows the "Reply" section of `AGENTS.md`: the first sentence says whether the goal was met and where it ended up. Then come the PR, the evidence, what was left unchecked, the path of the log and what the owner has to decide.

## Handing off work

Do it yourself if it is short or depends on what you already have in context. Hand it off if it is independent and long, or if you need other eyes.

- **Captain:** one thread per job with `t3_thread_launch`. Its rules are in `CAPTAIN-RULES.md`, next to this file.
- **Any other session:** `delegate_task`, or your own subagent for a broad read.
- **If you are the one who received the assignment:** do it yourself, don't hand it off again.

Two agents never write in the same checkout. The one who receives it didn't see your conversation, so the assignment carries everything:

```
Read ~/.agents/skills/repo-workflow/SKILL.md before you start.
Goal: what must change for the person and why.
Context: repo, base branch, files, PR or issue, and decisions already made.
Limits: what not to touch.
Check: exact commands and what must be seen in the app.
Done: what must be checkable at the end.
Permissions: "work alone" (that section's table), or the list of what it may do. What isn't listed isn't allowed.
Delivery: what changed, what was checked with evidence, and what was left unchecked.
```

When it finishes, read the diff and check the change in the app yourself. A "done" without evidence doesn't count.

**Don't repeat a passed suite.** It counts as passed if it ran complete on the exact commit you are going to merge, with nothing uncommitted, and you can read the result: GitHub's check on that commit, or the full output `run-checks` saved. The agent's word is not enough. Run it again if there is a new commit, if you mixed in the base branch or if the base branch changed something it covers. Checking the app is never skipped.

If something needs fixing, send the original assignment plus what failed.

## When you finish

- Close what you opened: servers, windows and your worktrees with no pending work.
- If something described by `verify-<project>` or `AGENTS.md` changed, update it in the same change.
- If you added, deleted or renamed a skill, run `~/.agents/skills/repo-workflow/scripts/check-skills`.
- If an error has happened before, follow `correct` so a test or rule stops it. If it is outside the assignment, propose it.
- Complain as `AGENTS.md` says: at most two issues, without fixing them in that turn.
